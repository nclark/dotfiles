#!/usr/bin/env bash

# Shows a small light-blue dot while any app is using a microphone (the state
# that lights the orange dot in the real, hidden menu bar). Hidden otherwise.
#
# mic-in-use (~/.local/bin, source in ../helpers) only reads Core Audio
# properties. It never opens a device, so it does not light the indicator
# itself and needs no microphone permission.

PATH="/opt/homebrew/bin:$HOME/.local/bin:$PATH"

# Build the helper on a fresh machine (it isn't tracked as a binary).
if ! command -v mic-in-use >/dev/null 2>&1; then
  mkdir -p "$HOME/.local/bin"
  swiftc -O -o "$HOME/.local/bin/mic-in-use" \
    "$HOME/.config/sketchybar/helpers/mic-in-use.swift" >/dev/null 2>&1 || exit 0
fi

if mic-in-use >/dev/null 2>&1; then
  sketchybar --set "$NAME" drawing=on
else
  sketchybar --set "$NAME" drawing=off
fi
