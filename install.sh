#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.config-backup-$TIMESTAMP"
LOG_FILE="/tmp/lucid-dotfiles-install-$TIMESTAMP.log"

# Colors for CLI mode
BOLD="\033[1m"
CYAN="\033[36m"
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"
RESET="\033[0m"

MODE="auto"
AUTO_YES=0
RESTORE_DIR=""

usage() {
    cat <<EOF
Lucid Dotfiles Installer (CachyOS / Arch + Hyprland)

Usage:
  ./install.sh                  Auto-detect GUI (Zenity) or CLI mode
  ./install.sh --gui            Force Zenity GUI installer
  ./install.sh --cli            Force interactive terminal installer
  ./install.sh --yes            Non-interactive CLI install (all steps)
  ./install.sh --restore <dir>  Restore a previous ~/.config-backup-* folder
  ./install.sh --help           Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --gui) MODE="gui"; shift ;;
        --cli) MODE="cli"; shift ;;
        --yes|-y) MODE="cli"; AUTO_YES=1; shift ;;
        --restore)
            RESTORE_DIR="${2:-}"
            [[ -n "$RESTORE_DIR" ]] || { echo "Error: --restore requires a backup directory path."; exit 1; }
            shift 2
            ;;
        --help|-h) usage; exit 0 ;;
        *) echo "Unknown option: $1"; usage; exit 1 ;;
    esac
done

