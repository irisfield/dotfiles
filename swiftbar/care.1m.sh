#!/bin/bash
# <swiftbar.title>Mac care</swiftbar.title>
# <swiftbar.desc>Battery temperature in the menu bar, with warnings about what wears the battery and SSD.</swiftbar.desc>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
#
# Runs every minute (the 1m in the file name). Each warning fires once per
# episode and resets when the condition clears:
#   battery 34 °C or more for 5 min    battery 40 °C or more
#   on battery at 20% or less          plugged in at 100% for 24 h
#   one process at 80% CPU for 10 min  100 GB written to the SSD in a day
#   under 15% disk space free

WARN=34; WARN_MINUTES=5; ALERT=40; COOL=32   # battery °C
LOW=20                                       # % charge, on battery
FULL_HOURS=24                                # plugged in at 100%
CPU=80; CPU_MINUTES=10                       # % of one core, per process
WRITES_GB=100                                # per day
FREE_MIN=15                                  # % free, resets at FREE_MIN + 5

state="$HOME/.local/state/swiftbar-care"
mkdir -p "${state%/*}"

# --- readings
read_battery() { # reads the plist form of ioreg, since its text layout changes between macOS versions
  local sb pack
  sb=$(/usr/sbin/ioreg -a -rn AppleSmartBattery -d1)
  pack=$(/usr/sbin/ioreg -a -rn AppleSmartBatteryPack -d1) # macOS 27+: temperature lives on the pack
  # first "object:key.path" ...: the first of these paths that has a value
  first() {
    local p obj v
    for p in "$@"; do
      obj=${p%%:*}
      v=$(printf '%s' "${!obj}" | /usr/bin/plutil -extract "0.${p#*:}" raw -o - - 2>/dev/null) && [ -n "$v" ] && { echo "$v"; return; }
    done
  }
  echo "Temperature $(first sb:Temperature pack:BatteryData.Temperature)"
  echo "CurrentCapacity $(first sb:CurrentCapacity)"
  echo "ExternalConnected $(first sb:ExternalConnected)"   # true or false
  echo "CycleCount $(first sb:CycleCount)"
  echo "NominalChargeCapacity $(first sb:NominalChargeCapacity sb:BatteryData.NominalChargeCapacity)"
  echo "DesignCapacity $(first sb:DesignCapacity sb:BatteryData.DesignCapacity)"
}
read_cpu() { /bin/ps -Aceo pcpu=,pid=,comm= | /usr/bin/awk -v min="$CPU" '$1 >= min'; }
read_writes() { # bytes written to the internal SSD since boot
  /usr/sbin/ioreg -c IOBlockStorageDriver -r -w0 -l | /usr/bin/awk -F'"Bytes \\(Write\\)"=' 'NF > 1 { split($2, a, /[,}]/); if (a[1] + 0 > max) max = a[1] + 0 } END { printf "%.0f", max }'
}
read_free() { /bin/df -k /System/Volumes/Data | /usr/bin/awk 'NR == 2 { printf "%.0f", $4 / $2 * 100 }'; }

while read -r key value; do
  case $key in
    Temperature) temp_raw=$value ;;
    CurrentCapacity) pct=$value ;;
    ExternalConnected) plugged=$value ;;
    CycleCount) cycles=$value ;;
    NominalChargeCapacity) full=$value ;;
    DesignCapacity) design=$value ;;
  esac
done < <(read_battery)
# a macOS update can move these values again: say so instead of showing 0°
if [ -z "$temp_raw" ] || [ -z "$pct" ] || [ -z "$plugged" ] || [ -z "$full" ] || [ -z "$design" ]; then
  echo "– | sfimage=thermometer.medium"
  echo "---"
  echo "Cannot read battery data | color=#8e8e93"
  echo "macOS may have moved it. The script needs updating. | size=11 color=#8e8e93"
  exit 0
fi
temp=$(/usr/bin/awk -v t="$temp_raw" 'BEGIN { printf "%.1f", t / 100 }')
t10=$((temp_raw / 10))   # tenths of a degree, for threshold checks
health=$(/usr/bin/awk -v f="$full" -v d="$design" 'BEGIN { printf "%.0f", f / d * 100 }')
writes=$(read_writes)
free=$(read_free)
now=$(date +%s)
today=$(date +%F)

# --- memory between runs
hot_since=0; heat_warned=0; alert_warned=0; low_warned=0
full_since=0; full_warned=0
cpu_track=""                         # "pid:minutes:warned " per busy process
day=""; day_base=0; day_offset=0; last_writes=0; writes_warned=0
free_warned=0
[ -f "$state" ] && . "$state"

