#!/usr/bin/env bash
# ================================================
# Hyprintosh — Safe GitHub Update & Sync Script
# ================================================
# Fast-forward pulls upstream changes, syncs packages/configs/services
# via setup-hyprland.sh, preserves custom.lua & wallpapers, and reloads
# a live Hyprland session safely.

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
log()   { echo -e "${GREEN}[✓] $1${NC}"; }
warn()  { echo -e "${YELLOW}[!] $1${NC}"; }
error() { echo -e "${RED}[✗] $1${NC}" >&2; exit 1; }

usage() {
    cat <<'EOF'
Usage: ./update.sh [OPTIONS]
  -y, --yes     Skip confirmation prompt
  --stash       Stash local repo edits before pull and pop afterward
  --upgrade     Run full pacman -Syu even when no new packages were added
  --force       Re-sync configs, packages, and reloads even if up to date
  -h, --help    Show this help message
EOF
}

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSUME_YES=false; STASH=false; UPGRADE=false; FORCE=false
POST_PULL=false; STASHED=false; OLD_HEAD=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        -y|--yes)    ASSUME_YES=true ;;
        --stash)     STASH=true ;;
        --upgrade)   UPGRADE=true ;;
        --force)     FORCE=true ;;
        --stashed)   STASHED=true ;;
        --post-pull) [[ $# -ge 2 ]] || error "--post-pull requires a commit SHA."; POST_PULL=true; OLD_HEAD="$2"; shift ;;
        -h|--help)   usage; exit 0 ;;
        *)           error "Unknown option: $1 (see --help)" ;;
    esac
    shift
done

[[ $EUID -eq 0 ]] && error "Run as a normal user, not root."
git -C "$REPO_DIR" rev-parse --is-inside-work-tree &>/dev/null || error "$REPO_DIR is not a Git repository."

restore_stash() {
    [[ "$STASHED" == true ]] || return 0
    if git -C "$REPO_DIR" stash pop --quiet; then
        log "Restored stashed local edits."; STASHED=false
    else
        warn "git stash pop had conflicts — resolve with 'git status' (saved in 'git stash list')."
        return 1
    fi
}

# ── 1. Fetch & Fast-Forward Pull ────────────────
if [[ "$POST_PULL" == false ]]; then
    UPSTREAM="$(git -C "$REPO_DIR" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)"
    [[ -n "$UPSTREAM" ]] || error "No upstream branch configured. Run: git -C \"$REPO_DIR\" branch --set-upstream-to=origin/main"

    if [[ -n "$(git -C "$REPO_DIR" status --porcelain)" ]]; then
        if [[ "$STASH" == true ]]; then
            log "Stashing local changes..."
            git -C "$REPO_DIR" stash push --include-untracked -m "hyprintosh-update-$(date +'%Y-%m-%d_%H-%M')"
            STASHED=true
        else
            warn "Working tree has uncommitted changes:"
            git -C "$REPO_DIR" status -sb
            git -C "$REPO_DIR" diff --stat
            echo "Move personal tweaks into ~/.config/hypr/custom.lua, or re-run with: ./update.sh --stash"
            exit 1
        fi
    fi

    OLD_HEAD="$(git -C "$REPO_DIR" rev-parse HEAD)"
    log "Fetching updates from $UPSTREAM..."
    git -C "$REPO_DIR" fetch --tags --prune

    incoming="$(git -C "$REPO_DIR" rev-list --count "${OLD_HEAD}..${UPSTREAM}")"
    ahead="$(git -C "$REPO_DIR" rev-list --count "${UPSTREAM}..${OLD_HEAD}")"

    if [[ "$incoming" -eq 0 ]]; then
        if [[ "$FORCE" == false ]]; then restore_stash || true; log "Already up to date."; exit 0; fi
        log "Already up to date — running --force sync."
    else
        echo -e "${CYAN}Incoming commits ($incoming):${NC}"
        git -C "$REPO_DIR" log --oneline --no-decorate "${OLD_HEAD}..${UPSTREAM}"
        git -C "$REPO_DIR" diff --stat "${OLD_HEAD}..${UPSTREAM}"

        if [[ "$ahead" -gt 0 ]]; then
            restore_stash || true
            error "Local branch diverged ($ahead commit(s) ahead of $UPSTREAM). Reconcile with: git pull --rebase"
        fi
        if [[ "$ASSUME_YES" == false ]]; then
            read -rp "Apply update? (y/N): " confirm
            [[ "$confirm" =~ ^[Yy]$ ]] || { restore_stash || true; echo "Update cancelled."; exit 0; }
        fi
        if ! git -C "$REPO_DIR" pull --ff-only; then
            restore_stash || true
            error "Fast-forward pull failed. Reconcile manually with: git pull --rebase"
        fi
        log "Updated $(git -C "$REPO_DIR" rev-parse --short "$OLD_HEAD") → $(git -C "$REPO_DIR" rev-parse --short HEAD)."
    fi

    NEW_HEAD="$(git -C "$REPO_DIR" rev-parse HEAD)"
    if [[ "$OLD_HEAD" != "$NEW_HEAD" ]] && git -C "$REPO_DIR" diff --name-only "$OLD_HEAD..$NEW_HEAD" -- update.sh | grep -qx 'update.sh'; then
        chmod +x "$REPO_DIR/update.sh"
        reexec_args=(--post-pull "$OLD_HEAD" --yes)
        [[ "$UPGRADE" == true ]] && reexec_args+=(--upgrade)
        [[ "$STASHED" == true ]] && reexec_args+=(--stashed)
        exec "$REPO_DIR/update.sh" "${reexec_args[@]}"
    fi
