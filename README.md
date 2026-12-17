# Lucid Dotfiles (CachyOS + Hyprland)

Personal **CachyOS + Hyprland (Lucid)** dotfiles featuring a scrolling layout, custom trackpad gestures, keybindings, Spicetify setup, and a **Nebula + Frosted Glass** theme for Zen Browser.

## What's Included

- **`config/hypr/`** — Hyprland configuration (scrolling layout, custom trackpad gestures, `movefocus_cycles_fullscreen`, environment variables)
- **`config/lucid/`** — Lucid shell configuration & custom `keybinds.json`
- **`config/quickshell/`** — Lucid Quickshell desktop environment
- **`config/kitty/`**, **`config/fish/`**, **`config/starship.toml`** — Terminal & shell setup
- **`config/spicetify/`** — Spicetify + Marketplace configuration
- **`config/uwsm/`**, **`config/mimeapps.list`**, **`config/gtk-3.0/`**, **`config/gtk-4.0/`**, **`config/qt6ct/`** — Session environment & GTK/Qt theming
- **`zen-chrome/`** — **Nebula + Frosted Glass** CSS theme & `user.js` for Zen Browser
- **`packages-native.txt`** & **`packages-aur.txt`** — Explicit pacman & AUR package lists

## Key Highlights

### Custom Keybindings
| Shortcut | Action |
| :--- | :--- |
| `Super + Return` | Open Kitty terminal |
| `Super + Q` | Close active window |
| `Super + F` | Toggle maximize |
| `Super + Shift + F` | Toggle fullscreen |
| `Super + N` / `Super + Shift + N` | Minimize / toggle minimized windows |
| `Super + V` | Toggle floating |
| `Super + Arrow` | Move focus (works while maximized) |
| `Super + Shift + Arrow` | Swap column / window |
| `Super + C` | VS Code |
| `Super + D` | Discord |
| `Super + M` | Spotify (`special:music`) |
| `Super + Shift + S` | Region screenshot |

### Trackpad Gestures
| Gesture | Action |
| :--- | :--- |
| 3-finger Left / Right | Scroll windows horizontally (`scroll_move`) |
| 3-finger Up / Down | Cycle special workspaces |
| 4-finger Left / Right | Switch workspaces |
| 4-finger Up / Down | Workspace overview |

## Installation

```bash
git clone https://github.com/Haqim18390/lucid-dotfiles.git
cd lucid-dotfiles
./install.sh
```

The installer will prompt before installing packages, automatically back up any existing `~/.config` files, apply all configs, configure Zen Browser defaults and theming, set up Spicetify permissions, and reload Hyprland.
