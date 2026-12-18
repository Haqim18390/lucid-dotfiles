#!/usr/bin/env python3
"""
Aesthetic GTK4 + Libadwaita GUI Installer for Lucid Dotfiles (CachyOS + Hyprland).
Launched automatically by ./install.sh when GTK4 + Adw are available.
"""

import datetime
import glob
import os
import shutil
import subprocess
import sys
import threading

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw, Gdk, GLib, Gtk, Pango

REPO_DIR = os.path.dirname(os.path.abspath(__file__))
TIMESTAMP = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
BACKUP_DIR = os.path.expanduser(f"~/.config-backup-{TIMESTAMP}")
LOG_FILE = f"/tmp/lucid-dotfiles-install-{TIMESTAMP}.log"

CSS = b"""
window.lucid-window {
    background-color: #111318;
    color: #e4e7f0;
}

.hero-card {
    background: linear-gradient(135deg, rgba(137, 180, 250, 0.22), rgba(203, 166, 247, 0.14), rgba(17, 19, 24, 0.92));
    border: 1px solid rgba(171, 199, 255, 0.22);
    border-radius: 18px;
    padding: 20px 22px;
}

.hero-title {
    font-size: 22px;
    font-weight: 800;
    color: #f4f6fc;
}

.hero-subtitle {
    font-size: 13px;
    color: rgba(226, 232, 245, 0.78);
}

.badge-pill {
    background-color: rgba(171, 199, 255, 0.14);
    border: 1px solid rgba(171, 199, 255, 0.28);
    border-radius: 999px;
    padding: 3px 10px;
    font-size: 11px;
    font-weight: 600;
    color: #c6dcff;
}

.notice-banner {
    background-color: rgba(137, 220, 235, 0.10);
    border: 1px solid rgba(137, 220, 235, 0.28);
    border-radius: 14px;
    padding: 12px 14px;
    color: #c7f0f7;
    font-size: 12.5px;
}

.notice-noctalia {
    background-color: rgba(249, 226, 175, 0.10);
    border: 1px solid rgba(249, 226, 175, 0.30);
    color: #fce9be;
}

.log-view {
    background-color: #0b0d12;
    color: #cbd5e1;
    font-family: monospace;
    font-size: 11.5px;
    border-radius: 10px;
    padding: 8px;
}

progressbar trough {
    min-height: 8px;
    border-radius: 999px;
    background-color: rgba(255, 255, 255, 0.08);
}

progressbar progress {
    min-height: 8px;
    border-radius: 999px;
    background: linear-gradient(90deg, #89b4fa, #cba6f7);
}

button.install-btn {
    background: linear-gradient(135deg, #89b4fa, #b4befe);
    color: #0e1118;
    font-weight: 700;
    border-radius: 12px;
    padding: 10px 22px;
}

button.install-btn:hover {
    background: linear-gradient(135deg, #9ec3ff, #c6ceff);
}

button.install-btn:disabled {
    opacity: 0.45;
}

button.cancel-btn {
    border-radius: 12px;
    padding: 10px 18px;
}
"""


