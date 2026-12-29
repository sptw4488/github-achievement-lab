#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/proc/sys/kernel" "$TMP/proc/sys/vm"
mkdir -p "$TMP/sys/devices/system/cpu/cpufreq/policy0"
mkdir -p "$TMP/sys/devices/system/cpu/cpu0/cpuidle/state0"

printf '0\n' > "$TMP/proc/sys/kernel/timer_migration"
printf '0-3\n' > "$TMP/sys/devices/system/cpu/online"
printf 'Test CPU Model 1234\n' > "$TMP/proc/cpuinfo"
printf '10\n' > "$TMP/proc/sys/vm/stat_interval"
printf 'schedutil\n' > "$TMP/sys/devices/system/cpu/cpufreq/policy0/scaling_governor"
printf '400000\n' > "$TMP/sys/devices/system/cpu/cpufreq/policy0/scaling_min_freq"
printf '4200000\n' > "$TMP/sys/devices/system/cpu/cpufreq/policy0/scaling_max_freq"
printf 'C1\n' > "$TMP/sys/devices/system/cpu/cpu0/cpuidle/state0/name"
printf '0\n' > "$TMP/sys/devices/system/cpu/cpu0/cpuidle/state0/disable"

output=$(PROC_ROOT="$TMP/proc" SYS_ROOT="$TMP/sys" bash "$ROOT/latency-audit.sh")
grep -Fq 'kernel.timer_migration' <<< "$output"
grep -Fq '0' <<< "$output"
grep -Fq 'vm.stat_interval' <<< "$output"
grep -Fq '10' <<< "$output"
grep -Fq 'policy0 scaling_governor' <<< "$output"
grep -Fq 'schedutil' <<< "$output"
grep -Fq 'online CPUs' <<< "$output"
grep -Fq '0-3' <<< "$output"
grep -Fq 'CPU model' <<< "$output"
grep -Fq 'Test CPU Model 1234' <<< "$output"
grep -Fq 'state0 name' <<< "$output"
grep -Fq 'C1' <<< "$output"

rm "$TMP/proc/sys/kernel/timer_migration"
output=$(PROC_ROOT="$TMP/proc" SYS_ROOT="$TMP/sys" bash "$ROOT/latency-audit.sh")
grep -Fq 'kernel.timer_migration' <<< "$output"
grep -Fq 'unavailable' <<< "$output"

if PROC_ROOT="$TMP/proc" SYS_ROOT="$TMP/sys" bash "$ROOT/latency-audit.sh" unexpected >/dev/null 2>&1; then
  echo "unexpected argument should fail" >&2
  exit 1
fi

echo "All latency-audit tests passed."
