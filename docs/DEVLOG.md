# Development log

Short, dated notes of what was done in each working session and where. Newest first. Details live in the commits
of the component repositories; decisions in [DECISIONS.md](DECISIONS.md).

## 2026-11-30
- **Bar menus** (new repository aco-panel, package `aco-arch-dotfiles-panel` in the base desktop, D31): sound,
  network, Bluetooth, display, focus and appearance panels; waybar wiring (left menu, right settings, middle mute,
  focus module, Bluetooth visible while on); swaync control centre and notification texts in English with a Focus
  button. Checked in the VM: position under the click and on a second (headless) monitor, Escape, outside click,
  second click, switching by clicking another symbol, idle exit, typing; sound (volume, mute, devices),
  appearance (light/dark, accent, night light), focus (Work for 1 h, off). Network, Bluetooth and brightness only in
  their fallback states (the VM has no NetworkManager, Wi-Fi, Bluetooth or backlight); their parsers have tests.
  Timing in the VM with software rendering: 0.16–0.32 s per click while running, 1.8 s on the first click.
  Checked on the final build: the keyboard comes back after Escape and after an outside click (typed into a
  terminal), idle exit through the D-Bus path, the control centre's Focus button, a click on the clock closes the
  panel, and one process places panels on the main monitor, a second monitor and the main monitor again after the
  second one was removed.

## 2026-11-29
- **Settings: date & time:** 24/12-hour clock for the whole desktop (bar switched to "09:34 PM" and back), time zone
  with search and automatic time through systemd-timedated; polkit agent added to the session (D30). Checked in the
  VM: the password prompt appears in the ACO look, cancelling leaves everything unchanged with a clear message and
  the switch flips back. Setting a zone with the password was not tried (agents do not type passwords into system
  prompts).
- **Settings: default apps** (aco-settings 0.2.0, first page in English with German catalog): browser, mail,
  calendar, folders, music, videos, pictures, PDF, text, archives; changes go through GIO into
  `~/.config/mimeapps.list` (only the types the app declares), "Use the ACO apps" sets the installed ACO apps.
  Checked in the VM: Music → mpv wrote all its audio types, the ACO button switched four categories, German UI.
  Found on the way: Music, Video and Images named icons no installed theme has (broken in the launcher); they now
  use AdwaitaLegacy's `audio-/video-/image-x-generic` until the apps get own icons.
- **Files** (aco-files 0.2.0): one slim header (navigation, path, search, view, new, menu), the full context menu
  (Open with ▸ apps, Move/Copy to …, Compress ▸ five formats or an own name, Unpack here/to …, New ▸ with
  `~/Templates`, View ▸, Sort by ▸), safe archives (D29), English UI with German catalog (195 texts), dates in the
  system's 24/12-hour format. Checked in the VM: unpack (single folder comes out directly, " (2)" for existing
  names), a `../` archive refused with nothing written outside, a 27 GB archive bomb refused before unpacking,
  ZIP packing, rename, properties, template, Move to … through the portal folder picker.
- **Clock app** (new repository aco-clock, package `aco-arch-dotfiles-clock` in the base desktop): world clock,
  alarms, stopwatch with laps, timers with presets; ringing through systemd user timers (D28). Checked end to end in
  the VM with the app closed: the alarm rang on time with window, looping sound and critical notification, snooze
  rescheduled it, it rang again under Do Not Disturb, Stop ended it, the one-time alarm switched itself off and no
  units were left; a timer rang with the app closed; pause, resume and delete leave no stale units; German UI.
  Registry: 70 tests and the component check pass.
- **Bar:** English labels; window names for the clock.

## 2026-11-28
- **Installer:** one command installs the complete desktop (D20): login screen, network, Bluetooth and power
  profiles enabled, signed test repositories for the VM check (D21); `vm/verify-install.sh` checks a fresh VM.
- **Desktop controls:** 24/12-hour time everywhere (`aco-theme clock`, bar, lock screen, login), focus modes with
  `aco-focus` (Do Not Disturb, Work, Sleep, Read; muted apps, timed modes), night light with `aco-nightlight`
  (hyprsunset; no visible effect in QEMU, which has no colour transform).
- **Windows:** keyboard window mode (D23) checked with a second, headless monitor; window gaps removed (D24).
- **Languages:** English first with PO catalogs (D22); music, video and images are English with German catalogs,
  the bar labels are English. `tools/i18n-check.py` keeps catalogs complete.
