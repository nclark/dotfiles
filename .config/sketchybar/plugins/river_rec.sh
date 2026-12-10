#!/usr/bin/env bash
# River recording item: an R in the bar. White when River is not
# recording; sky blue while `river record` runs. Click for
# a popup of device pairs; click a pair to make its output and its input
# the defaults, both at once (the popup stays open). Uses SwitchAudioSource
# (brew install switchaudio-osx). The sound item has the two separate lists.
#
#   river_rec.sh            (as the item's script)  icon state, popup on click
#   river_rec.sh select N   switch to pair N (1-based)

PATH="/opt/homebrew/bin:$PATH"
SAS=SwitchAudioSource
ITEM=river_rec
PLUGIN="$HOME/.config/sketchybar/plugins/river_rec.sh"
RIVER_HOME="${RIVER_HOME:-$HOME/river}"

# One pair per line: label|output device|input device (names as
# `SwitchAudioSource -a` prints them).
PAIRS=(
  "PowerConf|PowerConf|PowerConf"
  "PowerConf (Bluetooth)|Anker PowerConf|Anker PowerConf"
  "Jabra|Jabra Engage 75 SE|Jabra Engage 75 SE"
  "MacBook Pro|MacBook Pro Speakers|MacBook Pro Microphone"
  "PA27JCV + C920|PA27JCV|HD Pro Webcam C920"
)

ICON_REC="R"
ICON_IDLE="R"
COLOR_REC=0xff87ceeb
COLOR_IDLE=0xffffffff

# True while a recording runs. current.json is there for the whole
# recording; `river record --status` rules out a file left by a crash.
recording() {
  [ -f "$RIVER_HOME/.cache/recordings/current.json" ] || return 1
  [ "$("$RIVER_HOME/bin/river" record --status 2>/dev/null | head -n 1)" != "not recording" ]
}

set_icon() {
  if recording; then
    sketchybar --set "$ITEM" icon="$ICON_REC" icon.color=$COLOR_REC
  else
    sketchybar --set "$ITEM" icon="$ICON_IDLE" icon.color=$COLOR_IDLE
  fi
}

has() { # has TYPE NAME
  $SAS -a -t "$1" | grep -Fxq -- "$2"
}

build_popup() {
  sketchybar --remove '/river_rec\.row\..*/' >/dev/null 2>&1
  local out in i=0 pair label o n mark
  out=$($SAS -c -t output)
  in=$($SAS -c -t input)
  for pair in "${PAIRS[@]}"; do
    i=$((i + 1))
    IFS='|' read -r label o n <<<"$pair"
    if [ "$o" = "$out" ] && [ "$n" = "$in" ]; then mark="󰄬"; else mark=" "; fi
    if has output "$o" && has input "$n"; then
      sketchybar --add item "river_rec.row.$i" popup."$ITEM" \
                 --set "river_rec.row.$i" icon="$mark" \
                                          icon.color=0xff00eeff \
                                          icon.padding_left=10 \
                                          icon.width=24 \
                                          label="$label" \
                                          label.padding_right=14 \
                                          click_script="$PLUGIN select $i"
    else
      # A device of the pair is not connected: shown, not clickable.
      sketchybar --add item "river_rec.row.$i" popup."$ITEM" \
                 --set "river_rec.row.$i" icon=" " \
                                          icon.padding_left=10 \
                                          icon.width=24 \
                                          label="$label" \
                                          label.color=0xff666666 \
                                          label.padding_right=14
    fi
  done
}

if [ "$1" = "select" ]; then
  IFS='|' read -r _ o n <<<"${PAIRS[$(($2 - 1))]}"
  $SAS -t output -s "$o" >/dev/null
  $SAS -t input -s "$n" >/dev/null
  build_popup
  exit 0
fi

case "$SENDER" in
  mouse.clicked)
    build_popup
    sketchybar --set "$ITEM" popup.drawing=toggle
    ;;
  mouse.exited.global)
    sketchybar --set "$ITEM" popup.drawing=off
    ;;
  *)
    set_icon
    ;;
esac
