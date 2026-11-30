# Decisions

Why things are the way they are. One entry per decision: **what**, **where**, **when**, **why**. Newest last.
Add an entry whenever a choice would surprise the next person (or agent) reading the code. Supersede old entries
by adding a new one that names the old number; do not rewrite history.

### D1 – One repository per component, aco-dev as umbrella
- **Where:** `repos/` (git submodules on `develop`), `aco-arch-dotfiles/repositories.json`.
- **Why:** each tool is installable, testable and documented on its own; the umbrella only holds vision, VM and glue.

### D2 – aco-theme is the single source of colours, fonts and geometry
- **Where:** `<component>/aco-theme/*.tpl` (also in subfolders) → `~/.config/aco/theme/<component>/`.
- **How:** tokens `{{token}}`, filters `:hex :rgb :rgba :aNN :xNN` (NN = percent). An unknown token aborts the render.
  Hooks: `aco-theme/reload.sh` after every apply, `aco-theme/session.sh` at login (`aco-theme session`, since 0.2.0).
- **Why:** one change of profile, mode or accent restyles everything; no one-off colours.

### D3 – Native apps in Rust with GTK 4 and libadwaita (2026-11-26)
- **Where:** aco-settings, aco-music, aco-video, aco-images, aco-pdf, aco-edit (and aco-files).
- **Why:** the user wanted real native programs, no Python; Rust gives memory safety and small fast binaries;
  GTK 4 follows the ACO look through aco-gtk4 without extra theming code. Release profile: `lto`, `codegen-units=1`,
  `panic=abort`, `strip`. External commands run without a shell; secrets only through 0600 files.

### D4 – Own media players instead of Celluloid/Amberol (2026-11-26)
- **Where:** aco-music, aco-video, aco-images; defaults in `aco-hypr/defaults.sh`.
- **How:** GStreamer `playbin` + `gtk4paintablesink`; MPRIS via a GDBus object; covers with lofty.
- **Why:** seamless look and behaviour (mini player, control-centre media card) that third-party apps could not give.
  Celluloid/Amberol remain fallbacks in `defaults.sh` only if installed.

### D5 – Shared code in the aco-common crate as a Git dependency (2026-11-27)
- **Where:** `aco-common` repo; each app's `Cargo.toml` + committed `Cargo.lock`.
- **Why:** separate repos per app without copy-paste; not on crates.io, so the lock file pins the exact commit and
  builds stay reproducible (`cargo fetch --locked`, `cargo build --frozen`). Bump with `cargo update -p aco-common`.

### D6 – Every tool its own repo; aco-media-tools is only a group (2026-11-27)
- **Where:** aco-music/video/images + `aco-media-tools/packaging/arch/PKGBUILD` (meta, `arch=any`).
- **Why:** user request; PDF reader and editor are not media – they are separate and belong to the base desktop.

### D7 – Upstream apps from Arch, ACO only adds the theme (2026-11-26)
- **Where:** aco-obsidian, aco-code; Firefox via the `browser` group.
- **Why:** nothing to maintain when Obsidian, Code - OSS or Firefox update; `pacman -Syu` updates them.

### D8 – Code - OSS theme as a generated local extension (2026-11-27)
- **Where:** `aco-code/aco-theme/*.tpl`, `install.sh` → `~/.vscode-oss/extensions/aco.aco-theme-1.0.0`.
- **How:** first run writes a small `settings.json` (theme, fonts, no AI chat panel, telemetry/update off); an
  existing settings file only gets `workbench.colorTheme` if missing. Needs aco-theme ≥ 0.2.0 (`vscode_base`).
- **Why:** no marketplace, no network, follows every theme change.

### D9 – Add-on package names follow the module name (2026-11-27)
- **What:** `aco-arch-dotfiles-aco-code`, `aco-arch-dotfiles-aco-obsidian` (not `-code`/`-obsidian`).
- **Why:** `check-component.py` derives the package name from the module name, and the module name is the
  `~/.config/<module>` directory; `~/.config/obsidian` already belongs to Obsidian itself.

### D10 – Install groups and the standard installation (2026-11-27)
- **Where:** `aco-arch-dotfiles/install.sh`, `packages/aco-arch-dotfiles-core/aco`, `packaging/arch/packages.json`.
- **What:** groups `base media browser obsidian code full`; standard installs base and Firefox. Base includes
  all native ACO desktop apps. The media metapackage can also be installed independently. Full adds Firefox,
  Obsidian and Code - OSS.
