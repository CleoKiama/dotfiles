#!/bin/bash

uid=$(id -u)
rt=/run/user/$uid
scan=$rt/service
live=$rt/s6-rc

# session bus: only start if nothing answers on the socket
if ! busctl --address="unix:path=$rt/bus" status >/dev/null 2>&1; then
    rm -f "$rt/bus"
    dbus-daemon --session --address="unix:path=$rt/bus" \
        --fork --nopidfile --syslog-only
fi
export DBUS_SESSION_BUS_ADDRESS="unix:path=$rt/bus"
# dbus-update-activation-environment --all

# user s6 tree: s6-svscanctl succeeds only if a svscan is listening
if ! s6-svscanctl "$scan" 2>/dev/null; then
    rm -rf "$scan" "$live"            # stale state from a dead tree
    mkdir -p "$scan"
    setsid -f s6-svscan "$scan"
    until s6-svscanctl "$scan" 2>/dev/null; do sleep 0.1; done
    s6-rc-init -c "$HOME/.local/share/s6/rc/compiled" -l "$live" "$scan"
fi

s6-rc -l "$live" -up change default   # no-op for services already up

# shell: bar, notifications, OSD, launcher, clipboard, wallpaper rotation
noctalia >/dev/null 2>&1 &


# Text scaling factor for GTK/Wayland applications
gsettings set org.gnome.desktop.interface text-scaling-factor 1.15

# Claim the PAM-unlocked keyring before it times out / before D-Bus activation spawns a fresh one
gnome-keyring-daemon --start --components=secrets,ssh,pkcs11 >/dev/null 2>&1
export $(gnome-keyring-daemon --start --components=secrets,ssh,pkcs11 2>/dev/null)


# clipboard persistence (Noctalia owns the history; no cliphist watchers)
wl-clip-persist --clipboard regular >/dev/null 2>&1 & # keep clipboard after app closes


hypridle >/dev/null 2>&1 & # screen idle management


$HOME/.config/mango/scripts/ai-router.sh >/dev/null 2>&1 &


$HOME/.local/bin/battery-watcher.sh >/dev/null 2>&1 &

# sway-audio-idle-inhibit  >/dev/null 2>&1 &

# sleep 3 &
# systemctl --user start emacs.service >/dev/null 2>&1 &

