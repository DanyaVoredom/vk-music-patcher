from __future__ import annotations

import os
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
UPDATER_SMALI = ROOT / "updater" / "smali"
MAIN_ACTIVITY = Path("smali/com/vk/music/screens/main/MainActivity.smali")
MANIFEST = Path("AndroidManifest.xml")
REVISION_RESOURCE = Path("res/values/vk_mod_revision.xml")
METHOD = ".method public final onCreate(Landroid/os/Bundle;)V"
INVOKE = "    invoke-static {p0}, Lcom/vk/music/updater/UpdateChecker;->check(Landroid/app/Activity;)V"
PERMISSIONS = (
    "android.permission.REQUEST_INSTALL_PACKAGES",
    "android.permission.FOREGROUND_SERVICE",
    "android.permission.FOREGROUND_SERVICE_DATA_SYNC",
    "android.permission.POST_NOTIFICATIONS",
)
SERVICE = (
    '        <service android:name="com.vk.music.updater.UpdateService"'
    ' android:exported="false" android:foregroundServiceType="dataSync"/>'
)


def read_text(path: Path) -> tuple[str, str]:
    raw = path.read_bytes().decode("utf-8")
    newline = "\r\n" if "\r\n" in raw else "\n"
    return raw.replace("\r\n", "\n"), newline


def write_text(path: Path, text: str, newline: str) -> None:
    path.write_bytes(text.replace("\n", newline).encode("utf-8"))


def revision() -> int:
    value = os.environ.get("VKM_MOD_REVISION", "0").strip()
    if not value.isdigit():
        raise SystemExit(f"VKM_MOD_REVISION must be an integer, got {value!r}")
    return int(value)


def install_smali(work: Path) -> None:
    target = work / "smali" / "com" / "vk" / "music" / "updater"
    if target.exists():
        shutil.rmtree(target)
    shutil.copytree(UPDATER_SMALI / "com" / "vk" / "music" / "updater", target)
    repo = os.environ.get("VKM_UPDATE_REPO", "DanyaVoredom/DanyExternal-Releases")
    default_api = "https://api.github.com/repos/DanyaVoredom/DanyExternal-Releases/releases?per_page=100"
    api = os.environ.get(
        "VKM_UPDATE_API", "https://api.github.com/repos/{repo}/releases?per_page=100"
    ).format(repo=repo)
    for path in target.glob("*.smali"):
        text = path.read_text(encoding="utf-8")
        replaced = text.replace(default_api, api).replace(
            "DanyaVoredom/DanyExternal-Releases", repo
        )
        if replaced != text:
            path.write_text(replaced, encoding="utf-8")
    print(f"copied updater smali: {target.relative_to(work).as_posix()} api={api}")


def install_revision(work: Path, value: int) -> None:
    path = work / REVISION_RESOURCE
    path.parent.mkdir(parents=True, exist_ok=True)
    text = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        f'    <integer name="vk_mod_revision">{value}</integer>\n'
        "</resources>\n"
    )
    path.write_text(text, encoding="utf-8")
    print(f"mod revision: {value}")


def install_permission(work: Path) -> None:
    path = work / MANIFEST
    text, newline = read_text(path)
    lines = text.split("\n")
    app_at = next(
        (
            i
            for i, line in enumerate(lines)
            if line.lstrip().startswith("<application ")
        ),
        None,
    )
    if app_at is None:
        raise SystemExit("manifest: application element not found")
    missing = [p for p in PERMISSIONS if f'android:name="{p}"' not in text]
    for permission in reversed(missing):
        lines.insert(app_at, f'    <uses-permission android:name="{permission}"/>')
    if not missing:
        print("manifest: permissions present")
    else:
        print(f"manifest: permissions added {', '.join(missing)}")
    end = app_at + len(missing)
    while end < len(lines) and not lines[end].rstrip().endswith(">"):
        end += 1
    if end >= len(lines):
        raise SystemExit("manifest: application tag not closed")
    if "com.vk.music.updater.UpdateService" not in text:
        lines.insert(end + 1, SERVICE)
        print("manifest: updater service added")
    else:
        print("manifest: updater service present")
    write_text(path, "\n".join(lines), newline)


def inject_check(
    work: Path, method_matches, super_marker: str, label: str, required: bool
) -> None:
    path = work / MAIN_ACTIVITY
    text, newline = read_text(path)
    lines = text.split("\n")
    start = next((i for i, line in enumerate(lines) if method_matches(line)), None)
    if start is None:
        if required:
            raise SystemExit(f"{MAIN_ACTIVITY}: {label} not found")
        print(f"MainActivity: {label} not found, skipped")
        return
    stop = next(
        (i for i in range(start + 1, len(lines)) if lines[i].strip() == ".end method"),
        None,
    )
    if stop is None:
        raise SystemExit(f"{MAIN_ACTIVITY}: {label} end not found")
    if any(
        "Lcom/vk/music/updater/UpdateChecker;->check" in line
        for line in lines[start:stop]
    ):
        print(f"MainActivity: updater call present in {label}")
        return
    super_at = next(
        (
            i
            for i in range(start + 1, stop)
            if lines[i].strip().startswith("invoke-super") and super_marker in lines[i]
        ),
        None,
    )
    if super_at is None:
        if required:
            raise SystemExit(f"{MAIN_ACTIVITY}: super.{label} not found")
        print(f"MainActivity: super.{label} not found, skipped")
        return
    lines.insert(super_at + 1, INVOKE)
    write_text(path, "\n".join(lines), newline)
    print(f"MainActivity: updater call added to {label}")


def install_call(work: Path) -> None:
    path = work / MAIN_ACTIVITY
    if not path.is_file():
        raise SystemExit(f"missing activity: {path}")
    inject_check(
        work,
        lambda line: line.strip() == METHOD,
        "->onCreate(Landroid/os/Bundle;)V",
        "onCreate",
        True,
    )
    inject_check(
        work,
        lambda line: line.strip().startswith(".method ") and " onResume()V" in line,
        "->onResume()V",
        "onResume",
        False,
    )


def main() -> int:
    work = Path(sys.argv[1])
    if not work.is_dir():
        print(f"missing work dir: {work}")
        return 1
    value = revision()
    install_smali(work)
    install_revision(work, value)
    install_permission(work)
    install_call(work)
    return 0


if __name__ == "__main__":
    sys.exit(main())