notify() { # title, subtitle, body
  enc() { /usr/bin/python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$1"; }
  /usr/bin/open -g "swiftbar://notify?plugin=care.1m.sh&title=$(enc "$1")&subtitle=$(enc "$2")&body=$(enc "$3")"
}

# --- battery temperature
if [ "$t10" -ge $((WARN * 10)) ]; then
  [ "$hot_since" -eq 0 ] && hot_since=$now
  if [ "$heat_warned" -eq 0 ] && [ $((now - hot_since)) -ge $((WARN_MINUTES * 60)) ]; then
    notify "Battery Running Warm" "$temp °C for $WARN_MINUTES min" "Sustained heat ages the battery. Ease the load."
    heat_warned=1
  fi
else
  hot_since=0
fi
if [ "$t10" -ge $((ALERT * 10)) ] && [ "$alert_warned" -eq 0 ]; then
  notify "Battery Too Hot" "$temp °C" "Heat this high causes lasting wear. Ease the load now."
  alert_warned=1
fi
[ "$t10" -lt $((COOL * 10)) ] && { heat_warned=0; alert_warned=0; }

# --- charge level
if [ "$plugged" = "false" ] && [ "$pct" -le "$LOW" ] && [ "$low_warned" -eq 0 ]; then
  notify "Battery Low" "$pct% remaining" "Deep discharges add wear. Plug in soon."
  low_warned=1
fi
[ "$plugged" = "true" ] && low_warned=0

if [ "$plugged" = "true" ] && [ "$pct" -ge 99 ]; then
  [ "$full_since" -eq 0 ] && full_since=$now
  if [ "$full_warned" -eq 0 ] && [ $((now - full_since)) -ge $((FULL_HOURS * 3600)) ]; then
    notify "Charge Limit Not Holding" "100% for $FULL_HOURS h" "Staying full ages the battery. Check Battery settings."
    full_warned=1
  fi
elif [ "$pct" -lt 95 ]; then
  full_since=0; full_warned=0
fi

# --- runaway processes
new_track=""; hog_line=""
while read -r p_cpu p_pid p_name; do
  [ -n "$p_pid" ] || continue
  minutes=0; warned=0
  for entry in $cpu_track; do
    IFS=: read -r t_pid t_min t_warned <<<"$entry"
    [ "$t_pid" = "$p_pid" ] && { minutes=$t_min; warned=$t_warned; }
  done
  minutes=$((minutes + 1))
  if [ "$minutes" -ge "$CPU_MINUTES" ]; then
    hog_line="$p_name at ${p_cpu%.*}% for $minutes min"; hog_name=$p_name; hog_cpu=${p_cpu%.*}
    if [ "$warned" -eq 0 ]; then
      notify "High CPU Use" "$p_name at ${p_cpu%.*}% for $CPU_MINUTES min" "Sustained load heats the Mac. Quit it if unneeded."
      warned=1
    fi
  fi
  new_track="$new_track$p_pid:$minutes:$warned "
done < <(read_cpu)
cpu_track=$new_track

# --- SSD writes today (the counter restarts at 0 on every boot)
if [ "$day" != "$today" ]; then
  day=$today; day_base=$writes; day_offset=0; writes_warned=0
elif [ "$writes" -lt "$last_writes" ]; then
  day_offset=$((day_offset + last_writes - day_base)); day_base=0
fi
last_writes=$writes
written_gb=$(( (day_offset + writes - day_base) / 1073741824 ))
if [ "$written_gb" -ge "$WRITES_GB" ] && [ "$writes_warned" -eq 0 ]; then
  notify "Heavy Disk Writes" "$written_gb GB today" "Unusual writing wears the SSD. Check what is writing."
  writes_warned=1
fi

# --- free space
if [ "$free" -lt "$FREE_MIN" ] && [ "$free_warned" -eq 0 ]; then
  notify "Disk Almost Full" "$free% free" "A full SSD slows down and wears faster."
  free_warned=1
fi
[ "$free" -ge $((FREE_MIN + 5)) ] && free_warned=0

cat >"$state" <<EOF
hot_since=$hot_since; heat_warned=$heat_warned; alert_warned=$alert_warned; low_warned=$low_warned
full_since=$full_since; full_warned=$full_warned
cpu_track="$cpu_track"
day=$day; day_base=$day_base; day_offset=$day_offset; last_writes=$last_writes; writes_warned=$writes_warned
free_warned=$free_warned
EOF

# --- menu bar: monochrome like Apple's own items; color only when something needs attention
ORANGE="#f5a524"; RED="#e5484d"
hot=0; [ "$t10" -ge $((WARN * 10)) ] && hot=1
w_flag=$writes_warned
f_flag=0; [ "$free" -lt "$FREE_MIN" ] && f_flag=1
issue=0
[ "$hot" -eq 1 ] || [ "$full_warned" -eq 1 ] || [ -n "$hog_line" ] || [ "$w_flag" -eq 1 ] || [ "$f_flag" -eq 1 ] && issue=1
if [ "$t10" -ge $((ALERT * 10)) ]; then
  echo "${temp}° | sfimage=thermometer.high sfcolor=$RED color=$RED"
elif [ "$issue" -eq 1 ]; then
  echo "${temp}° | sfimage=thermometer.medium sfcolor=$ORANGE color=$ORANGE"
else
  echo "${temp}° | sfimage=thermometer.medium"
fi

# --- dropdown: icon, label, value on the right; flagged rows turn orange
row() { # flag, symbol, label, value
  if [ "$1" -eq 1 ]; then
    echo "$3 | sfimage=$2 sfcolor=$ORANGE color=$ORANGE badge=\"$4\""
  else
    echo "$3 | sfimage=$2 badge=\"$4\""
  fi
}
header() { echo "$1 | size=11 color=#8e8e93"; }


echo "---"
header "Battery"
row "$hot" thermometer.medium "Temperature" "$temp °C"
row 0 arrow.triangle.2.circlepath "Cycles" "$cycles"
row 0 heart "Health" "$health%"
echo "---"
header "Mac"
if [ -n "$hog_line" ]; then row 1 cpu "$hog_name" "$hog_cpu%"; else row 0 cpu "CPU" "Normal"; fi
row "$w_flag" square.and.pencil "Written today" "$written_gb GB"
row "$f_flag" internaldrive "Free space" "$free%"
echo "---"
echo "Updated $(date +%H:%M) | size=11 color=#8e8e93"