def detect_noctalia() -> bool:
    if os.path.isdir(os.path.expanduser("~/.config/noctalia")):
        return True
    hypr_dir = os.path.expanduser("~/.config/hypr")
    if os.path.isdir(hypr_dir):
        for root, _, files in os.walk(hypr_dir):
            for fname in files:
                if fname.endswith((".lua", ".conf")):
                    try:
                        with open(os.path.join(root, fname), "r", errors="ignore") as f:
                            if "noctalia" in f.read().lower():
                                return True
                    except OSError:
                        pass
    res = subprocess.run(["pgrep", "-f", "noctalia"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return res.returncode == 0


def count_lines(path: str) -> int:
    try:
        with open(path, "r", encoding="utf-8") as f:
            return sum(1 for line in f if line.strip())
    except OSError:
        return 0


class LucidInstallerWindow(Adw.ApplicationWindow):
    def __init__(self, app: Adw.Application):
        super().__init__(application=app)
        self.set_title("Lucid Dotfiles Installer")
        self.set_default_size(700, 680)
        self.add_css_class("lucid-window")

        self.installing = False
        self.has_noctalia = detect_noctalia()
        self.sudo_password = None

        # Main vertical container with Adw.ToolbarView
        toolbar_view = Adw.ToolbarView()
        header = Adw.HeaderBar()
        header.set_show_title(False)
        toolbar_view.add_top_bar(header)

        scroll = Gtk.ScrolledWindow()
        scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        scroll.set_vexpand(True)

        clamp = Adw.Clamp()
        clamp.set_maximum_size(640)
        clamp.set_margin_top(10)
        clamp.set_margin_bottom(20)
        clamp.set_margin_start(20)
        clamp.set_margin_end(20)

        content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=16)

        # ---- Hero Card ----
        hero = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=16)
        hero.add_css_class("hero-card")

        thumb_path = os.path.join(REPO_DIR, "assets", "desktop.png")
        if os.path.isfile(thumb_path):
            pic = Gtk.Picture.new_for_filename(thumb_path)
            pic.set_size_request(156, 94)
            pic.set_content_fit(Gtk.ContentFit.COVER)
            frame = Gtk.Frame()
            frame.set_child(pic)
            frame.set_overflow(Gtk.Overflow.HIDDEN)
            frame.set_valign(Gtk.Align.CENTER)
            hero.append(frame)

        hero_text = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
        hero_text.set_hexpand(True)
        hero_text.set_valign(Gtk.Align.CENTER)

        title = Gtk.Label(label="Lucid Dotfiles", xalign=0)
        title.add_css_class("hero-title")
        subtitle = Gtk.Label(
            label="CachyOS + Hyprland • Frosted Glass & Niri-Style Scrolling",
            xalign=0,
        )
        subtitle.set_wrap(True)
        subtitle.add_css_class("hero-subtitle")

        pills = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        pills.set_margin_top(4)
        for text in ("Hyprland", "Quickshell", "Zen Nebula", "Spicetify"):
            lbl = Gtk.Label(label=text)
            lbl.add_css_class("badge-pill")
            pills.append(lbl)

        hero_text.append(title)
        hero_text.append(subtitle)
        hero_text.append(pills)
        hero.append(hero_text)
        content.append(hero)

        # ---- Environment / Noctalia Notice ----
        notice = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        notice.add_css_class("notice-banner")
        if self.has_noctalia:
            notice.add_css_class("notice-noctalia")
            notice_text = (
                f"Noctalia detected — existing Noctalia & Hyprland configs will be safely "
                f"backed up to {BACKUP_DIR} and migrated cleanly to Lucid."
            )
        else:
            notice_text = (
                f"Safe install — existing ~/.config folders will be automatically backed up "
                f"to {BACKUP_DIR} before applying Lucid."
            )
        notice_lbl = Gtk.Label(label=notice_text, xalign=0)
        notice_lbl.set_wrap(True)
        notice.append(notice_lbl)
        content.append(notice)

        # ---- Components Group ----
        group = Adw.PreferencesGroup()
        group.set_title("Components")
        group.set_description("Choose what to install or configure")

        core_count = count_lines(os.path.join(REPO_DIR, "packages-core.txt"))
        apps_count = count_lines(os.path.join(REPO_DIR, "packages-apps.txt"))
        aur_count = count_lines(os.path.join(REPO_DIR, "packages-aur.txt"))

        self.sw_core = self._make_switch_row(
            "Core Desktop Packages",
            f"Install {core_count} hardware-agnostic Hyprland + Lucid packages (packages-core.txt)",
            True,
        )
        self.sw_apps = self._make_switch_row(
            "Optional Daily Apps",
            f"Install {apps_count} optional apps (Zen, Discord, OBS, Steam, etc.)",
            False,
        )
        self.sw_aur = self._make_switch_row(
            "Optional AUR Apps (paru / yay)",
            f"Install {aur_count} AUR apps (Spotify, VS Code, Spicetify, Antigravity)",
            False,
        )
        self.sw_dotfiles = self._make_switch_row(
            "Lucid + Hyprland Dotfiles",
            "Migrate Noctalia/Hyprland configs & apply custom shortcuts + gestures",
            True,
        )
        self.sw_zen = self._make_switch_row(
            "Zen Browser + Nebula Frosted Glass",
            "Set Zen as default browser and apply Nebula frosted glass theme",
            True,
        )
        self.sw_spicetify = self._make_switch_row(
            "Spicetify Permissions & Apply",
            "Grant write access to /opt/spotify and apply Spicetify theme",
            True,
        )

        for row in (self.sw_core, self.sw_apps, self.sw_aur, self.sw_dotfiles, self.sw_zen, self.sw_spicetify):
            group.add(row)
        content.append(group)

        # ---- Progress & Live Log ----
        prog_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        self.status_label = Gtk.Label(label="Ready to install", xalign=0)
        self.status_label.add_css_class("hero-subtitle")

        self.progress = Gtk.ProgressBar()
        self.progress.set_fraction(0.0)

        log_group = Adw.PreferencesGroup()
        self.log_expander = Adw.ExpanderRow()
        self.log_expander.set_title("Installation Log")
        self.log_expander.set_subtitle(LOG_FILE)

        log_scroll = Gtk.ScrolledWindow()
        log_scroll.set_min_content_height(140)
        log_scroll.set_max_content_height(200)
        self.log_view = Gtk.TextView()
        self.log_view.set_editable(False)
        self.log_view.set_cursor_visible(False)
        self.log_view.set_wrap_mode(Gtk.WrapMode.WORD_CHAR)
        self.log_view.add_css_class("log-view")
        self.log_buffer = self.log_view.get_buffer()
        log_scroll.set_child(self.log_view)
        self.log_expander.add_row(log_scroll)
        log_group.add(self.log_expander)

        prog_box.append(self.status_label)
        prog_box.append(self.progress)
        prog_box.append(log_group)
        content.append(prog_box)

        clamp.set_child(content)
        scroll.set_child(clamp)
        toolbar_view.set_content(scroll)

        # ---- Footer Action Bar ----
        footer = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        footer.set_margin_top(10)
        footer.set_margin_bottom(14)
        footer.set_margin_start(20)
        footer.set_margin_end(20)

        self.cancel_btn = Gtk.Button(label="Cancel")
        self.cancel_btn.add_css_class("cancel-btn")
        self.cancel_btn.connect("clicked", self._on_cancel)

        spacer = Gtk.Box()
        spacer.set_hexpand(True)

        self.install_btn = Gtk.Button(label="Install Lucid Dotfiles")
        self.install_btn.add_css_class("install-btn")
        self.install_btn.connect("clicked", self._on_install_clicked)

        footer.append(self.cancel_btn)
        footer.append(spacer)
        footer.append(self.install_btn)
        toolbar_view.add_bottom_bar(footer)

        self.set_content(toolbar_view)

    def _make_switch_row(self, title: str, subtitle: str, active: bool) -> Adw.SwitchRow:
        row = Adw.SwitchRow()
        row.set_title(title)
        row.set_subtitle(subtitle)
        row.set_active(active)
        return row

    def _append_log(self, text: str):
        def _do():
            end = self.log_buffer.get_end_iter()
            self.log_buffer.insert(end, text + "\n")
            mark = self.log_buffer.create_mark(None, self.log_buffer.get_end_iter(), False)
            self.log_view.scroll_to_mark(mark, 0.0, False, 0.0, 0.0)
            return False

        with open(LOG_FILE, "a", encoding="utf-8") as f:
            f.write(text + "\n")
        GLib.idle_add(_do)

    def _set_status(self, text: str, fraction: float):
        def _do():
            self.status_label.set_label(text)
            self.progress.set_fraction(fraction)
            return False

        GLib.idle_add(_do)

    def _on_cancel(self, _btn):
        if not self.installing:
            self.close()

    def _on_install_clicked(self, _btn):
        if self.installing:
            return
        need_sudo = (
            self.sw_core.get_active()
            or self.sw_apps.get_active()
            or self.sw_aur.get_active()
            or self.sw_spicetify.get_active()
        )
        if need_sudo and subprocess.run(["sudo", "-n", "true"], stderr=subprocess.DEVNULL).returncode != 0:
            self._ask_sudo_password()
        else:
            self._start_install()

    def _ask_sudo_password(self):
        dialog = Adw.AlertDialog()
        dialog.set_heading("Administrator Password")
        dialog.set_body("Enter your sudo password to install packages or configure Spicetify:")
        entry = Gtk.PasswordEntry()
        entry.set_show_peek_icon(True)
        entry.set_margin_top(6)
        dialog.set_extra_child(entry)
        dialog.add_response("cancel", "Cancel")
        dialog.add_response("ok", "Authenticate")
        dialog.set_response_appearance("ok", Adw.ResponseAppearance.SUGGESTED)
        dialog.set_default_response("ok")
        entry.connect("activate", lambda _e: dialog.response("ok"))

        def on_response(_dlg, response):
            if response != "ok":
                return
            pw = entry.get_text()
            proc = subprocess.run(
                ["sudo", "-S", "-v"],
                input=pw + "\n",
                text=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            if proc.returncode == 0:
                self.sudo_password = pw
                self._start_install()
            else:
                err = Adw.AlertDialog(
                    heading="Authentication Failed",
                    body="Incorrect sudo password. Please try again.",
                )
                err.add_response("ok", "OK")
                err.present(self)

        dialog.connect("response", on_response)
        dialog.present(self)

    def _start_install(self):
        self.installing = True
        self.install_btn.set_sensitive(False)
        self.cancel_btn.set_sensitive(False)
        self.log_expander.set_expanded(True)

        opts = {
            "core": self.sw_core.get_active(),
            "apps": self.sw_apps.get_active(),
            "aur": self.sw_aur.get_active(),
            "dotfiles": self.sw_dotfiles.get_active(),
            "zen": self.sw_zen.get_active(),
            "spicetify": self.sw_spicetify.get_active(),
        }
        for sw in (self.sw_core, self.sw_apps, self.sw_aur, self.sw_dotfiles, self.sw_zen, self.sw_spicetify):
            sw.set_sensitive(False)

        threading.Thread(target=self._run_worker, args=(opts,), daemon=True).start()

    def _run_cmd(self, cmd, shell=False):
        proc = subprocess.Popen(
            cmd,
            shell=shell,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        assert proc.stdout is not None
        for line in proc.stdout:
            self._append_log(line.rstrip())
        proc.wait()
        return proc.returncode

    def _run_worker(self, opts: dict):
        try:
            self._set_status("Starting installation...", 0.05)

            if opts["core"] and os.path.isfile(os.path.join(REPO_DIR, "packages-core.txt")):
                self._set_status("Installing core desktop packages...", 0.16)
                self._append_log("==> Installing core desktop packages (packages-core.txt)...")
                self._run_cmd(
                    f'sudo pacman -S --needed --noconfirm - < "{REPO_DIR}/packages-core.txt"',
                    shell=True,
                )

            if opts["apps"] and os.path.isfile(os.path.join(REPO_DIR, "packages-apps.txt")):
                self._set_status("Installing optional daily apps...", 0.30)
                self._append_log("==> Installing optional daily apps (packages-apps.txt)...")
                self._run_cmd(
                    f'sudo pacman -S --needed --noconfirm - < "{REPO_DIR}/packages-apps.txt"',
                    shell=True,
                )

            if opts["aur"] and os.path.isfile(os.path.join(REPO_DIR, "packages-aur.txt")):
                self._set_status("Installing AUR packages...", 0.42)
                self._append_log("==> Installing AUR packages...")
                helper = shutil.which("paru") or shutil.which("yay")
                if helper:
                    self._run_cmd(
                        f'"{helper}" -S --needed --noconfirm - < "{REPO_DIR}/packages-aur.txt"',
                        shell=True,
                    )
                else:
                    self._append_log("[warn] paru/yay not found, skipping AUR packages.")

            if opts["dotfiles"]:
                self._set_status("Backing up old configs & migrating to Lucid...", 0.65)
                self._append_log(f"==> Backing up existing configs to {BACKUP_DIR}...")
                cfg_root = os.path.expanduser("~/.config")
                os.makedirs(cfg_root, exist_ok=True)

                noct = os.path.join(cfg_root, "noctalia")
                if os.path.isdir(noct):
                    os.makedirs(BACKUP_DIR, exist_ok=True)
                    shutil.copytree(noct, os.path.join(BACKUP_DIR, "noctalia"), dirs_exist_ok=True)
                    self._append_log(f"    Backed up ~/.config/noctalia")

                os.makedirs(BACKUP_DIR, exist_ok=True)
                created_items = []
                for item in glob.glob(os.path.join(REPO_DIR, "config", "*")):
                    name = os.path.basename(item)
                    dst = os.path.join(cfg_root, name)
                    if os.path.exists(dst):
                        if os.path.isdir(dst):
                            shutil.copytree(dst, os.path.join(BACKUP_DIR, name), dirs_exist_ok=True)
                        else:
                            shutil.copy2(dst, os.path.join(BACKUP_DIR, name))
                    else:
                        created_items.append(name)

                with open(os.path.join(BACKUP_DIR, ".lucid-created-items"), "w", encoding="utf-8") as mf:
                    for name in created_items:
                        mf.write(name + "\n")

                if self.has_noctalia:
                    self._append_log("==> Stopping Noctalia / old Quickshell...")
                    subprocess.run(["pkill", "-f", "noctalia"], stderr=subprocess.DEVNULL)
                    subprocess.run(["pkill", "-x", "qs"], stderr=subprocess.DEVNULL)
                    subprocess.run(["pkill", "-x", "quickshell"], stderr=subprocess.DEVNULL)

                self._append_log("==> Copying Lucid + Hyprland configs...")
                self._run_cmd(f'cp -a "{REPO_DIR}"/config/* "{cfg_root}/"', shell=True)

            if opts["zen"]:
                self._set_status("Configuring Zen Browser & Nebula Frosted Glass...", 0.80)
                self._append_log("==> Configuring Zen Browser...")
                if shutil.which("xdg-mime") and os.path.isfile("/usr/share/applications/zen.desktop"):
                    self._run_cmd(
                        [
                            "xdg-mime", "default", "zen.desktop",
                            "x-scheme-handler/http", "x-scheme-handler/https",
                            "text/html", "x-scheme-handler/about", "x-scheme-handler/unknown",
                        ]
                    )
                setup_zen = os.path.expanduser("~/.config/lucid/setup-zen.sh")
                zen_profile = ""
                if os.path.isfile(setup_zen) and os.access(setup_zen, os.X_OK):
                    self._run_cmd([setup_zen, "first-run"])
                    self._run_cmd([setup_zen, "install"])
                    out = subprocess.run([setup_zen, "profile"], capture_output=True, text=True)
                    zen_profile = out.stdout.strip()
                if zen_profile and os.path.isdir(zen_profile):
                    os.makedirs(os.path.join(zen_profile, "chrome", "JS"), exist_ok=True)
                    src = os.path.join(REPO_DIR, "zen-chrome")
                    self._run_cmd(f'cp -a "{src}/userChrome.css" "{src}/userContent.css" "{src}/nebula" "{zen_profile}/chrome/"', shell=True)
                    self._run_cmd(f'cp -a "{src}/JS/nebula.uc.js" "{zen_profile}/chrome/JS/"', shell=True)
                    self._run_cmd(f'cp -a "{src}/user.js" "{zen_profile}/"', shell=True)
                    self._append_log(f"    Zen Nebula theme installed to: {zen_profile}")

            if opts["spicetify"] and shutil.which("spicetify") and os.path.isdir("/opt/spotify"):
                self._set_status("Configuring Spicetify...", 0.90)
                self._append_log("==> Configuring Spicetify permissions...")
                self._run_cmd(["sudo", "chmod", "a+wr", "/opt/spotify"])
                self._run_cmd(["sudo", "chmod", "a+wr", "/opt/spotify/Apps", "-R"])
                if os.path.isfile(os.path.expanduser("~/.config/spotify/prefs")):
                    self._run_cmd(["spicetify", "backup", "apply"])

            if shutil.which("hyprctl") and os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
                self._set_status("Reloading Hyprland...", 0.96)
                self._run_cmd(["hyprctl", "reload"])

            self._set_status("Installation complete! Log out and log back in for full effect.", 1.0)
            self._append_log("✓ Done!")
            GLib.idle_add(self._on_finished)
        except Exception as exc:
            self._append_log(f"[error] {exc}")
            self._set_status(f"Error: {exc}", 1.0)
            GLib.idle_add(self._on_finished)

    def _on_finished(self):
        self.installing = False
        self.cancel_btn.set_label("Close")
        self.cancel_btn.set_sensitive(True)
        done = Adw.AlertDialog(
            heading="Lucid Dotfiles Installed!",
            body=(
                f"Backup saved to:\n{BACKUP_DIR}\n\n"
                f"Rollback anytime:\n./install.sh --restore \"{BACKUP_DIR}\"\n\n"
                "Log out and log back in (or reboot) for all settings to take full effect."
            ),
        )
        done.add_response("ok", "Awesome!")
        done.set_response_appearance("ok", Adw.ResponseAppearance.SUGGESTED)
        done.present(self)
        return False


class LucidInstallerApp(Adw.Application):
    def __init__(self):
        super().__init__(application_id="dev.lucid.dotfiles.installer")

    def do_activate(self):
        Adw.StyleManager.get_default().set_color_scheme(Adw.ColorScheme.FORCE_DARK)
        provider = Gtk.CssProvider()
        provider.load_from_data(CSS)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )
        win = LucidInstallerWindow(self)
        win.present()


if __name__ == "__main__":
    app = LucidInstallerApp()
    sys.exit(app.run(None))
