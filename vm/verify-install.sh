#!/usr/bin/env bash
# Checks inside a freshly installed system that the ACO installation is complete:
# packages, file integrity, user activation, apps, desktop services and theme.
# Usage (from vm/): INSTANCE=fresh ./vm.sh ssh 'bash -s' < verify-install.sh [-- full]
# Prints one line per check and a summary; exits non-zero if anything failed.
set -uo pipefail
failed=0
passed=0
ok() { printf '  ok    %s\n' "$*"; passed=$((passed + 1)); }
bad() { printf '  FAIL  %s\n' "$*"; failed=$((failed + 1)); }
check() { # description command...
    local what=$1
    shift
    if "$@" >/dev/null 2>&1; then ok "$what"; else bad "$what"; fi
}

echo '== Packages'
installed=$(pacman -Qq | grep -c '^aco-arch-dotfiles' || true)
available=$(pacman -Slq arch-dotfiles 2>/dev/null | grep -vc '^aco-arch-dotfiles-greetd$' || true)
if [[ $installed -ge $available && $available -gt 0 ]]; then
    ok "all $available repository packages installed (greetd is optional)"
else
    bad "installed $installed of $available repository packages"
    comm -13 <(pacman -Qq | sort) <(pacman -Slq arch-dotfiles | grep -v '^aco-arch-dotfiles-greetd$' | sort) | sed 's/^/        missing: /'
fi
broken=$(pacman -Qkq $(pacman -Qq | grep '^aco-arch-dotfiles') 2>/dev/null | head -5)
[[ -z $broken ]] && ok "package files intact (pacman -Qk)" || bad "missing files: $broken"
for app in firefox obsidian code; do
    check "add-on application $app installed" pacman -Q "$app"
done

echo '== User activation'
status=$(aco status 2>&1 | head -1)
[[ $status == Active. ]] && ok "aco status: Active." || bad "aco status: $status"
for module in hypr waybar swaync rofi kitty nvim tmux zsh yazi gtk-3.0 gtk-4.0 qt6ct aco-theme wallpaper aco-code aco-obsidian; do
    if [[ -L $HOME/.config/$module && -e $HOME/.config/$module ]]; then
        ok "~/.config/$module linked"
    else
        bad "~/.config/$module not linked"
    fi
done
check "user sync timer enabled" systemctl --user is-enabled aco-arch-dotfiles-sync.timer

echo '== Native apps'
for app in aco-settings aco-files aco-pdf aco-edit aco-music aco-video aco-images; do
    binary=$(command -v "$app" || true)
    if [[ -z $binary ]]; then
        bad "$app missing"
    elif ldd "$binary" | grep -q 'not found'; then
        bad "$app has unresolved libraries: $(ldd "$binary" | grep 'not found' | head -2)"
    else
        ok "$app installed, libraries resolve"
    fi
done
for entry in org.aco.Settings org.aco.Files org.aco.Pdf org.aco.Edit org.aco.Music org.aco.Video org.aco.Images; do
    check "desktop entry $entry" test -f "/usr/share/applications/$entry.desktop"
done

echo '== Desktop services'
check "login screen sddm enabled" systemctl is-enabled sddm.service
check "graphical boot" test "$(systemctl get-default)" = graphical.target
check "bluetooth enabled" systemctl is-enabled bluetooth.service
check "power profiles enabled" systemctl is-enabled power-profiles-daemon.service
if systemctl is-enabled --quiet systemd-networkd.service; then
    if systemctl is-enabled --quiet NetworkManager.service; then
        bad "NetworkManager enabled although systemd-networkd manages the network"
    else
        ok "NetworkManager left off (systemd-networkd in use)"
    fi
else
    check "NetworkManager enabled" systemctl is-enabled NetworkManager.service
fi
check "login theme assembled" test -f /var/lib/aco-sddm/themes/aco/theme.conf
check "Hyprland session available" test -f /usr/share/wayland-sessions/hyprland.desktop

echo '== Theme'
if command -v aco-theme >/dev/null && aco-theme --quiet apply >/dev/null 2>&1; then
    ok "aco-theme renders"
else
    bad "aco-theme apply failed"
fi
for file in gtk-4.0/theme.css gtk-4.0/tokens.conf waybar/colors.css hypr/theme.lua; do
    check "rendered ~/.config/aco/theme/$file" test -e "$HOME/.config/aco/theme/$file"
done

printf '\n%d passed, %d failed\n' "$passed" "$failed"
((failed == 0))
