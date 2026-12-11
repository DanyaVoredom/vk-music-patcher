from __future__ import annotations

import contextlib
import io
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

import apk_sources

NOROBOT_855 = (
    "<html><body>Версия: 8.55"
    '<a href="https://files.norobot.ru/VK-Music-8.55.apk">download</a>'
    "</body></html>"
).encode()

NOROBOT_854 = (
    "<html><body>Версия: 8.54"
    '<a href="https://files.norobot.ru/VK-Music-8.54.apk">download</a>'
    "</body></html>"
).encode()

RUSTORE_854_INFO = (
    b'{"code":"OK","body":{"appId":313279,"versionName":"8.54","versionCode":15329}}'
)
RUSTORE_854_DOWNLOAD = (
    b'{"code":"OK","body":{"versionCode":15329,"downloadUrls":[{"url":"https://static.rustore.ru/vk-8.54.apk","size":82746173}],'
    b'"signature":"59f04db2cce0467ef340ba22aeddebb49b6be80bb2be6fa6982467358fcdcc5a"}}'
)
RUSTORE_SPLIT_DOWNLOAD = (
    b'{"code":"OK","body":{"versionCode":15329,"downloadUrls":['
    b'{"url":"https://static.rustore.ru/base.apk","size":58712832},'
    b'{"url":"https://static.rustore.ru/config.arm64.apk","size":24000000}],'
    b'"signature":"59f04db2cce0467ef340ba22aeddebb49b6be80bb2be6fa6982467358fcdcc5a"}}'
)
RUSTORE_BAD_CODE = (
    b'{"code":"OK","body":{"versionCode":15428,"downloadUrls":[{"url":"https://static.rustore.ru/vk-8.54.apk","size":82746173}],'
    b'"signature":"59f04db2cce0467ef340ba22aeddebb49b6be80bb2be6fa6982467358fcdcc5a"}}'
)
RUSTORE_BAD_SIGNER = (
    b'{"code":"OK","body":{"versionCode":15329,"downloadUrls":[{"url":"https://static.rustore.ru/vk-8.54.apk","size":82746173}],'
    b'"signature":"not-a-signer"}}'
)
SAMSUNG_854 = b'{"DetailMain":{"contentBinaryVersion":"8.54"}}'
APKMIRROR_851 = (
    b'<a href="/apk/vkl/vk-music/vk-music-playlists-podcasts-8-51-release/">8.51</a>'
)
APKPURE_848 = b'<div data-dt-version="8.48" data-dt-versioncode="14522"></div>'
PLAY_855 = b'<script>"softwareVersion":"8.55"</script>'


class FakeRequest:
    def __init__(self, routes: dict[str, bytes | Exception]):
        self.routes = routes
        self.calls: list[str] = []

    def __call__(
        self,
        url: str,
        *,
        method: str = "GET",
        headers=None,
        body=None,
        timeout: float = 20,
    ) -> bytes:
        self.calls.append(url)
        for fragment, value in self.routes.items():
            if fragment in url:
                if isinstance(value, Exception):
                    raise value
                return value
        raise apk_sources.SourceError("HTTP 404")


def routes(**overrides):
    base = {
        "norobot.ru/vk-music": NOROBOT_855,
        "overallInfo": RUSTORE_854_INFO,
        "download-link": RUSTORE_854_DOWNLOAD,
        "galaxystore.samsung.com": SAMSUNG_854,
        "apkmirror.com": APKMIRROR_851,
        "apkpure.com": APKPURE_848,
        "play.google.com": PLAY_855,
    }
    base.update(overrides)
    return base


