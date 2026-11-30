# Plan: desktop controls, focus, clock, media and files (2026-11-27)

What the user asked for and how it is built. Each workstream names the repository, the approach and when it is done.
Shared command contracts are fixed here so the pieces can be built in parallel. Status is tracked in
[ROADMAP.md](ROADMAP.md); decisions go to [DECISIONS.md](DECISIONS.md).

## User wishes (summary)

- **Files:** a complete right-click menu (open, open with, move/copy to, hidden files, new from template, compress
  to zip/tar/…, extract), finer, lighter symbols and one slim header instead of two heavy bars; default apps chosen
  in the system settings.
- **Music:** albums and a growing collection, internet radio, music from remote servers (NAS: SMB/NFS/SFTP/WebDAV)
  as a streaming source; the mini player stays. **Video:** a modern player.
- **Bar menus** under the bar symbols, macOS-like: volume with output/input selection; WLAN list with connect,
  password and enterprise certificates (NetworkManager); Bluetooth devices; screen brightness; quick appearance
  (light/dark, accent, night light).
- **Focus modes** like Apple (Nicht stören, Arbeiten, Schlafen, …) that decide which notifications get through,
  for a duration or on a schedule; notification profiles.
- **Time format** 24 h / 12 h everywhere; a **clock app** (world clock, alarms, timers, stopwatch) with sound or
  visual-only alerts, with or without a system notification.
- **Night light** (warmer colours in the evening) and quick switching of the visual profiles.

## Status (2026-11-28)

| Workstream | Status |
| --- | --- |
| W1 Files | done (D29): menu, slim header, safe archives, English; default apps in the settings follow with W2 |
| W2 Settings pages | default apps and date & time done; enterprise Wi-Fi, focus and night light pages open |
| W3 Bar menus (aco-panel) | done (D31); network, Bluetooth and brightness not yet checked on real hardware |
| W4 Focus modes | done (`aco-focus`, swaync rules, timers) |
| W5 Night light | done (`aco-nightlight`, hyprsunset) |
| W6 Time format | done (bar, lock screen, login, tokens) |
| W7 Clock app | done (aco-clock, D28) |
| W8 Music and video | video done (D25); music: speed done, remote libraries, playlists and radio open |
| W9 Release check | after W1–W8 |
| Keyboard window placement | done (D23) |
| No window gaps | done (D24) |
| Image metadata (EXIF) | done (D26) |
| English first, language files | Music, Video, Images, Clock, Files done; shell scripts, aco-settings, Editor, PDF open (D22) |

## Workstreams

### W1 – Files (aco-files)
- One slim header: back/forward/up, path bar, view switch, search, menu; 16 px symbolic icons at reduced opacity,
  thin separators, quieter list rows and grid labels; status bar stays.
- Item menu: Öffnen, **Öffnen mit ▸** (recommended apps, "Andere Anwendung …", "Immer damit öffnen"),
  Ausschneiden, Kopieren, **Verschieben nach …**, **Kopieren nach …**, Duplizieren, Umbenennen, **Komprimieren ▸**
  (ZIP, TAR.GZ, TAR.XZ, TAR.ZST, 7Z), **Entpacken ▸** (hier, in Ordner, nach …), Papierkorb, Eigenschaften.
- Background menu: **Neu ▸** (Ordner, Textdatei, from the XDG templates folder), Einfügen, **Ansicht ▸**,
  **Sortieren ▸**, Versteckte Dateien (check item), Lesezeichen, Terminal, Eigenschaften.
- Done: every item works in the VM with screenshots; README updated.