- **Why:** a usable desktop by default, optional extras with one command or one installer flag, all as pacman packages.

### D11 – Native packages in the registry build the staged commit (2026-11-27)
- **Where:** `prepare-source.py` (`"native"` entries, `stage_native`, `--build-deps`), `.github/workflows/packages.yml`.
- **How:** the registry tars the checked-out tracked files to `payload.tar.gz` and rewrites `source=`/`sha256sums=`
  of the app's PKGBUILD; CI installs depends + makedepends first because makepkg runs with `--nodeps`;
  `options=('!debug')` keeps one artefact per package. The Git URL in each PKGBUILD (`#branch=main`) is only for
  standalone `makepkg`.
- **Why:** versions stay `<pkgver>.r<count>.g<commit>` like the config packages, and a package is exactly the commit
  that was checked.

### D12 – Dolphin now, own file manager next (2026-11-26 / 2026-11-27)
- Dolphin was chosen over Nautilus (user) and is themed through aco-qt. On 2026-11-27 the user asked for an own
  file manager in Rust (aco-files) that replaces Dolphin as the default for folders once it is complete.

### D13 – SDDM with an own theme as the login screen (2026-11-26)
- **Where:** aco-sddm (`zz-aco.conf` so it is read after `default.conf`); aco-greetd stays as an alternative.
- **Why:** clock first, round profile picture, last user preselected, only power actions – no bar on the login screen.

### D14 – Electron apps native on Wayland (2026-11-27)
- **Where:** `aco-hypr/hyprland.lua`: `ELECTRON_OZONE_PLATFORM_HINT=auto`. Verified: Code - OSS runs with `xwayland: 0`.

### D15 – Release flow
- Work lands on `develop` (pushed). `main` is changed only by the user at release; the registry builds from `main`
  of every repository. See [ROADMAP.md](ROADMAP.md) for the release checklist.

### D16 – aco-files replaces Dolphin as the default file manager (2026-11-27)
- **Where:** `aco-files` repo; `aco-hypr` (`fileManager`, `defaults.sh`, PKGBUILD); `aco-waybar` (window name).
- **What:** Super+E and `inode/directory` open ACO Dateien; Dolphin, kio-extras, ffmpegthumbs and ark moved from
  hard dependencies of aco-hypr to optdepends (Dolphin stays the fallback in `defaults.sh` if installed).
- **Why:** user request for an own, fast, secure file manager that fits the theme; dropping the KDE stack from the
  base desktop saves disk space and memory. Supersedes the second half of D12.
- **How (security):** all file access through GIO (local, removable and GVfs network locations alike), no shell,
  files are only opened with their registered app (never executed), archives through `bsdtar` (refuses absolute
  paths and `..`), thumbnails private (0600) in the shared freedesktop cache, remote previews off by default.

### D18 – Moves that fall back to copying delete per file (2026-11-27)
- **Where:** `aco-files/src/ops.rs` (`copy_tree` with `moving`).
- **Why:** deleting the whole source after a merge lost files the user chose to skip. A source file is removed only
  after its own copy succeeded; folders only when empty.

### D17 – Undo of "move to trash" reads the trash folders directly (2026-11-27)
- **Where:** `aco-files/src/trash.rs`.
- **Why:** GVfs' `trash:///` listing can lag behind a file that was just trashed (seen in the VM); the `.trashinfo`
  files of the freedesktop trash specification are authoritative. `trash:///` remains the fallback.

### D19 – Readable native application workspaces (2026-11-27)

aco-gtk4 defines opt-in workspace styling for application surfaces, navigation and actions. Following user feedback,
toolbars use compact unframed symbols and native chrome has a restrained 0.94 alpha when transparency is on.
The system transparency switch makes it opaque. Document and editor content keeps a high-contrast palette surface.

