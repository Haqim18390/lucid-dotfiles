<div align="center">

# ✨ Lucid Dotfiles

**A personal customization built on top of [Lucid](https://github.com/Sn3akyy1/lucid) (by `@Sn3akyy1`) on CachyOS + Hyprland — tailored with Niri-style scrolling window management, custom keybindings & trackpad gestures, Nebula Frosted Glass Zen Browser, and a GTK4 GUI installer.**

<p>
  <img src="https://img.shields.io/badge/OS-CachyOS-00AA88?style=for-the-badge&logo=archlinux&logoColor=white" alt="CachyOS" />
  <img src="https://img.shields.io/badge/WM-Hyprland-58E1FF?style=for-the-badge&logo=hyprland&logoColor=0b0f19" alt="Hyprland" />
  <img src="https://img.shields.io/badge/Shell-Lucid%20(Quickshell)-89B4FA?style=for-the-badge&logo=qt&logoColor=0b0f19" alt="Quickshell" />
  <img src="https://img.shields.io/badge/Browser-Zen%20%2B%20Nebula-F38BA8?style=for-the-badge&logo=firefox&logoColor=0b0f19" alt="Zen Browser" />
  <img src="https://img.shields.io/badge/Terminal-Kitty%20%2B%20Fish-CBA6F7?style=for-the-badge&logo=gnubash&logoColor=0b0f19" alt="Kitty + Fish" />
  <a href="https://drive.google.com/drive/folders/1Wj8JvMQLzxFJTC6Pfr5jAnvFGG18rgNx"><img src="https://img.shields.io/badge/Wallpapers-Google%20Drive-4285F4?style=for-the-badge&logo=googledrive&logoColor=white" alt="Download Wallpapers" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-A6E3A1?style=for-the-badge" alt="MIT License" /></a>
  <a href="https://trakteer.id/Qimjongunch/gift"><img src="https://img.shields.io/badge/Support-Trakteer-BE1E2D?style=for-the-badge&logo=buymeacoffee&logoColor=white" alt="Support on Trakteer" /></a>
</p>

[Showcase](#-showcase) • [Features](#-features) • [Stack](#-setup-overview) • [Keybindings](#-keybindings--gestures) • [Installation](#-installation) • [Changelog](CHANGELOG.md) • [Credits](#-credits)

</div>

> [!NOTE]
> **Migrating from Hyprland + Noctalia?**
> This setup was originally built on top of **CachyOS + Hyprland + Noctalia** and seamlessly transitions your desktop to **Lucid (Quickshell)**. Running `./install.sh` automatically detects Noctalia, backs up all your old configs to `~/.config-backup-<timestamp>`, switches cleanly to Lucid, and supports 1-command rollback if you ever want to go back!

<div align="center">

<img src="assets/desktop.png" alt="Lucid Hyprland Desktop" width="100%" />

</div>

---

## 🖼️ Showcase

| Kitty Terminal & Fastfetch | Frosted App Launcher |
| :---: | :---: |
| ![Terminal](assets/terminal.png) | ![Launcher](assets/launcher.png) |

| Live Wallpaper Picker | Clock & Weather Panel |
| :---: | :---: |
| ![Wallpapers](assets/wallpapers.png) | ![Weather Panel](assets/weather-panel.png) |

| Control Center & Quick Settings | Spotify Party Visualizer & Live Lyrics |
| :---: | :---: |
| ![Control Center](assets/control-center.png) | ![Spotify Party Visualizer](assets/spotify-visualizer.png) |

<div align="center">

**Live Demo Preview** *(click to watch full video with audio)*

<a href="assets/demo.mp4">
  <img src="assets/preview.webp" alt="Lucid Hyprland Live Demo Preview" width="100%" />
</a>

</div>

---

## 🌟 Features

- **Niri-Style Scrolling Workflow** — Smooth horizontal column scrolling (`scrolling` layout) with 3-finger trackpad swipes (`scroll_move`) and layout-aware column swapping.
- **Dynamic Glassmorphism** — Lucid's live wallpaper-driven color palette synced across Hyprland, Quickshell widgets, Kitty, GTK/Qt, Spicetify, and Zen Browser.
- **Nebula + Frosted Glass Zen Browser** — Custom translucent frosted sidebar (`backdrop-filter: blur`) and clean compact mode powered by Nebula + `fx-autoconfig`.
- **Intuitive Special Workspaces** — Dedicated slide-over workspaces for Music (Spotify), System Monitor (`btop`), Comms, To-do, Scratchpad, and Minimized windows — all reachable via keyboard or 3-finger vertical swipes.
- **One-Command Installer** — Automated `install.sh` that safely backs up existing configs, installs packages, applies dotfiles, configures Zen Browser theming, and reloads Hyprland.

---

## 🧩 Setup Overview

| Component | Choice |
| :--- | :--- |
| **Distro** | [CachyOS](https://cachyos.org/) (Arch-based) |
| **Window Manager** | [Hyprland](https://hypr.land/) (Lua config, `scrolling` layout) |
| **Desktop Shell** | Lucid ([Quickshell](https://quickshell.outfoxxed.me/)) |
| **Terminal** | [Kitty](https://sw.kovidgoyal.net/kitty/) + [Fish](https://fishshell.com/) + [Starship](https://starship.rs/) |
| **Browser** | [Zen Browser](https://zen-browser.app/) with [Nebula](https://github.com/JustAdumbPrsn/Zen-Nebula) + Frosted Glass CSS |
| **Music** | Spotify + [Spicetify](https://spicetify.app/) & Marketplace |
| **Session** | UWSM + `xdg-desktop-portal-hyprland` |

---

## ⌨️ Keybindings & Gestures

<details open>
<summary><b>Window & App Shortcuts</b></summary>

| Shortcut | Action |
| :--- | :--- |
| `Super` (tap) | App Launcher |
| `Super + Return` / `F9` | Kitty Terminal |
| `Super + Q` | Close active window |
| `Super + F` | Toggle Maximize |
| `Super + Shift + F` | Toggle Fullscreen |
| `Super + V` | Toggle Floating (auto-resize & center) |
| `Super + N` | Minimize / restore active window |
| `Super + Shift + N` | Show / hide minimized windows |
| `Super + Arrow` | Move focus (works even while maximized) |
| `Super + Shift + Arrow` | Swap column / window position |
| `Super + C` | VS Code |
| `Super + D` | Discord |
| `Super + M` | Spotify (`special:music`) |
| `Super + E` | File Manager (`lumen`) |
| `Super + Shift + S` | Region Screenshot |
| `Super + /` | Interactive Keybinds Cheat Sheet |

</details>

<details open>
<summary><b>Trackpad Gestures</b></summary>

| Gesture | Action |
| :--- | :--- |
| **3-finger Left / Right** | Scroll windows horizontally (`scroll_move`, Niri-style) |
| **3-finger Up / Down** | Cycle special workspaces (`special`, `music`, `comms`, `todo`, `sysmon`) |
| **4-finger Left / Right** | Switch workspaces |
| **4-finger Up / Down** | Open / close workspace overview |

</details>

<details>
<summary><b>Repository Structure</b></summary>

```text
lucid-dotfiles/
├── config/
│   ├── hypr/            # Hyprland Lua config, gestures, window rules, env
│   ├── lucid/           # Keybinds, dynamic theme templates & scripts
│   ├── quickshell/      # Lucid shell bar, dock, widgets, lockscreen
│   ├── kitty/           # Kitty terminal config & colors
│   ├── fish/            # Fish shell configuration
│   ├── spicetify/       # Spicetify + Marketplace setup
│   ├── uwsm/            # Wayland session environment
│   ├── gtk-3.0/         # GTK3 theme config
│   ├── gtk-4.0/         # GTK4 theme config
│   ├── qt6ct/           # Qt6 theme config
│   ├── starship.toml    # Starship prompt
│   └── mimeapps.list    # Default apps (Zen Browser, Lumen, Lens)
├── zen-chrome/          # Zen Browser Nebula + Frosted Glass theme & user.js
├── packages-core.txt    # Hardware-agnostic Hyprland + Lucid core packages
├── packages-apps.txt    # Optional daily apps (Zen, Discord, OBS, Steam, etc.)
├── packages-aur.txt     # Optional AUR apps (Spotify, VS Code, Spicetify)
├── installer_gui.py     # Aesthetic GTK4 + Libadwaita GUI installer
├── install.sh           # Entrypoint (GTK4 GUI -> Zenity -> CLI + clean rollback)
├── CHANGELOG.md         # Release & fix history
└── LICENSE              # MIT License
```

</details>

---

## 🚀 Installation

> [!IMPORTANT]
> Designed for **CachyOS / Arch Linux** with **Hyprland** (including existing **Hyprland + Noctalia** setups). Everything in `~/.config/` that will be replaced (including `~/.config/noctalia`) is automatically backed up to `~/.config-backup-<timestamp>` before applying Lucid.

### Step 1 — Prerequisites
Make sure `git` and `zenity` (for the GUI installer) are installed:
```bash
sudo pacman -S --needed git zenity
```

### Step 2 — Clone the Repository
```bash
git clone https://github.com/Haqim18390/lucid-dotfiles.git
cd lucid-dotfiles
```

### Step 3 — Run the Installer (GUI or CLI)
- **GUI Installer (recommended — launches automatically on desktop):**
  ```bash
  ./install.sh
  ```
- **Interactive Terminal (CLI) Installer:**
  ```bash
  ./install.sh --cli
  ```
- **Unattended Install (accept all defaults):**
  ```bash
  ./install.sh --yes
  ```

### Step 4 — Download Wallpapers (Optional)
Download the full static & live wallpaper pack (1.3 GB) from Google Drive and place it in `~/Pictures/wallpapers/`:

<a href="https://drive.google.com/drive/folders/1Wj8JvMQLzxFJTC6Pfr5jAnvFGG18rgNx">
  <img src="https://img.shields.io/badge/Download%20Wallpapers-Google%20Drive-4285F4?style=for-the-badge&logo=googledrive&logoColor=white" alt="Download Wallpapers from Google Drive" />
</a>

### Step 5 — Finish Up
**Log out and log back in** (or reboot) so UWSM environment variables, Zen Browser transparency, and all Hyprland modules load cleanly. Press `Super + /` anytime to open the live keybinds cheat sheet.

### ↩️ Rollback (Restore Previous Config / Noctalia)
Want to revert to your previous setup? Restore your automatic backup in one command:
```bash
./install.sh --restore ~/.config-backup-<timestamp>
```

---

## 🙏 Credits

Huge credit to the upstream projects that make this desktop possible — this repository is a personal customization of **Lucid** focused on window management, keybindings, gestures, browser theming, and installation tooling:

- **[Lucid](https://github.com/Sn3akyy1/lucid)** by [`@Sn3akyy1`](https://github.com/Sn3akyy1) — The original Quickshell desktop shell, widgets, bar, dock, lockscreen, and dynamic theming engine
- **[Hyprland](https://hypr.land/)** — Dynamic tiling & scrolling Wayland compositor
- **[Quickshell](https://quickshell.outfoxxed.me/)** — QtQuick-based Wayland shell framework
- **[Zen-Nebula](https://github.com/JustAdumbPrsn/Zen-Nebula)** by `JustAdumbPrsn` — Base glassmorphism theme for Zen Browser
- **[Spicetify](https://spicetify.app/)** — Spotify theming & Marketplace

---

## 💖 Support

If you enjoy these dotfiles and want to support my work, you can buy me a treat on Trakteer!

<a href="https://trakteer.id/Qimjongunch/gift">
  <img src="https://img.shields.io/badge/Trakteer-Support%20Me-BE1E2D?style=for-the-badge&logo=buymeacoffee&logoColor=white" alt="Support on Trakteer" />
</a>