class ResolveTest(unittest.TestCase):
    def test_prefers_highest_trusted_version(self) -> None:
        result = apk_sources.resolve(request=FakeRequest(routes()))
        self.assertEqual("8.55", result.version)
        self.assertEqual(
            ["norobot", "mirror"], [item.name for item in result.candidates]
        )
        self.assertTrue(result.candidates[0].url.endswith("VK-Music-8.55.apk"))

    def test_uses_rustore_when_norobot_fails(self) -> None:
        fake = FakeRequest(
            routes(**{"norobot.ru/vk-music": apk_sources.SourceError("timed out")})
        )
        result = apk_sources.resolve(request=fake)
        self.assertEqual("8.54", result.version)
        self.assertEqual(15329, result.version_code)
        self.assertEqual(
            ["rustore", "mirror"], [item.name for item in result.candidates]
        )
        self.assertEqual(
            "59f04db2cce0467ef340ba22aeddebb49b6be80bb2be6fa6982467358fcdcc5a",
            result.candidates[0].signer,
        )
        self.assertEqual(82746173, result.candidates[0].size)
        self.assertEqual(15329, result.candidates[0].version_code)

    def test_exact_version_does_not_substitute_older_source(self) -> None:
        fake = FakeRequest(
            routes(**{"norobot.ru/vk-music": apk_sources.SourceError("timed out")})
        )
        result = apk_sources.resolve(version="8.55", request=fake)
        self.assertEqual("8.55", result.version)
        self.assertIsNone(result.version_code)
        self.assertEqual(["mirror"], [item.name for item in result.candidates])
        rustore = next(item for item in result.sources if item.name == "rustore")
        self.assertEqual("8.54", rustore.version)

    def test_exact_version_uses_rustore(self) -> None:
        fake = FakeRequest(
            routes(**{"norobot.ru/vk-music": apk_sources.SourceError("timed out")})
        )
        result = apk_sources.resolve(version="8.54", request=fake)
        self.assertEqual("8.54", result.version)
        self.assertEqual(15329, result.version_code)
        self.assertEqual(
            ["rustore", "mirror"], [item.name for item in result.candidates]
        )

    def test_apk_url_skips_probes(self) -> None:
        fake = FakeRequest({})
        result = apk_sources.resolve(
            apk_url="https://host/VK_Music_8.55.apk", request=fake
        )
        self.assertEqual("8.55", result.version)
        self.assertEqual(
            ["apk_url", "mirror"], [item.name for item in result.candidates]
        )
        self.assertEqual([], fake.calls)

    def test_apk_url_requires_version(self) -> None:
        with self.assertRaises(apk_sources.ResolveError):
            apk_sources.resolve(
                apk_url="https://host/VK_Music.apk", request=FakeRequest({})
            )

    def test_does_not_widen_to_untrusted_sources(self) -> None:
        fake = FakeRequest(
            routes(
                **{
                    "norobot.ru/vk-music": NOROBOT_854,
                    "play.google.com": PLAY_855,
                }
            )
        )
        result = apk_sources.resolve(request=fake)
        self.assertEqual("8.54", result.version)
        self.assertNotIn("google-play", [item.name for item in result.candidates])

    def test_all_trusted_sources_fail(self) -> None:
        fake = FakeRequest(
            routes(
                **{
                    "norobot.ru/vk-music": apk_sources.SourceError("timed out"),
                    "overallInfo": apk_sources.SourceError("HTTP 400"),
                    "galaxystore.samsung.com": apk_sources.SourceError("HTTP 404"),
                }
            )
        )
        with self.assertRaises(apk_sources.ResolveError) as context:
            apk_sources.resolve(request=fake)
        message = str(context.exception)
        self.assertIn("no trusted source returned a version", message)
        self.assertIn("timed out", message)
        self.assertNotIn("<html>", message)

    def test_deduplicates_same_url(self) -> None:
        mirror = "https://host/base/VK_Music_8.55.apk"
        result = apk_sources.resolve(
            apk_url=mirror,
            version="8.55",
            mirror_template=mirror,
            request=FakeRequest({}),
        )
        self.assertEqual(["apk_url"], [item.name for item in result.candidates])


