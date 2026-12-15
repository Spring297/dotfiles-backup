#!/usr/bin/env python3

import os
import json
import socket
import subprocess
import time
import tempfile
from pathlib import Path

# Midnight Radio
# Late Night Vaporwave Desktop Soundtrack

MUSIC = Path.home() / ".local/share/midnight-radio/Sun.mp3"

VOLUME = 50
FADE_STEP = 4
CHECK_INTERVAL = 0.15
RESUME_DELAY = 0.5

if not MUSIC.is_file():
    raise SystemExit(f"Music file not found: {MUSIC}")

def other_audio_playing():
    try:
        streams = json.loads(subprocess.check_output(
            ["pactl", "-f", "json", "list", "sink-inputs"],
            timeout=2
        ))

        for stream in streams:
            props = stream.get("properties", {})

            if props.get("application.name") == "Midnight Radio":
                continue

            if str(props.get("application.process.id")) == str(player.pid):
                continue

            if not stream.get("corked", True) and not stream.get("mute", False):
                return True

        return False

    except (subprocess.SubprocessError, ValueError, OSError):
        return True

with tempfile.TemporaryDirectory(
    prefix="midnight-radio-",
    dir=os.environ.get("XDG_RUNTIME_DIR")
) as runtime:

    ipc = str(Path(runtime) / "mpv.sock")

    player = subprocess.Popen([
        "mpv",
        "--no-config",
        "--no-video",
        "--no-terminal",
        "--ao=pulse",
        "--loop-file=inf",
        "--audio-client-name=Midnight Radio",
        "--volume=0",
        "--pause=yes",
        f"--input-ipc-server={ipc}",
        str(MUSIC)
    ])

    def command(*args):
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as sock:
            sock.settimeout(2)
            sock.connect(ipc)
            sock.sendall(
                (json.dumps({"command": list(args)}) + "\n").encode()
            )

    try:
        for _ in range(100):
            if os.path.exists(ipc):
                break
            if player.poll() is not None:
                raise RuntimeError("MPV failed to start")
            time.sleep(0.1)

        volume = 0
        paused = True
        last_audio = time.monotonic()

        while player.poll() is None:
            now = time.monotonic()
            busy = other_audio_playing()

            if busy:
                last_audio = now

            if busy or now - last_audio < RESUME_DELAY:
                target = 0
            else:
                target = VOLUME

            if target > 0 and paused:
                command("set_property", "pause", False)
                paused = False

            if volume < target:
                volume = min(volume + FADE_STEP, target)
                command("set_property", "volume", volume)

            elif volume > target:
                volume = max(volume - FADE_STEP * 2, target)
                command("set_property", "volume", volume)

            if volume == 0 and target == 0 and not paused:
                command("set_property", "pause", True)
                paused = True

            time.sleep(CHECK_INTERVAL)

    finally:
        if player.poll() is None:
            player.terminate()
            player.wait()
