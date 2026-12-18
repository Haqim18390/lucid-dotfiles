# Changelog

All notable changes to **Lucid Dotfiles (CachyOS + Hyprland)** are documented here.

## [2026-12-18]

### Fixed
- **Live Wallpaper Carousel Snap-Back (`Dock.qml`):** Fixed a race condition where switching between live wallpapers caused the carousel to snap back to the previous wallpaper when `current_wallpaper` updated before `LiveWall.video`. `applyWallpaper()` now tracks the previous wallpaper in `requestedWallpapers`, and `desktopWallpaperChanged()` ignores intermediate `/lucid/live-frames/` updates until the live video switches.

### Added
- **Hardware-Agnostic Package Split:** Split `packages-native.txt` into portable `packages-core.txt` (Hyprland + Lucid essentials only, zero GPU/CPU drivers or kernels) and optional `packages-apps.txt` (daily apps).
- **MIT `LICENSE`:** Added MIT license to repository root.
- **GUI + CLI Installer (`install.sh` & `installer_gui.py`):**
  - Added custom **GTK4 + Libadwaita** GUI installer with preview hero card, toggle switches, live log drawer, and automatic fallback to Zenity → interactive CLI (`--cli`, `--yes`).
  - Added automatic **Hyprland + Noctalia → Lucid** detection and safe migration with timestamped backups (`~/.config-backup-<timestamp>`) and clean 1-command rollback (`./install.sh --restore <dir>`) that also removes newly created config folders via `.lucid-created-items`.
- **Showcase Media (`README.md` & `assets/`):**
  - Added 6 desktop showcase screenshots (Desktop, Kitty + Fastfetch, App Launcher, Live Wallpaper Picker, Clock & Weather Panel, Spotify Party Visualizer).
  - Added compressed 720p demo video (`assets/demo.mp4`) and auto-playing animated WebP preview (`assets/preview.webp`).
- **Package Lists:** Exported explicit `packages-native.txt` and `packages-aur.txt` for reproducible restores.

### Changed
- **Hyprland Keybindings (`config/lucid/keybinds.json`):**
  - Remapped `Super + F` to Toggle Maximize, `Super + Shift + F` to Toggle Fullscreen.
  - Added Minimize / Restore (`Super + N`) and Show / Hide Minimized Windows (`Super + Shift + N`).
  - Added layout-aware window / column swapping (`Super + Shift + Arrow`).
  - Remapped `Super + Q` to Close Window, `Super + Return` to Kitty, `Super + C` to VS Code, `Super + D` to Discord, `Super + M` to Spotify (`special:music`), and `Super + Shift + S` to Region Screenshot.
  - Enabled `binds.movefocus_cycles_fullscreen = true` so `Super + Arrow` moves focus even while maximized.
- **Trackpad Gestures (`config/hypr/modules/gestures.lua`):**
  - 3-finger Left/Right → Niri-style horizontal window scrolling (`scroll_move`).
  - 3-finger Up/Down → Cycle special workspaces.
  - 4-finger Left/Right → Switch workspaces.
  - 4-finger Up/Down → Toggle workspace overview.
- **Zen Browser Theme (`zen-chrome/`):**
  - Installed **Nebula** theme with custom **Frosted Glass** Compact Mode sidebar (`backdrop-filter: blur`) and Wayland transparency (`zen.widget.linux.transparency`).
  - Set Zen Browser as the system-wide default browser (`mimeapps.list`, `uwsm/env`, `modules/env.lua`).