class ProbeTest(unittest.TestCase):
    def test_apkmirror_version(self) -> None:
        result = apk_sources.probe_apkmirror(20, FakeRequest(routes()))
        self.assertEqual("8.51", result.version)
        self.assertIsNone(result.url)

    def test_apkpure_version(self) -> None:
        result = apk_sources.probe_apkpure(20, FakeRequest(routes()))
        self.assertEqual("8.48", result.version)
        self.assertEqual(14522, result.version_code)
        self.assertIsNone(result.url)

    def test_google_play_version(self) -> None:
        result = apk_sources.probe_google_play(
            "com.uma.musicvk", 20, FakeRequest(routes())
        )
        self.assertEqual("8.55", result.version)

    def test_google_play_404(self) -> None:
        fake = FakeRequest(
            routes(**{"play.google.com": apk_sources.SourceError("HTTP 404")})
        )
        with self.assertRaises(apk_sources.SourceError) as context:
            apk_sources.probe_google_play("com.uma.musicvk", 20, fake)
        self.assertEqual("HTTP 404", str(context.exception))

    def test_samsung_has_no_download_url(self) -> None:
        result = apk_sources.probe_samsung("com.uma.musicvk", 20, FakeRequest(routes()))
        self.assertEqual("8.54", result.version)
        self.assertIsNone(result.url)

    def test_rustore_fails_fast_on_400(self) -> None:
        fake = FakeRequest(routes(overallInfo=apk_sources.SourceError("HTTP 400")))
        with self.assertRaises(apk_sources.SourceError):
            apk_sources.probe_rustore("com.uma.musicvk", 20, fake)
        self.assertEqual(1, len(fake.calls))

    def test_rustore_rejects_multiple_downloads(self) -> None:
        fake = FakeRequest(routes(**{"download-link": RUSTORE_SPLIT_DOWNLOAD}))
        with self.assertRaises(apk_sources.SourceError) as context:
            apk_sources.probe_rustore("com.uma.musicvk", 20, fake)
        self.assertIn("expected one APK", str(context.exception))

    def test_rustore_rejects_package_mismatch(self) -> None:
        info = (
            b'{"code":"OK","body":{"appId":313279,"packageName":"com.example.other",'
            b'"versionName":"8.54","versionCode":15329}}'
        )
        fake = FakeRequest(routes(overallInfo=info))
        with self.assertRaises(apk_sources.SourceError) as context:
            apk_sources.probe_rustore("com.uma.musicvk", 20, fake)
        self.assertIn("package mismatch", str(context.exception))

    def test_rustore_rejects_version_code_mismatch(self) -> None:
        fake = FakeRequest(routes(**{"download-link": RUSTORE_BAD_CODE}))
        with self.assertRaises(apk_sources.SourceError) as context:
            apk_sources.probe_rustore("com.uma.musicvk", 20, fake)
        self.assertIn("versionCode mismatch", str(context.exception))

    def test_rustore_rejects_invalid_signature(self) -> None:
        fake = FakeRequest(routes(**{"download-link": RUSTORE_BAD_SIGNER}))
        with self.assertRaises(apk_sources.SourceError) as context:
            apk_sources.probe_rustore("com.uma.musicvk", 20, fake)
        self.assertEqual("invalid signature", str(context.exception))

    def test_norobot_rejects_version_mismatch(self) -> None:
        page = (
            "<html>Версия: 8.55 "
            '<a href="https://files.norobot.ru/VK-Music-8.54.apk">download</a></html>'
        ).encode()
        fake = FakeRequest({"norobot.ru/vk-music": page})
        with self.assertRaises(apk_sources.SourceError) as context:
            apk_sources.probe_norobot("https://norobot.ru/vk-music/", 20, fake)
        self.assertIn("page version 8.55", str(context.exception))

    def test_signer_is_normalized(self) -> None:
        self.assertEqual(
            "59f04db2cce0467ef340ba22aeddebb49b6be80bb2be6fa6982467358fcdcc5a",
            apk_sources.normalize_signer(
                "59:F0:4D:B2:CC:E0:46:7E:F3:40:BA:22:AE:DD:EB:B4:"
                "9B:6B:E8:0B:B2:BE:6F:A6:98:24:67:35:8F:CD:CC:5A"
            ),
        )

    def test_invalid_json_is_reported(self) -> None:
        fake = FakeRequest(routes(overallInfo=b"<html>blocked</html>"))
        with self.assertRaises(apk_sources.SourceError) as context:
            apk_sources.probe_rustore("com.uma.musicvk", 20, fake)
        self.assertIn("invalid JSON", str(context.exception))

    def test_clean_error_strips_credentials_query_and_html(self) -> None:
        cleaned = apk_sources.clean_error(
            "failed https://user:pass@host/x?token=abc <b>bad</b>"
        )
        self.assertEqual("failed https://host/x bad", cleaned)

    def test_version_key_sorts_numerically(self) -> None:
        self.assertGreater(
            apk_sources.version_key("8.10"), apk_sources.version_key("8.9")
        )

    def test_display_url_strips_credentials_and_query(self) -> None:
        self.assertEqual(
            "https://host/path",
            apk_sources.display_url("https://user:pass@host/path?token=x"),
        )


