!/bin/bash
# Update Menü mit wofi

TERMINAL="alacritty"

choice=$(echo -e "  System updaten\n  Nur Repo-Pakete\n  AUR + Repo (voll)\n  Verfügbare Updates anzeigen" \
    | wofi --dmenu --prompt "System Update" --width 320 --height 220 --style ~/.config/waybar/wofi-power.css 2>/dev/null)

case "$choice" in
    *"System updaten")
        $TERMINAL -e bash -c "paru -Syu; echo ''; read -p 'Fertig. Enter zum Schließen...'"
        ;;

    *"Nur Repo-Pakete")
        $TERMINAL -e bash -c "paru -Sy; paru -Su --repo; echo ''; read -p 'Fertig. Enter zum Schließen...'"
        ;;

    *"AUR + Repo (voll)")
        $TERMINAL -e bash -c "paru -Syu --devel; echo ''; read -p 'Fertig. Enter zum Schließen...'"
        ;;

    *"Verfügbare Updates anzeigen")
        $TERMINAL -e bash -c "paru -Qu; echo ''; read -p 'Enter zum Schließen...'"
        ;;
esac