- **Video:** streaming-style player (D25): start page with Continue watching, resume, Up next, playlist, chapters,
  tracks, speed with reset, DVD folders/images; checked in the VM (resume after the deferred-seek fix, speed carried
  to the next title, DVD playback, German UI). Player fixes in aco-common (D27).
- **Music:** speed menu (Ctrl+−/+/0) and MPRIS `Rate`, appearance preferences; mini player checked.
- **Images:** properties with EXIF (camera, lens, exposure, location, description fields), editing, *Remove
  location*, *Remove all metadata*, metadata kept when saving rotated or cropped pictures; parsing isolated in a
  helper process (D26). Verified with exiv2 as an independent reader; 300 corrupted files: no crash.

## 2026-11-27
- **Compact chrome refinement:** shared GTK workspaces now use slim unframed tool actions, quieter navigation,
  circular accent swatches and a 0.94 chrome alpha with the existing transparency toggle. Files and Editor expose
  creation and save as icon actions. Checked Settings, Files, Editor and PDF visually in the Arch VM, and verified
  the theme renders alpha 1 when transparency is off. Theme 0.3.0 introduces the chrome token, and GTK 4 requires
  that version so partial package updates stay renderable.
- **Native workspace design** (aco-gtk4): opaque palette surfaces, distinct action buttons and shared navigation
  styling. Settings has grouped search and Files has an address bar and creation menu.
- **Documents and media:** Editor adds cursor position and detects external changes before saving. PDF adds
  page thumbnails, fit modes and per-match navigation. Images adds previous/next controls and dimensions.
  Music keeps its active queue through the library scan. Video exposes ten-second skip controls.
- **VM checks:** opened all seven native apps under Hyprland and captured dark-theme screenshots. Verified
  settings search, Files navigation, Editor save and conflict handling, PDF search, image navigation, music
  playback with stable queue metadata, and video subtitles and seeking.
- **Installer:** the base metapackage depends on all seven native apps. The 68 registry and installer tests pass
  on Arch, and Pacman reports the expected dependencies in both built metapackages.
- **Code - OSS theming** (aco-code): generated colour theme + first-run settings; verified in the VM (native
  Wayland, colours match the palette). aco-theme 0.2.0 adds `vscode_base` and login hooks.
- **Repository split:** aco-media-tools became a meta package; aco-music, aco-video, aco-images, aco-pdf, aco-edit and
  the shared crate aco-common have their own repositories. Each app builds alone with a committed `Cargo.lock`.
- **Registry** (aco-arch-dotfiles): native packages, add-ons, `aco-arch-dotfiles-full`, build dependencies in CI,
  component checks for native apps (lock file, desktop entries); install groups in `install.sh` and `aco`.
- **aco-hypr:** default apps are the ACO apps (fallback Celluloid/Amberol), players and Firefox no longer hard
  dependencies, Electron on Wayland.
- **GitHub:** created the public repositories aco-music, aco-video, aco-images, aco-pdf, aco-edit, aco-media-tools,
  aco-code, aco-obsidian, aco-settings, aco-qt, aco-sddm, aco-rofi, aco-greetd; pushed `develop` everywhere.
- **aco-dev:** registered the new submodules; this knowledge base (COMPONENTS, DECISIONS, ROADMAP, DEVLOG, PITFALLS).
- **aco-files:** new file manager (Rust, GTK 4) written and tested in the VM; fixed during testing: a RefCell borrow
  held across `if let` (crash on "up"), lost preview callbacks on rebinding, paste going into the selected folder,
  focus loss after menus (file shortcuts now on the window in the bubble phase), unreliable `trash:///` for undo.
  Registered as a native base package; aco-hypr uses it for Super+E and folders, Dolphin is optional.
- **CI:** native app repositories got the package workflow; develop CI stays red until the release merge (ROADMAP).
- **Review fixes:** aco-files no longer deletes skipped files when a move merges folders; a window with a running
  operation hides until it is done. `aco install <group>` no longer re-activates modules the user deactivated
  (new CLI tests). Verified in the VM: SFTP mount with password dialog, FileManager1 over D-Bus, dialogs.

## 2026-11-26
- Bar, control centre, notification side panel, Arch menu, energy menu, lock screen and SDDM login redesigned.
- Profiles graphit, kuehl, warm next to aco; settings app aco-settings (Rust); Dolphin themed through aco-qt.
- First versions of the native media apps, PDF reader and editor (then still one workspace in aco-media-tools).
- Obsidian snippet for every vault (aco-obsidian); Catppuccin leftovers removed from tmux, docs and vim.
