# CachyOS Hyprland (Lucid) Dotfiles Backup

Backup konfigurasi ricing **CachyOS + Hyprland (Lucid)** sebelum uninstall Linux.

## Isi Backup

- `config/hypr/` — Konfigurasi Hyprland (termasuk custom trackpad gestures, `movefocus_cycles_fullscreen`, `BROWSER=zen-browser`, dll.)
- `config/lucid/` — Konfigurasi Lucid termasuk custom `keybinds.json` (`Win+F` maximize, `Win+Shift+F` fullscreen, `Win+N`/`Win+Shift+N` minimize, `Win+Shift+Arrow` swap window, `Win+Q` close, `Win+C` VS Code, `Win+M` Spotify, `Win+D` Discord, `Win+Enter` Kitty, `Win+Shift+S` screenshot)
- `config/quickshell/` — Shell Lucid (Quickshell)
- `config/kitty/`, `config/fish/`, `config/starship.toml` — Terminal & shell
- `config/spicetify/` — Konfigurasi Spicetify + Marketplace
- `config/uwsm/`, `config/mimeapps.list`, `config/gtk-3.0/`, `config/gtk-4.0/`, `config/qt6ct/` — Environment & theming
- `zen-chrome/` — Tema **Nebula + Frosted Glass** untuk Zen Browser (`userChrome.css`, `userContent.css`, `nebula/`, `JS/nebula.uc.js`, `user.js`)
- `packages-native.txt` & `packages-aur.txt` — Daftar paket resmi & AUR yang terinstall

*(Catatan: `~/Pictures/wallpapers` ukuran 1.3 GB tidak disertakan karena terlalu besar untuk GitHub.)*

## Cara Restore (jika install CachyOS lagi)

1. Install paket dari daftar:
   ```bash
   sudo pacman -S --needed - < packages-native.txt
   paru -S --needed - < packages-aur.txt
   ```
2. Salin konfigurasi ke `~/.config/`:
   ```bash
   cp -a config/* ~/.config/
   ```
3. Untuk Zen Browser (setelah buka Zen sekali agar profil terbentuk):
   Salin isi `zen-chrome/` ke folder profil Zen (`~/.config/zen/<profile>/chrome/` dan `user.js` ke root profil).