### D20 – One command installs a bootable desktop (2026-11-27)
- **Where:** `aco-arch-dotfiles/install.sh` (`enable_desktop_services`), registry `"optional"` flag.
- **What:** a desktop installation (base, standard, full) also enables the ACO login screen (SDDM through
  `aco-login`) with `graphical.target`, Bluetooth, power profiles and NetworkManager, effective at the next boot.
  An already used login screen or network service (systemd-networkd, iwd, connman, dhcpcd, netctl) is never
  replaced; `--no-services` skips the step. The login shell stays untouched (the terminals start zsh themselves).
  greetd became `"optional"`: neither the base nor the full metapackage pulls a second login manager.
- **Why:** the user wants one command that leaves a complete, usable system. This supersedes the earlier rule that
  the installer never touches system services.

### D21 – Mirrors and test repositories stay signature-checked (2026-11-27)
- **Where:** `install.sh --repo-server https://…|file://… --fingerprint <40 hex>`.
- **Why:** installing from a local build (VM test) or a mirror must not weaken verification: the caller names the
  key, the installer still requires signed packages and databases. Plain http:// is refused.

### D22 – English first, translations from PO files (2026-11-28)
- **Where:** `aco-common/src/i18n.rs`, `po/<lang>.po` in every app, `tools/i18n-check.py`.
- **What:** all source text is English; German (and any other language) comes from gettext PO catalogs that are
  embedded at build time and can be overridden or extended in `~/.local/share/aco/locale/<lang>/<app>.po`. The
  language follows `LANGUAGE`/`LC_*`/`LANG`. A small own parser (msgid/msgstr, plurals, escapes, fuzzy skipped)
  instead of the gettext runtime: no `.mo` build step, no C library, translations ship inside the binary.
- **Why:** the user wants the system primarily English with language files. Shell scripts, menus and bar texts
  follow in a separate pass (same PO files, a small `aco-tr` helper); the bar labels are already English.

### D23 – Windows are placed with the keyboard through a window mode (2026-11-28)
- **Where:** `aco-hypr/windows.lua`, `windows.sh`; waybar shows the mode as a pill.
- **What:** Super+M enters "window mode": 1–9 sends the window to monitor n (Shift: and follow), ←/→ to the
  neighbour, G fetches a window from anywhere to the current workspace (picker), S sends it back, B returns,
  Esc leaves. Direct shortcuts exist for the common moves (Super+Shift+G fetch, Super+Ctrl+G send, Super+O next
  monitor). Super+M no longer ends the session (logout: Super+Shift+E or the power menu).
- **Why:** "window X to monitor 4" and "get that window here" without the mouse; a mode keeps the shortcuts short
  and discoverable.

### D24 – No gaps between windows (2026-11-28)
- **Where:** `aco-theme/defaults.conf` (`gaps_in = 0`, `gaps_out = 0`), window rule `square-tiles` in
  `aco-hypr/hyprland.lua`.
- **What:** tiled windows sit edge to edge with square corners, no shadow and the 1 px border as separator;
  floating windows (dialogs, mini player) keep the rounded corners and the soft shadow.
- **Why:** user request: maximum screen space, the gap "should go completely". The gap tokens stay, so a profile
  or the user can bring gaps back with `aco-theme`.

### D25 – The video player behaves like a streaming service (2026-11-28)
- **Where:** `aco-video`, `aco-common/src/player.rs`.
- **What:** a start page with *Continue watching*, resume at the last position (videos over two minutes, the last
  30 s count as watched), the next file of the folder after an *Up next* countdown, speed 0.25–3× with the pitch
  kept (scaletempo) that carries over to the next title with an easy *Back to normal*. DVDs through GStreamer's
  resindvd (`dvd://` for a drive, an ISO or a VIDEO_TS folder); `libdvdcss` stays an optional dependency the user
  installs for encrypted discs.
- **Why:** "watch films like on streaming services", all formats, DVD images, speed with reset.

### D26 – Untrusted picture metadata is parsed in a helper process (2026-11-28)
- **Where:** `aco-images/src/exif.rs` (`aco-images --exif read|write|strip-location|strip-all|copy`).
- **What:** EXIF is read and written with little_exif (pure Rust) only inside a short-lived child process of the
  same binary; the viewer talks to it over stdin/stdout. Files change through a `.part` copy that keeps the
  permissions and is renamed over the original (symlinks are followed). Saving a rotated or cropped picture
  carries the metadata over with orientation 1 and without the stale thumbnail.
- **Why:** pictures come from anywhere; little_exif has reachable `panic!`s on malformed data and the release
  profile aborts on panic. In the helper, a bad file ends the helper, not the viewer. No C++ exiv2 in the process.

