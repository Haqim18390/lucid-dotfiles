#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

echo "==> CachyOS Hyprland (Lucid) Dotfiles Installer"
echo "    Source: $REPO_DIR"
echo ""

# 1. Install native packages
if [[ -f "$REPO_DIR/packages-native.txt" ]]; then
    read -rp "Install native pacman packages from packages-native.txt? [Y/n] " ans
    if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
        sudo pacman -S --needed --noconfirm - < "$REPO_DIR/packages-native.txt" || true
    fi
fi

# 2. Install AUR packages
if [[ -f "$REPO_DIR/packages-aur.txt" ]]; then
    read -rp "Install AUR packages from packages-aur.txt (paru/yay)? [Y/n] " ans
    if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
        if command -v paru >/dev/null 2>&1; then
            paru -S --needed --noconfirm - < "$REPO_DIR/packages-aur.txt" || true
        elif command -v yay >/dev/null 2>&1; then
            yay -S --needed --noconfirm - < "$REPO_DIR/packages-aur.txt" || true
        else
            echo "Warning: paru/yay not found. Skipping AUR packages."
        fi
    fi
fi

# 3. Backup existing ~/.config items & copy dotfiles
echo "==> Backing up existing configs to $BACKUP_DIR (if any)..."
mkdir -p "$HOME/.config"
backed_up=0
for item in "$REPO_DIR"/config/*; do
    name="$(basename "$item")"
    if [[ -e "$HOME/.config/$name" ]]; then
        mkdir -p "$BACKUP_DIR"
        cp -a "$HOME/.config/$name" "$BACKUP_DIR/"
        backed_up=1
    fi
done
[[ $backed_up -eq 0 ]] && echo "    No existing configs needed backup."

echo "==> Copying configs to ~/.config/..."
cp -a "$REPO_DIR"/config/* "$HOME/.config/"

# 4. Default browser -> Zen Browser
if command -v xdg-mime >/dev/null 2>&1 && [[ -f /usr/share/applications/zen.desktop ]]; then
    echo "==> Setting Zen Browser as default browser..."
    xdg-mime default zen.desktop x-scheme-handler/http x-scheme-handler/https text/html x-scheme-handler/about x-scheme-handler/unknown || true
fi

# 5. Zen Browser Nebula + Frosted Glass theme
if [[ -d "$REPO_DIR/zen-chrome" ]]; then
    echo "==> Setting up Zen Browser theme (Nebula + Frosted Glass)..."
    if [[ -x "$HOME/.config/lucid/setup-zen.sh" ]]; then
        "$HOME/.config/lucid/setup-zen.sh" first-run || true
        "$HOME/.config/lucid/setup-zen.sh" install || true
        ZEN_PROFILE="$("$HOME/.config/lucid/setup-zen.sh" profile 2>/dev/null || true)"
    else
        ZEN_PROFILE=""
    fi

    if [[ -n "$ZEN_PROFILE" && -d "$ZEN_PROFILE" ]]; then
        mkdir -p "$ZEN_PROFILE/chrome/JS"
        cp -a "$REPO_DIR/zen-chrome/userChrome.css" "$ZEN_PROFILE/chrome/"
        cp -a "$REPO_DIR/zen-chrome/userContent.css" "$ZEN_PROFILE/chrome/"
        cp -a "$REPO_DIR/zen-chrome/nebula" "$ZEN_PROFILE/chrome/"
        cp -a "$REPO_DIR/zen-chrome/JS/nebula.uc.js" "$ZEN_PROFILE/chrome/JS/"
        cp -a "$REPO_DIR/zen-chrome/user.js" "$ZEN_PROFILE/"
        echo "    Zen theme installed to: $ZEN_PROFILE"
    else
        echo "    Zen profile not found yet. Launch Zen once, then re-run this script or copy zen-chrome/ manually."
    fi
fi

# 6. Spicetify (optional, only if Spotify is installed)
if command -v spicetify >/dev/null 2>&1 && [[ -d /opt/spotify ]]; then
    read -rp "Configure Spicetify permissions for /opt/spotify? [Y/n] " ans
    if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
        sudo chmod a+wr /opt/spotify
        sudo chmod a+wr /opt/spotify/Apps -R
        if [[ -f "$HOME/.config/spotify/prefs" ]]; then
            spicetify backup apply || true
        else
            echo "    Open Spotify once and log in, then run: spicetify backup apply"
        fi
    fi
fi

# 7. Reload Hyprland if currently running
if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    echo "==> Reloading Hyprland..."
    hyprctl reload || true
fi

echo ""
echo "==> Done! Log out and log back in (or reboot) for all settings to take full effect."