fi

NEW_HEAD="$(git -C "$REPO_DIR" rev-parse HEAD)"
if ! restore_stash; then
    warn "Skipping sync & live reload until merge conflicts are resolved. Then run: ./setup-hyprland.sh --sync"
    exit 1
fi

# ── 2. Sync Packages, Configs & Services ────────
sync_args=(--sync --yes --old-head "$OLD_HEAD")
[[ "$UPGRADE" == true ]] && sync_args+=(--upgrade)
bash "$REPO_DIR/setup-hyprland.sh" "${sync_args[@]}"

# ── 3. Safe Live-Session Reloads ────────────────
changed_files=""
if [[ "$OLD_HEAD" != "$NEW_HEAD" ]]; then
    changed_files="$(git -C "$REPO_DIR" diff --name-only "$OLD_HEAD..$NEW_HEAD")"
fi
changed_match() { [[ "$OLD_HEAD" == "$NEW_HEAD" ]] || grep -Eq "$1" <<< "$changed_files"; }

if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && command -v hyprctl &>/dev/null; then
    if changed_match '^\.config/hypr/.*\.lua$'; then
        hyprctl reload >/dev/null 2>&1 && log "Hyprland reloaded." || warn "hyprctl reload failed."
        errs="$(hyprctl configerrors 2>/dev/null || true)"
        if [[ -n "$errs" ]]; then warn "Hyprland config errors:"; echo "$errs"; fi
    fi
    if changed_match '^\.config/hypr/modules/system\.lua$'; then
        warn "system.lua changed (env / permissions / autostart) — log out and back in for full effect."
    fi
    if changed_match '^\.config/waybar/' && pgrep -x waybar &>/dev/null; then
        systemctl --user is-active --quiet waybar.service 2>/dev/null \
            && systemctl --user restart waybar.service \
            || pkill -SIGUSR2 -x waybar 2>/dev/null || true
        log "Waybar reloaded."
    fi
    if changed_match '^\.config/nwg-dock-hyprland/' && pgrep -x nwg-dock-hyprland &>/dev/null; then
        "${XDG_CONFIG_HOME:-$HOME/.config}/nwg-dock-hyprland/dock.sh" restart
        log "App dock reloaded."
    fi
    if changed_match '^\.config/swaync/' && pgrep -x swaync &>/dev/null && command -v swaync-client &>/dev/null; then
        swaync-client -R -sw >/dev/null 2>&1 || true
        swaync-client -rs -sw >/dev/null 2>&1 || true
        log "SwayNC reloaded."
    fi
    for svc in hypridle hyprpaper hyprsunset; do
        if changed_match "^\.config/hypr/${svc}\.conf$" && systemctl --user is-active --quiet "${svc}.service" 2>/dev/null; then
            systemctl --user restart "${svc}.service" && log "Restarted ${svc}.service."
        fi
    done
else
    log "Not inside a live Hyprland session — changes will apply on next login."
fi

log "Hyprintosh update complete!"