# ---- Restore mode ----
if [[ -n "$RESTORE_DIR" ]]; then
    if [[ ! -d "$RESTORE_DIR" ]]; then
        echo -e "${RED}Backup directory not found:${RESET} $RESTORE_DIR"
        exit 1
    fi
    echo -e "${CYAN}==> Restoring configs from:${RESET} $RESTORE_DIR"
    pkill -x qs 2>/dev/null || true
    pkill -x quickshell 2>/dev/null || true

    # Remove newly created config folders/files that did not exist before install
    if [[ -f "$RESTORE_DIR/.lucid-created-items" ]]; then
        while IFS= read -r item; do
            [[ -n "$item" && "$item" != */* && "$item" != "." && "$item" != ".." ]] || continue
            if [[ -e "$HOME/.config/$item" ]]; then
                echo "    Removing newly added ~/.config/$item"
                rm -rf "${HOME:?}/.config/$item"
            fi
        done < "$RESTORE_DIR/.lucid-created-items"
    fi

    # Restore backed-up configs (excluding internal manifest)
    for entry in "$RESTORE_DIR"/*; do
        [[ -e "$entry" ]] || continue
        cp -a "$entry" "$HOME/.config/"
    done

    if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
        hyprctl reload || true
    fi
    echo -e "${GREEN}✓ Clean restore complete!${RESET} Log out and log back in for all changes to apply."
    exit 0
fi

# Detect GUI availability (prefer aesthetic GTK4+Libadwaita app, fallback to Zenity, then CLI)
has_gtk4_gui() {
    [[ -f "$REPO_DIR/installer_gui.py" ]] \
        && command -v python3 >/dev/null 2>&1 \
        && python3 -c "import gi; gi.require_version('Gtk','4.0'); gi.require_version('Adw','1'); from gi.repository import Gtk, Adw" 2>/dev/null
}

if [[ "$MODE" == "auto" || "$MODE" == "gui" ]]; then
    if [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]] && has_gtk4_gui; then
        exec python3 "$REPO_DIR/installer_gui.py"
    fi
fi

if [[ "$MODE" == "auto" ]]; then
    if [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]] && command -v zenity >/dev/null 2>&1; then
        MODE="gui"
    else
        MODE="cli"
    fi
elif [[ "$MODE" == "gui" ]] && ! command -v zenity >/dev/null 2>&1; then
    echo -e "${YELLOW}GTK4/Zenity not found — falling back to CLI mode. (Install with: sudo pacman -S zenity)${RESET}"
    MODE="cli"
fi

# Detect existing Noctalia setup
HAS_NOCTALIA=0
if [[ -d "$HOME/.config/noctalia" ]] \
    || grep -rqs "noctalia" "$HOME/.config/hypr" 2>/dev/null \
    || pgrep -f "noctalia" >/dev/null 2>&1; then
    HAS_NOCTALIA=1
fi

# Default component selections
DO_CORE=1
DO_APPS=0
DO_AUR=0
DO_DOTFILES=1
DO_ZEN=1
DO_SPICETIFY=1

# Helper: acquire sudo credentials cleanly for GUI or CLI
ensure_sudo() {
    if sudo -n true 2>/dev/null; then
        return 0
    fi
    if [[ "$MODE" == "gui" ]]; then
        local pass
        pass=$(zenity --password --title="Lucid Dotfiles Installer" --text="Administrator password is required to install packages / set Spicetify permissions:" 2>/dev/null) || return 1
        printf '%s\n' "$pass" | sudo -S -v 2>/dev/null || {
            zenity --error --title="Authentication Failed" --text="Incorrect sudo password. Skipping privileged steps." 2>/dev/null || true
            return 1
        }
    else
        sudo -v
    fi
}

# ---- Core installation steps ----
step_core() {
    [[ -f "$REPO_DIR/packages-core.txt" ]] || return 0
    echo "[step] Installing core desktop packages (packages-core.txt)..." | tee -a "$LOG_FILE"
    sudo pacman -S --needed --noconfirm - < "$REPO_DIR/packages-core.txt" >> "$LOG_FILE" 2>&1 || true
}

step_apps() {
    [[ -f "$REPO_DIR/packages-apps.txt" ]] || return 0
    echo "[step] Installing optional daily apps (packages-apps.txt)..." | tee -a "$LOG_FILE"
    sudo pacman -S --needed --noconfirm - < "$REPO_DIR/packages-apps.txt" >> "$LOG_FILE" 2>&1 || true
}

step_aur() {
    [[ -f "$REPO_DIR/packages-aur.txt" ]] || return 0
    echo "[step] Installing AUR packages..." | tee -a "$LOG_FILE"
    if command -v paru >/dev/null 2>&1; then
        paru -S --needed --noconfirm - < "$REPO_DIR/packages-aur.txt" >> "$LOG_FILE" 2>&1 || true
    elif command -v yay >/dev/null 2>&1; then
        yay -S --needed --noconfirm - < "$REPO_DIR/packages-aur.txt" >> "$LOG_FILE" 2>&1 || true
    else
        echo "[warn] paru/yay not found, skipping AUR packages." | tee -a "$LOG_FILE"
    fi
}

step_dotfiles() {
    echo "[step] Backing up existing configs to $BACKUP_DIR..." | tee -a "$LOG_FILE"
    mkdir -p "$HOME/.config"

    # Backup existing Noctalia config if present
    if [[ -d "$HOME/.config/noctalia" ]]; then
        mkdir -p "$BACKUP_DIR"
        cp -a "$HOME/.config/noctalia" "$BACKUP_DIR/"
        echo "[info] Backed up ~/.config/noctalia -> $BACKUP_DIR/noctalia" | tee -a "$LOG_FILE"
    fi

    # Backup every config item that will be replaced, and record newly created ones for clean --restore
    mkdir -p "$BACKUP_DIR"
    : > "$BACKUP_DIR/.lucid-created-items"
    for item in "$REPO_DIR"/config/*; do
        local name
        name="$(basename "$item")"
        if [[ -e "$HOME/.config/$name" ]]; then
            cp -a "$HOME/.config/$name" "$BACKUP_DIR/"
        else
            printf '%s\n' "$name" >> "$BACKUP_DIR/.lucid-created-items"
        fi
    done

    # Stop Noctalia / old Quickshell cleanly before switching to Lucid
    if [[ $HAS_NOCTALIA -eq 1 ]]; then
        echo "[info] Noctalia detected — stopping old shell processes for clean migration to Lucid..." | tee -a "$LOG_FILE"
        pkill -f "noctalia" 2>/dev/null || true
        pkill -x qs 2>/dev/null || true
        pkill -x quickshell 2>/dev/null || true
        sleep 0.5
    fi

    echo "[step] Applying Lucid & Hyprland configs to ~/.config/..." | tee -a "$LOG_FILE"
    cp -a "$REPO_DIR"/config/* "$HOME/.config/"
}

step_zen() {
    if command -v xdg-mime >/dev/null 2>&1 && [[ -f /usr/share/applications/zen.desktop ]]; then
        echo "[step] Setting Zen Browser as default browser..." | tee -a "$LOG_FILE"
        xdg-mime default zen.desktop x-scheme-handler/http x-scheme-handler/https text/html x-scheme-handler/about x-scheme-handler/unknown >> "$LOG_FILE" 2>&1 || true
    fi

    [[ -d "$REPO_DIR/zen-chrome" ]] || return 0
    echo "[step] Installing Zen Browser Nebula + Frosted Glass theme..." | tee -a "$LOG_FILE"
    local zen_profile=""
    if [[ -x "$HOME/.config/lucid/setup-zen.sh" ]]; then
        "$HOME/.config/lucid/setup-zen.sh" first-run >> "$LOG_FILE" 2>&1 || true
        "$HOME/.config/lucid/setup-zen.sh" install >> "$LOG_FILE" 2>&1 || true
        zen_profile="$("$HOME/.config/lucid/setup-zen.sh" profile 2>/dev/null || true)"
    fi

    if [[ -n "$zen_profile" && -d "$zen_profile" ]]; then
        mkdir -p "$zen_profile/chrome/JS"
        cp -a "$REPO_DIR/zen-chrome/userChrome.css" "$zen_profile/chrome/"
        cp -a "$REPO_DIR/zen-chrome/userContent.css" "$zen_profile/chrome/"
        cp -a "$REPO_DIR/zen-chrome/nebula" "$zen_profile/chrome/"
        cp -a "$REPO_DIR/zen-chrome/JS/nebula.uc.js" "$zen_profile/chrome/JS/"
        cp -a "$REPO_DIR/zen-chrome/user.js" "$zen_profile/"
        echo "[info] Zen theme installed to: $zen_profile" | tee -a "$LOG_FILE"
    else
        echo "[warn] Zen profile not found yet. Launch Zen once, then re-run ./install.sh." | tee -a "$LOG_FILE"
    fi
}

step_spicetify() {
    if command -v spicetify >/dev/null 2>&1 && [[ -d /opt/spotify ]]; then
        echo "[step] Configuring Spicetify permissions..." | tee -a "$LOG_FILE"
        sudo chmod a+wr /opt/spotify >> "$LOG_FILE" 2>&1 || true
        sudo chmod a+wr /opt/spotify/Apps -R >> "$LOG_FILE" 2>&1 || true
        if [[ -f "$HOME/.config/spotify/prefs" ]]; then
            spicetify backup apply >> "$LOG_FILE" 2>&1 || true
        else
            echo "[info] Open Spotify once and log in, then run: spicetify backup apply" | tee -a "$LOG_FILE"
        fi
    else
        echo "[info] Spotify or spicetify-cli not detected, skipping Spicetify setup." | tee -a "$LOG_FILE"
    fi
}

step_reload() {
    if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
        echo "[step] Reloading Hyprland..." | tee -a "$LOG_FILE"
        hyprctl reload >> "$LOG_FILE" 2>&1 || true
        if [[ -x "$HOME/.config/lucid/launch-shell.sh" ]] && ! pgrep -x qs >/dev/null 2>&1; then
            nohup "$HOME/.config/lucid/launch-shell.sh" >/dev/null 2>&1 &
        fi
    fi
}

# ---- GUI Flow (Zenity) ----
run_gui() {
    local intro_msg="Welcome to the <b>Lucid Dotfiles Installer</b> for CachyOS / Arch + Hyprland.\n\n"
    if [[ $HAS_NOCTALIA -eq 1 ]]; then
        intro_msg+="<b>Noctalia detected!</b> This installer will safely back up your existing Noctalia &amp; Hyprland configs and migrate your desktop cleanly to <b>Lucid (Quickshell)</b>.\n\n"
    else
        intro_msg+="Existing configs in <code>~/.config</code> will be backed up automatically before applying <b>Lucid (Quickshell)</b>.\n\n"
    fi
    intro_msg+="Backup folder: <code>$BACKUP_DIR</code>\nDo you want to continue?"

    zenity --question \
        --title="Lucid Dotfiles Installer" \
        --width=480 \
        --ok-label="Continue" \
        --cancel-label="Cancel" \
        --text="$intro_msg" 2>/dev/null || exit 0

    local choices
    choices=$(zenity --list --checklist \
        --title="Select Components to Install" \
        --width=580 --height=340 \
        --text="Choose what you want to install or apply:" \
        --column="Install" --column="ID" --column="Description" \
        --hide-column=2 \
        TRUE  "core"      "Install core Hyprland + Lucid packages (packages-core.txt)" \
        FALSE "apps"      "Install optional daily apps (Zen, Discord, OBS, Steam, etc.)" \
        FALSE "aur"       "Install optional AUR apps via paru/yay (Spotify, VS Code, Spicetify)" \
        TRUE  "dotfiles"  "Migrate Noctalia/Hyprland configs & apply Lucid dotfiles" \
        TRUE  "zen"       "Set Zen Browser default + Nebula Frosted Glass theme" \
        TRUE  "spicetify" "Configure Spicetify permissions (/opt/spotify)" \
        2>/dev/null) || exit 0

    DO_CORE=0; DO_APPS=0; DO_AUR=0; DO_DOTFILES=0; DO_ZEN=0; DO_SPICETIFY=0
    IFS='|' read -ra selected <<< "$choices"
    for item in "${selected[@]}"; do
        case "$item" in
            core) DO_CORE=1 ;;
            apps) DO_APPS=1 ;;
            aur) DO_AUR=1 ;;
            dotfiles) DO_DOTFILES=1 ;;
            zen) DO_ZEN=1 ;;
            spicetify) DO_SPICETIFY=1 ;;
        esac
    done

    if [[ $DO_CORE -eq 1 || $DO_APPS -eq 1 || $DO_AUR -eq 1 || $DO_SPICETIFY -eq 1 ]]; then
        ensure_sudo || { DO_CORE=0; DO_APPS=0; DO_AUR=0; DO_SPICETIFY=0; }
    fi

    (
        echo "5";  echo "# Starting Lucid Dotfiles installation..."
        if [[ $DO_CORE -eq 1 ]]; then
            echo "20"; echo "# Installing core desktop packages..."
            step_core
        fi
        if [[ $DO_APPS -eq 1 ]]; then
            echo "35"; echo "# Installing optional daily apps..."
            step_apps
        fi
        if [[ $DO_AUR -eq 1 ]]; then
            echo "50"; echo "# Installing AUR packages..."
            step_aur
        fi
        if [[ $DO_DOTFILES -eq 1 ]]; then
            echo "65"; echo "# Backing up old configs & migrating to Lucid..."
            step_dotfiles
        fi
        if [[ $DO_ZEN -eq 1 ]]; then
            echo "80"; echo "# Configuring Zen Browser & Nebula Frosted Glass theme..."
            step_zen
        fi
        if [[ $DO_SPICETIFY -eq 1 ]]; then
            echo "90"; echo "# Configuring Spicetify..."
            step_spicetify
        fi
        echo "95"; echo "# Reloading Hyprland..."
        step_reload
        echo "100"; echo "# Installation complete!"
    ) | zenity --progress \
        --title="Installing Lucid Dotfiles..." \
        --width=460 \
        --percentage=0 \
        --auto-close \
        --no-cancel 2>/dev/null

    zenity --info \
        --title="Lucid Dotfiles Installed!" \
        --width=500 \
        --text="<b>Installation complete!</b>\n\n• Backup saved to: <code>$BACKUP_DIR</code>\n• Full log: <code>$LOG_FILE</code>\n• Rollback anytime: <code>./install.sh --restore $BACKUP_DIR</code>\n\nPlease <b>log out and log back in</b> (or reboot) for all settings to take full effect." 2>/dev/null || true
}

# ---- CLI Flow ----
run_cli() {
    echo -e "${BOLD}${CYAN}==================================================${RESET}"
    echo -e "${BOLD}${CYAN}   Lucid Dotfiles Installer (CachyOS + Hyprland)  ${RESET}"
    echo -e "${BOLD}${CYAN}==================================================${RESET}"
    if [[ $HAS_NOCTALIA -eq 1 ]]; then
        echo -e "${YELLOW}• Noctalia detected:${RESET} existing Noctalia & Hyprland configs will be"
        echo -e "  backed up to ${BOLD}$BACKUP_DIR${RESET} and migrated cleanly to ${BOLD}Lucid${RESET}."
    else
        echo -e "• Existing configs will be backed up to ${BOLD}$BACKUP_DIR${RESET}."
    fi
    echo ""

    if [[ $AUTO_YES -eq 0 ]]; then
        read -rp "1. Install core Hyprland + Lucid packages (packages-core.txt)? [Y/n] " a
        [[ "${a:-Y}" =~ ^[Yy]$ ]] || DO_CORE=0

        read -rp "2. Install optional daily apps (packages-apps.txt)? [y/N] " a
        [[ "${a:-N}" =~ ^[Yy]$ ]] && DO_APPS=1 || DO_APPS=0

        read -rp "3. Install optional AUR apps via paru/yay (packages-aur.txt)? [y/N] " a
        [[ "${a:-N}" =~ ^[Yy]$ ]] && DO_AUR=1 || DO_AUR=0

        read -rp "4. Backup old configs & apply Lucid + Hyprland dotfiles? [Y/n] " a
        [[ "${a:-Y}" =~ ^[Yy]$ ]] || DO_DOTFILES=0

        read -rp "5. Set Zen Browser default & install Nebula Frosted Glass theme? [Y/n] " a
        [[ "${a:-Y}" =~ ^[Yy]$ ]] || DO_ZEN=0

        read -rp "6. Configure Spicetify permissions (/opt/spotify)? [Y/n] " a
        [[ "${a:-Y}" =~ ^[Yy]$ ]] || DO_SPICETIFY=0
    fi

    if [[ $DO_CORE -eq 1 || $DO_APPS -eq 1 || $DO_AUR -eq 1 || $DO_SPICETIFY -eq 1 ]]; then
        ensure_sudo
    fi

    [[ $DO_CORE -eq 1 ]]      && { echo -e "${CYAN}==> Installing core packages...${RESET}"; step_core; }
    [[ $DO_APPS -eq 1 ]]      && { echo -e "${CYAN}==> Installing optional daily apps...${RESET}"; step_apps; }
    [[ $DO_AUR -eq 1 ]]       && { echo -e "${CYAN}==> Installing AUR packages...${RESET}"; step_aur; }
    [[ $DO_DOTFILES -eq 1 ]]  && { echo -e "${CYAN}==> Migrating & applying Lucid dotfiles...${RESET}"; step_dotfiles; }
    [[ $DO_ZEN -eq 1 ]]       && { echo -e "${CYAN}==> Setting up Zen Browser + Nebula theme...${RESET}"; step_zen; }
    [[ $DO_SPICETIFY -eq 1 ]] && { echo -e "${CYAN}==> Configuring Spicetify...${RESET}"; step_spicetify; }
    step_reload

    echo ""
    echo -e "${GREEN}${BOLD}✓ Done!${RESET} Log out and log back in (or reboot) for all settings to take full effect."
    echo -e "  Backup:   ${BOLD}$BACKUP_DIR${RESET}"
    echo -e "  Log:      ${BOLD}$LOG_FILE${RESET}"
    echo -e "  Rollback: ${BOLD}./install.sh --restore \"$BACKUP_DIR\"${RESET}"
}

if [[ "$MODE" == "gui" ]]; then
    run_gui
else
    run_cli
fi
