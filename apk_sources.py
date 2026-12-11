from __future__ import annotations

import argparse
import json
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
from collections.abc import Callable
from concurrent.futures import ThreadPoolExecutor, as_completed
from dataclasses import asdict, dataclass
from pathlib import Path

DEFAULT_PACKAGE = "com.uma.musicvk"
DEFAULT_SOURCE_PAGE = "https://norobot.ru/vk-music/"
DEFAULT_MIRROR = "https://github.com/DanyaVoredom/DanyExternal-Releases/releases/download/base-{version}/VK_Music_{version}.apk"
USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131 Safari/537.36"
MAX_BYTES = 4_000_000
TRUSTED_SOURCES = ("norobot", "rustore", "samsung")
RUSTORE_VER_CODES = ("111103",)

Request = Callable[..., bytes]


class SourceError(Exception):
    pass


class ResolveError(Exception):
    pass


@dataclass
class ProbeResult:
    name: str
    version: str | None = None
    version_code: int | None = None
    url: str | None = None
    size: int | None = None
    signer: str | None = None
    error: str | None = None
    note: str | None = None


@dataclass
class Candidate:
    name: str
    url: str
    size: int | None = None
    signer: str | None = None
    version_code: int | None = None


@dataclass
class ResolveResult:
    package: str
    version: str
    version_code: int | None
    candidates: list[Candidate]
    sources: list[ProbeResult]


def clean_error(message: str) -> str:
    text = re.sub(r"<[^>]+>", " ", str(message))
    text = re.sub(r"\s+", " ", text).strip()
    text = re.sub(r"(https?://)[^\s/?#]+@", r"\1", text)
    text = re.sub(r"(https?://[^\s?#]+)\?[^\s]*", r"\1", text)
    return text[:180]


def display_url(url: str | None) -> str:
    if not url:
        return ""
    try:
        parts = urllib.parse.urlsplit(url)
        host = parts.hostname or ""
        if parts.port:
            host = f"{host}:{parts.port}"
        return urllib.parse.urlunsplit((parts.scheme, host, parts.path, "", ""))
    except ValueError:
        return "<invalid-url>"


def version_key(value: str) -> tuple[int, ...]:
    parts = re.findall(r"\d+", value)
    return tuple(int(part) for part in parts)


def version_from_url(url: str) -> str:
    match = re.search(r"VK[-_]Music[-_](\d+(?:\.\d+)+)", url, re.IGNORECASE)
    return match.group(1) if match else ""


def as_int(value: object) -> int | None:
    if isinstance(value, float) and value.is_integer():
        value = int(value)
    try:
        number = int(str(value).strip())
    except (TypeError, ValueError):
        return None
    return number if number > 0 else None


def normalize_signer(value: object) -> str | None:
    if value is None:
        return None
    text = str(value).strip().replace(":", "").lower()
    if not text:
        return None
    if not re.fullmatch(r"[0-9a-f]{64}", text):
        raise SourceError("invalid signature")
    return text


def is_apk_url(url: str) -> bool:
    try:
        path = urllib.parse.urlsplit(url).path
    except ValueError:
        return False
    return path.lower().endswith(".apk")


def http_request(
    url: str,
    *,
    method: str = "GET",
    headers: dict[str, str] | None = None,
    body: bytes | None = None,
    timeout: float = 20,
) -> bytes:
    request_headers = {
        "User-Agent": USER_AGENT,
        "Accept-Language": "en-US,en;q=0.9",
    }
    if headers:
        request_headers.update(headers)
    request = urllib.request.Request(
        url, data=body, headers=request_headers, method=method
    )
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            data = response.read(MAX_BYTES + 1)
            return data[:MAX_BYTES]
    except urllib.error.HTTPError as exc:
        raise SourceError(f"HTTP {exc.code}") from exc
    except TimeoutError as exc:
        raise SourceError("timed out") from exc
    except urllib.error.URLError as exc:
        reason = getattr(exc, "reason", exc)
        if isinstance(reason, TimeoutError):
            raise SourceError("timed out") from exc
        raise SourceError(clean_error(str(reason))) from exc
    except Exception as exc:
        raise SourceError(clean_error(f"{type(exc).__name__}: {exc}")) from exc


