#!/usr/bin/env python3
import json
import subprocess
import time
import os

ICON = ""
MAX_LENGTH = 50
INTERVAL = 2
PLAYER = "spotify"
CACHE = os.path.expanduser("~/.cache/waybar/spotify_cover")
os.makedirs(CACHE, exist_ok=True)

def get_metadata():
    try:
        status = subprocess.check_output(["playerctl", "-p", PLAYER, "status"], text=True).strip()
        artist = subprocess.check_output(["playerctl", "-p", PLAYER, "metadata", "xesam:artist"], text=True).strip()
        title = subprocess.check_output(["playerctl", "-p", PLAYER, "metadata", "xesam:title"], text=True).strip()
        art_url = subprocess.check_output(["playerctl", "-p", PLAYER, "metadata", "mpris:artUrl"], text=True).strip()

        artist = artist or "Unknown"
        title = title or "Unknown"

        text = f"{artist} – {title}"
        if len(text) > MAX_LENGTH:
            text = text[:MAX_LENGTH-3] + "..."

        status_icon = "" if status.lower() == "playing" else ""

        cover_path = None
        if art_url.startswith("https://"):
            filename = os.path.join(CACHE, "cover.jpg")        # ← fester Name (Hover funktioniert)
            cover_path = filename
            try:
                subprocess.run(["curl", "-sL", art_url, "-o", filename], check=True, timeout=5)
            except Exception:
                cover_path = None

        return {
            "icon": ICON,
            "text": f"{status_icon} {text}",
            "tooltip": "Klick zum Play/Pause",
            "class": status.lower()
        }

    except subprocess.CalledProcessError:
        return {"icon": "🎵", "text": "Kein Player aktiv", "class": "stopped"}
    except Exception:
        return {"icon": "🎵", "text": "Media Player Fehler", "class": "stopped"}

if __name__ == "__main__":
    while True:
        print(json.dumps(get_metadata()), flush=True)
        time.sleep(INTERVAL)