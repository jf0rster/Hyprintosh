#!/usr/bin/env python3
import json
import subprocess

def get_active_window():
    try:
        result = subprocess.run(
            ["hyprctl", "activewindow", "-j"],
            capture_output=True, text=True, timeout=2
        )
        if not result.stdout.strip():
            return {"text": "Kein Fenster"}

        data = json.loads(result.stdout)
        title = data.get("title") or data.get("class") or "Unbenannt"
        return {"text": title[:120]}   # etwas Puffer

    except Exception:
        return {"text": "N/A"}

if __name__ == "__main__":
    print(json.dumps(get_active_window()))