def decode_json(data: bytes, source: str) -> dict:
    try:
        value = json.loads(data.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError) as exc:
        raise SourceError(f"invalid JSON: {clean_error(str(exc))}") from exc
    if not isinstance(value, dict):
        raise SourceError(f"unexpected JSON from {source}")
    return value


def probe_norobot(page_url: str, timeout: float, request: Request) -> ProbeResult:
    html = request(page_url, timeout=timeout).decode("utf-8", "replace")
    match = re.search(r"Версия:\s*([0-9]+(?:\.[0-9]+)+)", html)
    if not match:
        raise SourceError("version not found")
    version = match.group(1)
    url_match = re.search(
        r"https://files\.norobot\.ru/VK-Music-([0-9]+(?:\.[0-9]+)+)\.apk", html
    )
    if url_match and url_match.group(1) != version:
        raise SourceError(
            f"page version {version} but APK URL has {url_match.group(1)}"
        )
    url = (
        url_match.group(0)
        if url_match
        else f"https://files.norobot.ru/VK-Music-{version}.apk"
    )
    return ProbeResult("norobot", version=version, url=url)


def rustore_json(
    url: str,
    *,
    method: str = "GET",
    body: bytes | None = None,
    timeout: float,
    request: Request,
) -> dict:
    last: SourceError | None = None
    for code in RUSTORE_VER_CODES:
        headers = {"Accept": "application/json", "ruStoreVerCode": code}
        if body is not None:
            headers["Content-Type"] = "application/json; charset=utf-8"
        try:
            return decode_json(
                request(
                    url,
                    method=method,
                    headers=headers,
                    body=body,
                    timeout=timeout,
                ),
                "rustore",
            )
        except SourceError as exc:
            last = exc
            if str(exc) not in {"HTTP 400", "HTTP 401", "HTTP 403"}:
                raise
    if last is not None:
        raise last
    raise SourceError("no RuStore response")


def probe_rustore(package: str, timeout: float, request: Request) -> ProbeResult:
    info_url = f"https://backapi.rustore.ru/applicationData/overallInfo/{urllib.parse.quote(package)}"
    info = rustore_json(info_url, timeout=timeout, request=request)
    if info.get("code") != "OK":
        raise SourceError(f"API {info.get('code') or 'error'}")
    body = info.get("body") or {}
    package_name = str(body.get("packageName") or "")
    if package_name and package_name != package:
        raise SourceError(f"package mismatch: {package_name}")
    version = str(body.get("versionName") or "")
    app_id = body.get("appId")
    if not version or not app_id:
        raise SourceError("metadata missing versionName or appId")
    info_code = as_int(body.get("versionCode"))
    payload = {
        "appId": app_id,
        "firstInstall": True,
        "screenDensity": 420,
        "sdkVersion": 35,
        "withoutSplits": True,
        "supportedAbis": ["arm64-v8a", "armeabi-v7a"],
    }
    download = rustore_json(
        "https://backapi.rustore.ru/applicationData/v2/download-link",
        method="POST",
        body=json.dumps(payload).encode("utf-8"),
        timeout=timeout,
        request=request,
    )
    if download.get("code") != "OK":
        raise SourceError(f"download API {download.get('code') or 'error'}")
    download_body = download.get("body") or {}
    download_code = as_int(download_body.get("versionCode"))
    if info_code and download_code and info_code != download_code:
        raise SourceError(
            f"versionCode mismatch: metadata {info_code}, download {download_code}"
        )
    urls = download_body.get("downloadUrls") or []
    if not isinstance(urls, list) or not urls:
        raise SourceError("download URL missing")
    if len(urls) != 1:
        raise SourceError(f"expected one APK, got {len(urls)} download URLs")
    first = urls[0] or {}
    url = str(first.get("url") or "")
    if not url:
        raise SourceError("download URL missing")
    if not is_apk_url(url):
        raise SourceError("download is not a single APK")
    return ProbeResult(
        "rustore",
        version=version,
        version_code=download_code or info_code,
        url=url,
        size=as_int(first.get("size")),
        signer=normalize_signer(download_body.get("signature")),
    )


