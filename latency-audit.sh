#!/usr/bin/env bash
set -u

PROC_ROOT=${PROC_ROOT:-/proc}
SYS_ROOT=${SYS_ROOT:-/sys}

usage() {
  printf 'Usage: %s [--help]\n' "${0##*/}"
  printf 'Read-only Linux latency diagnostics. No settings are changed.\n'
}

if [[ ${1:-} == "--help" ]]; then
  usage
  exit 0
elif [[ $# -gt 0 ]]; then
  usage >&2
  exit 2
fi

read_value() {
  local label=$1 path=$2 value
  if [[ -r $path ]] && IFS= read -r value < "$path"; then
    printf '%-30s %s\n' "$label" "$value"
  else
    printf '%-30s %s\n' "$label" "unavailable"
  fi
}

printf 'Linux Latency Audit\n'
printf '===================\n\n'
printf 'Kernel interfaces\n'
read_value 'kernel.timer_migration' "$PROC_ROOT/sys/kernel/timer_migration"
read_value 'vm.stat_interval' "$PROC_ROOT/sys/vm/stat_interval"
read_value 'kernel.sched_autogroup_enabled' "$PROC_ROOT/sys/kernel/sched_autogroup_enabled"

printf '\nCPU topology\n'
read_value 'online CPUs' "$SYS_ROOT/devices/system/cpu/online"
model=$(awk -F ': *' '/^model name[[:space:]]*:/ { print $2; exit }' "$PROC_ROOT/cpuinfo" 2>/dev/null || true)
if [[ -n $model ]]; then
  printf '%-30s %s\\n' 'CPU model' "$model"
else
  printf '%-30s %s\\n' 'CPU model' 'unavailable'
fi

printf '\nCPU frequency policies\n'
found=0
for policy in "$SYS_ROOT"/devices/system/cpu/cpufreq/policy[0-9]*; do
  [[ -d $policy ]] || continue
  found=1
  name=${policy##*/}
  read_value "$name scaling_governor" "$policy/scaling_governor"
  read_value "$name min_freq_kHz" "$policy/scaling_min_freq"
  read_value "$name max_freq_kHz" "$policy/scaling_max_freq"
done
if (( found == 0 )); then
  printf '%s\n' 'CPU frequency policies          unavailable'
fi

printf '\nCPU idle states\n'
idle_root="$SYS_ROOT/devices/system/cpu/cpu0/cpuidle"
if [[ -d $idle_root ]]; then
  for state in "$idle_root"/state[0-9]*; do
    [[ -d $state ]] || continue
    read_value "${state##*/} name" "$state/name"
    read_value "${state##*/} disable" "$state/disable"
  done
else
  printf '%s\n' 'CPU idle states                  unavailable'
fi

printf '\nGraphics drivers\n'
if [[ -d $SYS_ROOT/class/drm ]]; then
  found=0
  for card in "$SYS_ROOT"/class/drm/card[0-9]*; do
    [[ -e $card ]] || continue
    found=1
    driver=$(readlink "$card/device/driver" 2>/dev/null || true)
    printf '%-30s %s\n' "${card##*/}" "${driver##*/}"
  done
  (( found == 1 )) || printf '%s\n' 'DRM devices                      unavailable'
else
  printf '%s\n' 'DRM devices                      unavailable'
fi

printf '\nNote: diagnostic output only; no system settings were modified.\n'
