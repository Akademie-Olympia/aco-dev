# Pitfalls

Things that cost time once. Read before debugging in the VM or the registry.

- **`pkill -f <pattern>` over ssh kills your own shell** when the pattern appears in the command line you sent
  (`pkill -f sddm-greeter-qt6`, `pkill -f /usr/lib/code`). Use `pkill -x <name>` or an anchored pattern.
- **GUI apps from ssh:** start them through Hyprland so they get the session environment:
  `vm/vm.sh hypr "dispatch 'hl.dsp.exec_cmd(\"code /path\")'"`. Electron's CLI launcher detaches and dies with the
  ssh session otherwise. Check with `vm/vm.sh hypr clients` (`xwayland: 0` = native Wayland).
- **Unknown theme token aborts the whole render.** After adding a token to aco-theme run `vm/vm.sh sync theme`
  before syncing a component whose template uses it, and raise the component's `aco-arch-dotfiles-aco-theme>=` bound.
- **Template alpha:** `:xNN` gives `rrggbbAA` without `#` and NN is a percentage (`{{accent:x40}}`, not `xe0`).
- **Hyprland Lua dispatchers:** an invalid argument (e.g. `id=`) can crash Hyprland; use `workspace=` forms only.
- **Registry tests need Linux:** macOS lacks `flock` and Python ≥ 3.11 (`tomllib`). Run them in the VM:
  copy `repos/` to `~/src/registry` and run `python3 -B -m unittest discover -s packaging/arch/tests` there.
  Absorbed submodules (`.git` is a file) must get their real Git directory first.
- **Package name = `aco-arch-dotfiles-` + module name** for config modules; the module name is the
  `~/.config/<module>` directory (see D9).
- **Native PKGBUILDs:** keep `options=('!debug')`, otherwise makepkg emits a second `-debug` package and the
  registry build stops ("Expected one output").
- **GTK `Pixbuf` is not `Send`:** decode on a worker thread into raw bytes and build the pixbuf on the UI thread.
- **set -e and helper functions:** a function whose last test fails returns 1 and ends the script; end such helpers
  with `return 0`.
- **QEMU `sendkey` and the German layout:** the VM uses `kb_layout = "de"`, so QEMU's `z` arrives as `y` and the
  other way round (`sendkey ctrl-y` = Ctrl+Z). `mouse_move` is relative and drops quick successive moves; to
  click, place the cursor with `vm/vm.sh hypr "dispatch 'hl.dsp.cursor.move({ x = X, y = Y })'"` and send
  `mouse_button 1` then `mouse_button 0`; `mouse_move 0 0 -2` scrolls down (positive scrolls up).
- **RefCell in `if let`:** `if let Some(x) = cell.borrow().clone() { cell.replace(..) }` panics in edition 2021 –
  the borrow lives until the end of the `if let`. Bind the value first.
- **Application accelerators beat text fields:** `set_accels_for_action` fires before an entry sees the key, so file
  shortcuts (Ctrl+C/V/X, Delete) belong in a `ShortcutController` in the bubble phase instead.
- **GVfs trash listing lags:** a file trashed a moment ago may be missing from `trash:///`; read the `.trashinfo`
  files for undo (aco-files `trash.rs`).
- **An app whose signal handlers hold only `Weak` references is dropped right after `build`**, and with it the
  GStreamer player (state NULL, nothing plays, no error). Keep the `Rc` alive, e.g. in a thread-local list of open
  windows that `close-request` empties (aco-video `app.rs`).
- **`gst-launch-1.0` prints lowercase state names** (`(GstState)playing`); grep accordingly. Test videos made with
  `ffmpeg -f lavfi -i testsrc … -c:v libx264` default to yuv444p, which many decoders and sinks refuse: add
  `-pix_fmt yuv420p`.
- **A GStreamer seek before preroll is dropped silently.** Use `Player::seek`, which waits for READY→PAUSED.
- **gtk4paintablesink builds its GL context on the main thread** when it leaves NULL (≈0.6 s with software GL in
  the VM): don't go through NULL between titles, and switch the view without a crossfade, which would stall.
- **Hyprland window rule effects:** `rounding = 0`, not `no_rounding` (`hyprctl configerrors`: unknown field). The
  stubs in `/usr/share/hypr/stubs/hl.meta.lua` list workspace-rule fields; effect names are in
  `strings /usr/bin/Hyprland`.
- **Cargo patch and lock file:** with the VM-only `.cargo/config.toml` patch the lock records aco-common as a path
  package, and `cargo update -p aco-common` then says "did not match any packages". Remove the patch, put the
  repository's `Cargo.lock` back, then update.
- **tar from macOS** adds `LIBARCHIVE.xattr.com.apple.provenance` headers (harmless warnings in the VM); use
  `tar --no-xattrs`.
- **little_exif can panic on malformed files** (format codes, HEIF boxes); with `panic = "abort"` that ends the
  process. Parse untrusted metadata in a helper process (D26).
- **A removed GPS block leaves an empty `GPSTag` pointer** with little_exif (no position data remains); exiv2 shows
  `Exif.Image.GPSTag` with no `GPSInfo` entries.
- **A removed monitor keeps its swaybg** (aco-wallpaper starts one per output and does not stop it when the output
  goes away, e.g. after `hyprctl output remove`); end it by hand until the wallpaper tool follows output removal.
- **Desktop file icons must exist in an installed theme** (Adwaita, AdwaitaLegacy, hicolor): a name like
  `multimedia-audio-player` silently gives a broken icon in the launcher and in "Open with". Check with
  `find /usr/share/icons -name '<icon>.*'`.
- **Timing GUI starts with `hyprctl layers` in a loop is useless**: one call takes ~100 ms in the VM. Listen for
  `openlayer>>NAMESPACE` on Hyprland's event socket (`.socket2.sock`) instead.
- **QEMU monitor mouse buttons are a bit mask:** `mouse_button 1` left, `2` right, `4` middle (then `0` to release).
- **Software OpenGL in the VM inflates GTK memory and start time** (a panel: 160 MB and 1.8 s with llvmpipe, 50 MB
  and 0.9 s with `GSK_RENDERER=cairo`). Compare with cairo before blaming the app.
- **Starting a GTK client only to forward a command line costs 150–300 ms** (libraries, D-Bus registration). For
  per-click actions use `busctl --user call … org.freedesktop.Application ActivateAction` from a small script.
- **Dev builds in the VM:** `/usr/local/bin/aco-panel` and `aco-panel-open` are links to the dev build so waybar
  (PATH without `~/.local/bin`) can start them; remove them before testing the package.
- **A layer surface cannot move to another monitor.** A kept (hidden) gtk4-layer-shell window stays on the monitor
  it was made for; build a new one when the target monitor changes or disappeared (aco-panel `Shell::surface`).
- **`pkill -f` over ssh:** write the pattern so it does not match itself, e.g. `pkill -f "swaybg -o TEST-[2]"`.