def probe_samsung(package: str, timeout: float, request: Request) -> ProbeResult:
    url = f"https://galaxystore.samsung.com/api/detail/{urllib.parse.quote(package)}?cntyCd=RUS"
    data = decode_json(request(url, timeout=timeout), "samsung")
    detail = data.get("DetailMain") or {}
    version = str(detail.get("contentBinaryVersion") or "")
    if not version:
        raise SourceError("version not found")
    return ProbeResult(
        "samsung", version=version, note="APK download requires Galaxy Store client"
    )


def probe_apkmirror(timeout: float, request: Request) -> ProbeResult:
    url = "https://www.apkmirror.com/apk/vkl/vk-%d0%bc%d1%83%d0%b7%d1%8b%d0%ba%d0%b0/"
    html = request(url, timeout=timeout).decode("utf-8", "replace")
    versions = []
    for match in re.finditer(
        r"vk-music-playlists-podcasts-(\d+(?:-\d+)+)-release", html
    ):
        versions.append(match.group(1).replace("-", "."))
    if not versions:
        raise SourceError("version not found")
    return ProbeResult(
        "apkmirror",
        version=max(versions, key=version_key),
        note="download requires browser challenge",
    )


def probe_apkpure(timeout: float, request: Request) -> ProbeResult:
    url = "https://apkpure.com/vk-music/com.uma.musicvk/versions"
    html = request(url, timeout=timeout).decode("utf-8", "replace")
    pairs = re.findall(
        r'data-dt-version="([0-9]+(?:\.[0-9]+)+)"[^>]*data-dt-versioncode="(\d+)"',
        html,
    )
    if pairs:
        version, code = max(pairs, key=lambda item: version_key(item[0]))
        return ProbeResult(
            "apkpure",
            version=version,
            version_code=as_int(code),
            note="download requires browser challenge",
        )
    versions = re.findall(r'data-dt-version="([0-9]+(?:\.[0-9]+)+)"', html)
    if not versions:
        raise SourceError("version not found")
    return ProbeResult(
        "apkpure",
        version=max(versions, key=version_key),
        note="download requires browser challenge",
    )


def probe_google_play(package: str, timeout: float, request: Request) -> ProbeResult:
    url = f"https://play.google.com/store/apps/details?id={urllib.parse.quote(package)}&hl=ru&gl=RU"
    html = request(url, timeout=timeout).decode("utf-8", "replace")
    match = re.search(r'"softwareVersion"\s*:\s*"([^"]+)"', html)
    version = match.group(1) if match else None
    if not version:
        raise SourceError("version not found")
    return ProbeResult(
        "google-play", version=version, note="requires account and split APKs"
    )


def run_probes(
    package: str, source_page: str, timeout: float, request: Request
) -> list[ProbeResult]:
    probes: list[tuple[str, Callable[[], ProbeResult]]] = [
        ("norobot", lambda: probe_norobot(source_page, timeout, request)),
        ("rustore", lambda: probe_rustore(package, timeout, request)),
        ("samsung", lambda: probe_samsung(package, timeout, request)),
        ("apkmirror", lambda: probe_apkmirror(timeout, request)),
        ("apkpure", lambda: probe_apkpure(timeout, request)),
        ("google-play", lambda: probe_google_play(package, timeout, request)),
    ]
    results: list[ProbeResult] = []
    with ThreadPoolExecutor(max_workers=len(probes)) as pool:
        futures = {pool.submit(probe): name for name, probe in probes}
        for future in as_completed(futures):
            name = futures[future]
            try:
                results.append(future.result())
            except SourceError as exc:
                results.append(ProbeResult(name=name, error=str(exc)))
            except Exception as exc:  # noqa: BLE001
                results.append(
                    ProbeResult(
                        name=name, error=clean_error(f"{type(exc).__name__}: {exc}")
                    )
                )
    order = {name: index for index, (name, _) in enumerate(probes)}
    results.sort(key=lambda item: order.get(item.name, len(order)))
    return results