### D27 – The player keeps its outputs open between titles and defers jumps (2026-11-28)
- **Where:** `aco-common/src/player.rs` (`open_uri` goes to READY, `seek`/`set_rate` before preroll are pending).
- **Why:** NULL tears down gtk4paintablesink's GL context, which is rebuilt on the main thread (about 0.6 s with
  the VM's software GL); a seek before the pipeline is prerolled is silently dropped, which broke *Continue
  watching*. Going home still stops the player completely (NULL), so nothing stays allocated in the background.

### D28 – Alarms and timers ring through systemd user timers (2026-11-29)
- **Where:** `aco-clock/src/schedule.rs`, `ring.rs`; Hyprland rule `clock-alarm`.
- **What:** each enabled alarm is a unit pair in `~/.config/systemd/user/` (`OnCalendar=`, `AccuracySec=1s`)
  that starts `aco-clock --ring ID`; timers and snoozes are transient `systemd-run --user --collect` units with a
  unique name per start. `alarms.ini` is the source of truth; the app and `aco-clock --sync` rewrite the units.
  The ring process is its own non-unique application (`org.aco.Clock.Alarm`): a floating window on every
  workspace, the sound in a loop that gets louder, a critical notification (passes Do Not Disturb and focus
  modes); it gives up after ten minutes with a "Missed" notification. One-time alarms switch themselves off.
- **Why:** alarms must ring when the app is closed, and nothing may run in the background: systemd already runs
  and costs nothing extra. Limit, stated in the app: user timers cannot wake the computer from suspend.

### D29 – Archives from anywhere are unpacked defensively (2026-11-29)
- **Where:** `aco-files/src/archive.rs`.
- **What:** bsdtar without `-P` (no absolute paths, no `..`, no writing through links) and with
  `--no-same-owner --no-same-permissions --no-acls --no-xattrs --no-fflags`; the listing is read first and an
  archive whose unpacked size does not fit on the disk is refused; unpacking goes into a hidden folder that is
  moved into place when complete (one top-level item comes out directly, several into a folder named after the
  archive) and removed on failure or cancel. Packing writes a hidden `.part` file with explicit format options and
  never replaces an existing archive.
- **Why:** the user wants a file manager that is "maximally secure"; archives are a classic attack path (path
  traversal, archive bombs, setuid files) and half-written results confuse.

### D30 – A polkit agent runs in the session: polkit-gnome (2026-11-29)
- **Where:** `aco-hypr/hyprland.lua` (autostart), dependency of `aco-arch-dotfiles-hypr`.
- **What:** `/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1` starts with Hyprland and asks for the
  administrator password when an app requests a system change (time zone, automatic time, disks, …). Apps call the
  system services over D-Bus with interactive authorisation; no `pkexec`, no `sudo` from apps.
- **Why:** without an agent every such request fails silently. polkit-gnome only needs GTK 3, which the desktop has
  anyway, takes about 28 MB and follows the ACO look through aco-gtk3; hyprpolkitagent would pull in Qt 6 Quick.
  polkit asks for the password of a `wheel` member, or root's when the user is not in `wheel`.

### D31 – Bar menus are one warm layer-shell app (2026-11-30)
- **Where:** `aco-panel` (new repository), `aco-waybar/config.jsonc`, `aco-swaync/panel.sh`.
- **What:** a click on a bar symbol runs `aco-panel-open NAME`, which hands the request over D-Bus
  (`org.freedesktop.Application.ActivateAction "toggle"`, busctl, no GTK start) to a running `aco-panel` or starts
  it. One gtk4-layer-shell surface per process, kept and only hidden between panels, anchored to all edges with
  exclusive zone 0 (the bar stays clickable): the card sits under the cursor (Hyprland IPC `cursorpos`) on that
  monitor, Escape, an outside click or a second click closes it, the keyboard is held only while it is visible.
  The process ends 150 s after the last panel closed. Left click opens the menu, right click the settings page,
  middle click mutes. swaync and aco-panel close each other, so only one menu is open.
- **Why:** macOS-like menus under the symbols without a resident process; the D-Bus hand-over removes the
  150–300 ms of starting a GTK client per click, the kept surface the cost of a new layer surface.

