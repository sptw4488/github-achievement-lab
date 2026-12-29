# Linux Latency Audit

A small, read-only Linux diagnostic script for inspecting kernel and CPU settings that can affect interactive latency and gaming frame pacing.

It reports selected kernel sysctls, CPU frequency policies, CPU idle configuration, IRQ visibility, and graphics driver names. It does not attempt to decide which values are universally optimal.

## Requirements

- Linux
- Bash 4.0 or newer
- Read access to the relevant `/proc` and `/sys` files

No root access or external packages are required.

## Usage

```sh
bash ./latency-audit.sh
bash ./latency-audit.sh --help
```

The report is diagnostic only. It never writes to `/proc`, `/sys`, sysctl settings, boot parameters, CPU affinity, or device power controls.

Some values may be shown as unavailable when the kernel, driver, hardware, or permissions do not expose them. CPU frequency values are reported in the units exported by sysfs (normally kHz).

## Testing

```sh
bash -n ./latency-audit.sh
bash ./tests/test-latency-audit.sh
```

Tests use temporary fixture files and do not modify host settings.

## Scope

This project favors transparent observation over blanket "optimization" presets. A setting that helps one machine or workload can harm another; this tool reports state without applying recommendations or changing the system.