def summarize(results: list[ProbeResult]) -> str:
    parts = []
    for item in results:
        if item.error:
            parts.append(f"{item.name} {item.error}")
            continue
        label = item.version or "unknown"
        if item.version_code:
            label = f"{label}/{item.version_code}"
        parts.append(f"{item.name} {label}")
    return "; ".join(parts)


def resolve(
    package: str = DEFAULT_PACKAGE,
    version: str = "",
    source_page: str = DEFAULT_SOURCE_PAGE,
    mirror_template: str = DEFAULT_MIRROR,
    apk_url: str = "",
    timeout: float = 20,
    request: Request = http_request,
) -> ResolveResult:
    candidates: list[Candidate] = []
    sources: list[ProbeResult] = []
    if apk_url:
        target = version or version_from_url(apk_url)
        if not target:
            raise ResolveError("pass --version when --apk-url has no version")
        candidates.append(Candidate("apk_url", apk_url))
    else:
        sources = run_probes(package, source_page, timeout, request)
        if version:
            target = version
        else:
            trusted = [
                item.version
                for item in sources
                if item.name in TRUSTED_SOURCES and item.version
            ]
            if not trusted:
                raise ResolveError(
                    "no trusted source returned a version: " + summarize(sources)
                )
            target = max(trusted, key=version_key)
        for item in sources:
            if item.version == target and item.url:
                candidates.append(
                    Candidate(
                        item.name,
                        item.url,
                        item.size,
                        item.signer,
                        item.version_code,
                    )
                )
    mirror = mirror_template.replace("{version}", target) if mirror_template else ""
    if mirror:
        candidates.append(Candidate("mirror", mirror))
    deduplicated: list[Candidate] = []
    seen: set[str] = set()
    for candidate in candidates:
        if candidate.url in seen:
            continue
        seen.add(candidate.url)
        deduplicated.append(candidate)
    if not deduplicated:
        raise ResolveError(
            f"no download source for VK Music {target}: " + summarize(sources)
        )
    codes = {
        candidate.version_code for candidate in deduplicated if candidate.version_code
    }
    if len(codes) > 1:
        raise ResolveError(
            f"conflicting versionCode values for VK Music {target}: "
            + ", ".join(str(code) for code in sorted(codes))
        )
    version_code = next(iter(codes)) if codes else None
    return ResolveResult(
        package=package,
        version=target,
        version_code=version_code,
        candidates=deduplicated,
        sources=sources,
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Resolve official VK Music APK sources"
    )
    subparsers = parser.add_subparsers(dest="command", required=True)
    resolve_parser = subparsers.add_parser(
        "resolve", help="resolve version and download candidates"
    )
    resolve_parser.add_argument("--package", default=DEFAULT_PACKAGE)
    resolve_parser.add_argument("--version", default="")
    resolve_parser.add_argument("--source-page", default=DEFAULT_SOURCE_PAGE)
    resolve_parser.add_argument("--mirror-url-template", default=DEFAULT_MIRROR)
    resolve_parser.add_argument("--apk-url", default="")
    resolve_parser.add_argument("--timeout", type=float, default=20)
    resolve_parser.add_argument("--json", action="store_true")
    resolve_parser.add_argument("--json-out", default="")
    args = parser.parse_args(argv)
    try:
        result = resolve(
            package=args.package,
            version=args.version,
            source_page=args.source_page,
            mirror_template=args.mirror_url_template,
            apk_url=args.apk_url,
            timeout=args.timeout,
        )
    except ResolveError as exc:
        print(clean_error(str(exc)), file=sys.stderr)
        return 2
    payload = json.dumps(asdict(result), ensure_ascii=False)
    if args.json_out:
        try:
            Path(args.json_out).write_text(payload, encoding="utf-8")
        except OSError as exc:
            print(clean_error(f"cannot write {args.json_out}: {exc}"), file=sys.stderr)
            return 2
    if args.json:
        print(payload)
    else:
        print(result.version)
        if result.version_code:
            print(f"versionCode {result.version_code}")
        for candidate in result.candidates:
            print(f"{candidate.name} {display_url(candidate.url)}")
        for source in result.sources:
            if source.error:
                print(f"# {source.name}: {source.error}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
