# Target hardware and open assumptions

The destination is a separate Lenovo laptop, supplied as Intel Pentium N4200, 4 cores / 4 threads, 1.10 GHz base frequency, Intel HD Graphics 505, BIOS 6GCN20WW. System Model was reported as `INVALID`. None of these supplied values has been verified on the laptop yet.

Supplied display specification: 1366×768 (16:9); not yet verified by the target audit. RAM, storage medium/capacity, Wi-Fi chipset, battery health, Bluetooth controller, touchpad, boot mode and Secure Boot state are unknown. No development-machine hardware information is substituted for these fields.

After Arch installation, run `scripts/hardware-audit.sh`. It records CPU, RAM, GPU/driver, storage, display, battery, wireless chipset, Bluetooth, touchpad, firmware boot mode and detectable Secure Boot state without collecting MAC addresses, serial numbers, UUIDs or product keys. It recommends optional packages only from detected hardware facts. ZRAM is only suggested when detected RAM is below 8 GiB; no memory amount is assumed here.

For the supplied Pentium N4200 / Apollo Lake / Intel HD Graphics 505 target, the kernel's `i915` driver is the appropriate kernel driver; this is built into the kernel and is not an extra package. `mesa` is in the official graphics baseline for OpenGL. The obsolete Xorg-only `xf86-video-intel` is not included, and no Vulkan package is selected. `intel-media-driver` remains optional for VA-API/video acceleration; validate support and codec needs on the target before adding it. `scripts/hardware-audit.sh` reports the bound kernel driver when detectable.

Display setup uses the output's native mode and Mango's default scale (1.0); there is no hardcoded resolution, output name or scale rule. At 1366×768 the bottom Waybar remains 30px high with its original typography; dynamic window, media and network labels are capped so the modules can fit. Rofi remains centered at 600px wide, and wlogout retains its centered default layout with compact button spacing. Actual clipping, centering and transparency still need visual checks at the target's native resolution.

The remaining `hardware.txt` manifest is optional and should be reviewed against the report. BlueZ packages are only needed if the target actually has Bluetooth hardware and Bluetooth is wanted.
