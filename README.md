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

Jalankan installer otomatis:

```bash
git clone https://github.com/Haqim18390/lucid-dotfiles.git
cd lucid-dotfiles
./install.sh
```

Installer akan otomatis:
1. Menginstall paket dari `packages-native.txt` & `packages-aur.txt` (dengan konfirmasi).
2. Mem-backup `~/.config` lama jika ada, lalu menyalin semua ricing `config/*` ke `~/.config/`.
3. Mengatur **Zen Browser** sebagai default browser dan memasang tema **Nebula + Frosted Glass** ke profil Zen.
4. Menyiapkan izin **Spicetify** untuk `/opt/spotify` (opsional) dan me-reload Hyprland.