### W2 – Default apps and system pages (aco-settings)
- **Standard-Apps:** browser (http/https/text/html), e-mail (mailto), files (inode/directory), music (audio/*),
  video (video/*), pictures (image/*), PDF, text editor (text/plain), archives, terminal. Uses
  `gio::AppInfo::set_as_default_for_type` (writes `~/.config/mimeapps.list`); aco-hypr's `defaults.sh` never
  overrides these.
- **Datum & Uhrzeit:** 24 h / 12 h (`aco-theme clock 24|12`), seconds and date in the bar, time zone and network
  time (`timedatectl`, polkit).
- **WLAN:** hidden networks and **enterprise (802.1X)**: EAP method (PEAP, TTLS, TLS), identity, anonymous identity,
  CA certificate, client certificate and key (file choosers), inner method, domain check — via `nmcli connection
  add` with the `802-1x.*` properties; certificates are referenced, never copied into world-readable places.
- **Fokus:** edit focus modes (see W4) and schedules. **Nachtlicht:** on/off, temperature, schedule (W5).

### W3 – Bar menus (new repository aco-panel)
- Native Rust app with GTK 4, libadwaita and `gtk4-layer-shell`: small popover panels anchored under the bar symbol
  that was clicked (layer `top`, namespace `aco-panel`, keyboard focus on demand), closed by Escape, a click outside
  or a second click on the symbol. One unique instance that stays warm for a few minutes (inactivity timeout), so
  later clicks open instantly.
- Panels: `aco-panel sound` (output volume slider, mute, output and input device lists, microphone level),
  `network` (WLAN on/off, networks with signal and lock, connect with password inline, enterprise → settings,
  VPN/WireGuard connections), `bluetooth` (on/off, paired devices with connect/disconnect and battery), `display`
  (brightness per screen via brightnessctl, night light switch and temperature), `focus` (modes, durations),
  `appearance` (light/dark, accent swatches, transparency, profile, night light). Each panel has a link to the
  matching settings page (`aco-settings <page>`).
- Backends: `wpctl`/`pactl`, `nmcli`, `bluetoothctl`, `brightnessctl`, `aco-focus`, `aco-nightlight`,
  `aco-theme` — no shell, argument vectors only.
- aco-waybar: clicks on wireplumber, network, bluetooth, backlight and a new `custom/focus` module open the panels;
  scroll on the speaker keeps changing the volume. aco-hypr: layer rule (blur, no animation jump) for `aco-panel`.

### W4 – Focus modes and notification profiles (aco-swaync, command `aco-focus`)
- Modes in `~/.config/aco/focus.conf` (INI): `[work] label=Arbeiten icon=… allow=slack,thunderbird urgent=true
  silent=false`; built-ins `dnd` (Nicht stören), `work` (Arbeiten), `sleep` (Schlafen), `read` (Lesen) and own ones.
- `aco-focus` contract (stable; used by aco-panel, aco-settings, aco-clock, waybar):
  - `aco-focus status [--json]` → `{"mode":"work","label":"Arbeiten","icon":"…","until":"18:00"|null}` (mode `off`)
  - `aco-focus list [--json]` → `[{"id","label","icon","allow":[…],"urgent":bool}]`
  - `aco-focus set ID [--for 30m|1h|…] [--until HH:MM]` and `aco-focus off`
  - `aco-focus waybar` → JSON for the bar module
- Applying a mode: swaync "Nicht stören" for full silence, or generated `notification-visibility` rules
  (allowed apps shown, others muted into the centre) reloaded with `swaync-client -R`; critical notifications and
  alarms always pass. Timed modes end through a transient systemd user timer, schedules through user timers.

### W5 – Night light (aco-hypr, command `aco-nightlight`)
- `hyprsunset` (Arch package) with a rendered `~/.config/hypr/hyprsunset.conf` (profiles by time).
- `aco-nightlight on|off|toggle|status [--json]|temperature K|schedule HH:MM HH:MM|schedule off`, settings in
  `~/.config/aco/nightlight.conf`; the hypr session starts hyprsunset when enabled.

### W6 – Time format (aco-theme and templates)
- New choice `clock = 24|12` (`aco-theme clock 24|12`), tokens `clock_format` (strftime) and `clock_qt` (Qt).
- Rendered into the bar clock (waybar `include` of `~/.config/aco/theme/waybar/clock.jsonc`), the lock screen,
  the SDDM login and `tokens.conf` (apps, aco-clock).

### W7 – Clock app (new repository aco-clock)
- Rust/GTK 4 app "Uhr": world clocks (cities, offset, day/night), alarms (time, repeat days, label, sound, snooze,
  gradual volume, "nur visuell", system notification yes/no), timers (several, presets), stopwatch (laps).
- Alarms survive closing the app and reboots: one systemd user timer per alarm (`aco-clock-alarm-<id>.timer`,
  `Persistent=true`) running `aco-clock --ring ID`, which shows a full alarm window and plays the sound through
  GStreamer; timers of a closed app use transient timers. Alarms ignore focus modes.
- Package `aco-arch-dotfiles-clock` in the base desktop; sounds from `sound-theme-freedesktop` (optdepend).

### W8 – Music and video (aco-music, aco-video, aco-common player)
- Music: several library folders including **remote libraries** (GVfs locations: SMB, NFS, SFTP, WebDAV; indexed
  locally, played as streams), **playlists** (.m3u8), **internet radio** (own stations by URL, plus a search in the
  public radio-browser directory only after the user opts in), album and artist views, queue editing, the
  **compact** medium view next to the existing mini player.
- Video: playlist, chapters, speed, track menus, subtitle/audio delay, picture-in-picture, on-screen controls that
  fade, remembered positions.

### W9 – Release check
- The one-command installation in the fresh VM (`INSTANCE=fresh vm/vm.sh fresh`, `vm/verify-install.sh`) with all
  new packages; then push and update the knowledge base.

## Who builds what

| Workstream | Built by | Repositories |
| --- | --- | --- |
| W1 | agent "files" | aco-files |
| W3 | agent "panel" | aco-panel (new), aco-waybar, aco-hypr (layer rule only) |
| W7 | agent "clock" | aco-clock (new) |
| W8 | agent "media" | aco-music, aco-video, aco-common branch `feat/player-api` |
| W2, W4, W5, W6, W9 | lead | aco-settings, aco-swaync, aco-hypr, aco-theme, aco-waybar (clock include), registry |