class CliTest(unittest.TestCase):
    def test_resolve_json(self) -> None:
        output = io.StringIO()
        with contextlib.redirect_stdout(output):
            code = apk_sources.main(
                ["resolve", "--json", "--apk-url", "https://host/VK_Music_8.55.apk"]
            )
        self.assertEqual(0, code)
        payload = json.loads(output.getvalue())
        self.assertEqual("8.55", payload["version"])
        self.assertEqual(
            ["apk_url", "mirror"],
            [item["name"] for item in payload["candidates"]],
        )

    def test_json_out_writes_file(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory) / "resolved.json"
            with contextlib.redirect_stdout(io.StringIO()):
                code = apk_sources.main(
                    [
                        "resolve",
                        "--json-out",
                        str(target),
                        "--apk-url",
                        "https://host/VK_Music_8.55.apk",
                    ]
                )
            self.assertEqual(0, code)
            payload = json.loads(target.read_text(encoding="utf-8"))
            self.assertEqual("8.55", payload["version"])

    def test_json_out_not_written_on_failure(self) -> None:
        original = apk_sources.run_probes
        self.addCleanup(setattr, apk_sources, "run_probes", original)
        apk_sources.run_probes = lambda package, source_page, timeout, request: [
            apk_sources.ProbeResult("norobot", error="timed out")
        ]
        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory) / "resolved.json"
            with contextlib.redirect_stderr(io.StringIO()):
                code = apk_sources.main(["resolve", "--json-out", str(target)])
            self.assertEqual(2, code)
            self.assertFalse(target.exists())

    def test_failure_returns_2_without_html(self) -> None:
        original = apk_sources.run_probes
        self.addCleanup(setattr, apk_sources, "run_probes", original)
        apk_sources.run_probes = lambda package, source_page, timeout, request: [
            apk_sources.ProbeResult("norobot", error="timed out"),
            apk_sources.ProbeResult("rustore", error="HTTP 400"),
            apk_sources.ProbeResult("samsung", error="HTTP 404"),
            apk_sources.ProbeResult("apkmirror", error="HTTP 403"),
            apk_sources.ProbeResult("apkpure", error="HTTP 403"),
            apk_sources.ProbeResult("google-play", error="HTTP 404"),
        ]
        error_output = io.StringIO()
        with contextlib.redirect_stderr(error_output):
            code = apk_sources.main(["resolve"])
        self.assertEqual(2, code)
        self.assertNotIn("<html>", error_output.getvalue())


if __name__ == "__main__":
    unittest.main()
