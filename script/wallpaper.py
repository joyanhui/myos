#!/usr/bin/env python3
import argparse
import fcntl
import hashlib
import os
import random
import shutil
import subprocess
import sys
from http.client import HTTPException
from pathlib import Path
from urllib.parse import quote, unquote, urlsplit
from urllib.request import urlopen

VIDEO_URLS = (
    "https://github.com/joyanhui/public/raw/refs/heads/main/wallpaper/pc-dynamic/冷光回眸·黑发银饰少女.mp4",
    "https://github.com/joyanhui/public/raw/refs/heads/main/wallpaper/pc-dynamic/竹影浮光中的古风少女.mp4",
    "https://github.com/joyanhui/public/raw/refs/heads/main/wallpaper/pc-dynamic/紫发少女·星辉凝望.mp4",
    "https://github.com/joyanhui/public/raw/refs/heads/main/wallpaper/pc-dynamic/蓝瞳少女·流光轻拂.mp4",
    "https://github.com/joyanhui/public/raw/refs/heads/main/wallpaper/pc-dynamic/绯光映入星色眼眸.mp4",
    "https://github.com/joyanhui/public/raw/refs/heads/main/wallpaper/pc-dynamic/彩瞳少女特写_碎光倒影.mp4",
)
MAX_CACHED_VIDEOS = 4
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp", ".bmp"}
VIDEO_SUFFIXES = {".mp4", ".webm", ".mkv", ".mov", ".m4v", ".avi", ".gif"}
UNIT = "myos-wallpaper.service"


def require_env(name):
    value = os.environ.get(name)
    if not value:
        raise RuntimeError(f"{name} is required")
    return value


def notify(*messages):
    try:
        subprocess.run(
            ["notify-send", "-a", "Wallpaper", "-t", "2000", "--", *messages],
            stderr=subprocess.DEVNULL,
            check=False,
        )
    except OSError:
        pass


def wallpaper_is_active():
    return (
        subprocess.run(
            ["systemctl", "--user", "is-active", "--quiet", UNIT], check=False
        ).returncode
        == 0
    )


def usable_file(path):
    return path.is_file() and os.access(path, os.R_OK) and path.stat().st_size > 0


def is_previous(source, previous):
    if str(source) == previous:
        return True
    if isinstance(source, Path) and previous.startswith("/"):
        try:
            return source.samefile(previous)
        except OSError:
            pass
    return False


def select_wallpaper(mode, location, previous):
    if mode == "dynamic" and not location:
        candidates = VIDEO_URLS
        if not candidates:
            raise RuntimeError("No online video wallpaper configured")
    else:
        path = Path(location or Path(require_env("REPO_DIR")) / "static_file/wallpaper")
        path = path.resolve(strict=True)
        if not path.is_dir():
            return path
        suffixes = IMAGE_SUFFIXES if mode == "static" else VIDEO_SUFFIXES
        candidates = [
            file
            for file in path.iterdir()
            if not file.name.startswith(".")
            and file.suffix.lower() in suffixes
            and usable_file(file)
        ]
        if not candidates:
            raise RuntimeError(f"No usable wallpaper: {path}")

    alternatives = [
        source for source in candidates if not is_previous(source, previous)
    ]
    if alternatives:
        return random.choice(alternatives)
    if wallpaper_is_active():
        notify("只有一个壁纸无法切换")
        return None
    return random.choice(candidates)


def cached_video(url, cache_dir):
    cache_dir.mkdir(mode=0o700, exist_ok=True)
    target = cache_dir / f"{hashlib.sha256(url.encode()).hexdigest()}.mp4"
    if usable_file(target):
        target.touch()
        return target

    parts = urlsplit(url)
    request_url = parts._replace(path=quote(parts.path, safe="/%")).geturl()
    partial = cache_dir / "download.part"
    try:
        notify("正在下载动态壁纸", unquote(Path(parts.path).name))
        with urlopen(request_url, timeout=30) as response, partial.open("wb") as output:
            if (
                response.status != 200
                or response.headers.get_content_maintype() == "text"
            ):
                raise OSError(
                    f"Unexpected video response (HTTP {response.status}): {url}"
                )
            length = response.headers.get("Content-Length")
            shutil.copyfileobj(response, output)
        size = partial.stat().st_size
        if not size or (length is not None and size != int(length)):
            raise OSError(f"Incomplete wallpaper download: {url}")

        cached = sorted(
            (
                file
                for file in cache_dir.glob("*.mp4")
                if file != target and file.is_file()
            ),
            key=lambda file: file.stat().st_mtime_ns,
            reverse=True,
        )
        for old in cached[MAX_CACHED_VIDEOS - 1 :]:
            old.unlink()
        partial.replace(target)
    finally:
        partial.unlink(missing_ok=True)
    return target


def play_wallpaper(file, display):
    if not usable_file(file):
        raise RuntimeError(f"No usable wallpaper: {file}")
    suffix = file.suffix.lower()
    if suffix in IMAGE_SUFFIXES:
        player = ["swaybg", "-i", str(file), "-m", "fill"]
        message = "图片地址切换成功"
    elif suffix in VIDEO_SUFFIXES:
        player = ["mpvpaper", "-p", "-o", "no-audio loop panscan=1", "ALL", str(file)]
        message = "视频壁纸切换成功"
    else:
        raise RuntimeError(f"Unsupported wallpaper: {file}")

    subprocess.run(
        ["systemctl", "--user", "stop", UNIT], stderr=subprocess.DEVNULL, check=False
    )
    subprocess.run(
        [
            "systemd-run",
            "--user",
            "--quiet",
            "--collect",
            f"--unit={UNIT}",
            "--service-type=exec",
            "--expand-environment=no",
            f"--setenv=WAYLAND_DISPLAY={display}",
            "-p",
            "PartOf=graphical-session.target",
            "-p",
            "TimeoutStopSec=1s",
            "--",
            *player,
        ],
        check=True,
    )
    if not wallpaper_is_active():
        raise RuntimeError(f"Wallpaper failed to start: {file}")
    return message


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "mode", nargs="?", choices=("static", "dynamic"), default="static"
    )
    parser.add_argument("path", nargs="?", metavar="directory|file")
    args = parser.parse_args()

    runtime_dir = Path(require_env("XDG_RUNTIME_DIR"))
    state_dir = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
    state = state_dir / "myos-wallpaper-last"
    with (runtime_dir / "wallpaper.lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return

        try:
            previous = state.read_text(
                encoding="utf-8", errors="surrogateescape"
            ).rstrip("\n")
        except OSError:
            previous = ""
        source = select_wallpaper(args.mode, args.path, previous)
        if source is None:
            return
        display = require_env("WAYLAND_DISPLAY")
        if isinstance(source, str):
            name = unquote(Path(urlsplit(source).path).name)
            try:
                file = cached_video(source, runtime_dir / "myos-wallpaper")
            except (OSError, HTTPException, ValueError):
                notify("在线壁纸下载失败", name)
                raise
        else:
            file = source
            name = str(file)

        message = play_wallpaper(file, display)
        state_dir.mkdir(parents=True, exist_ok=True)
        state.write_text(f"{source}\n", encoding="utf-8", errors="surrogateescape")
        notify(message, name)


if __name__ == "__main__":
    try:
        main()
    except (
        OSError,
        HTTPException,
        RuntimeError,
        ValueError,
        subprocess.CalledProcessError,
    ) as error:
        sys.exit(f"Wallpaper: {error}")
