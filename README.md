# AERA Recovery device tree for Samsung Galaxy A55 5G

<p align="center"><img src="docs/screenshots/hero.jpg" alt="AERA Recovery on the Galaxy A55" width="100%"></p>


Device: Samsung Galaxy A55 5G (`SM-A556E`), codename `a55x`
Platform: Samsung Exynos 1480 (`s5e8845`)
Layout: A/B, dynamic partitions (`super`), recovery in `vendor_boot` (header v4, 64 MiB)
Display: 1080x2340 punch-hole panel
Based on: AERA Recovery Project `aera-16.0`

This is an unofficial community port. It is not an official AERA device and
does not imply official support from the AERA project.

## Status

**Work in progress.** It boots and the whole UI can be navigated. Tested on one device only: `SM-A556E`, bootloader `A556EXXSABYI4`, running a
DeathUI 9 port with the Thanatos 6.1.177 kernel.

| Area | State |
|---|---|
| Boot into AERA from `vendor_boot` | Works |
| Display (DRM), software rendering | Works |
| Touch and navigation | Works |
| A/B slot handling (AIDL boot control, started by init) | Works |
| Haptics (Samsung AIDL vibrator HAL) | Works |
| Flashlight | Works (alpha9; `/sys/class/leds/flashlight` is created in `init.recovery.s5e8845.rc`) |
| PC connection | Works |
| Update check | Uses the official AERA catalog, which has no `a55x` entry: it reports no update channel. Not wired to GitHub yet |
| Wi-Fi (Samsung SLSI WLBT, `scsc_wlan`) | Works: scans 2.4 and 5 GHz, connects to a WPA2 network, gets an IP, and the in-app network test passes (internet and DNS OK) |
| `/data` decryption (FBE) | Works (tested without a lock screen; PIN and pattern not tested yet) |
| Backup (boot) | Works |
| Wipe cache | Works (alpha9; needs the `/cache` fix in `hdeath-ns.sh`) |
| Restore, Format Data, flash | Not tested |
| ADB | Works; MTP and sideload not tested |
| Audio | The sound card and DSP come up (alpha10: `hdeath-tee.sh` binds the vendor firmware into `/vendor/firmware`). **No sound yet**: playback stalls on the DSP side and AERA only ships the silent bridge |
| Reboot menu: Download, Fastbootd | Work (alpha11). Download opens Samsung Download mode (`patches/aera-reboot-download.patch`, applies to the AERA source). Fastbootd opens userspace fastboot |
| Mobile data | Not ported |
| GPU rendering | Not ported (the GPU is Samsung Xclipse, not Adreno) |
| Root manager | Disabled |

### Boot control service

AERA R1.0 stays on its splash screen until `android.hardware.boot.IBootControl/default`
exists. Nothing in the stock recovery ramdisk starts it, so this tree defines the
service `vendor.boot-default` in `init.recovery.s5e8845.rc`. Starting that binary
by hand on a running recovery released the splash. The init-started version has
not been boot-tested on its own yet.

### Known size limit

The recovery image has to fit 64 MiB together with Samsung's platform and dlkm
ramdisks, which together take about 17 MiB. All three ramdisk fragments must use
the same compression (lz4 legacy); mixing in gzip or zstd made the kernel fail
to unpack the recovery ramdisk and the device bootlooped. To fit, the recovery
ramdisk leaves out a number of non-essential tools (for example 7za, lpdump,
lpmake, mkfs.erofs and magiskboot) and the CJK font.

## Build

```sh
source build/envsetup.sh
lunch twrp_a55x-bp2a-eng
mka adbd vendorbootimage
```

The raw recovery fragment is in `out/target/product/a55x/`. Repacking it into
`vendor_boot` with the stock Samsung platform and dlkm fragments, and the AVB
footer, is not automated by this tree. Keep the stock vendor ramdisks in the
original order: platform, dlkm, recovery.

## Flashing

Samsung's bootloader has no hardware fastboot mode. Flash `vendor_boot` with Odin (AP slot,
tar containing `vendor_boot.img`), with `fastboot flash vendor_boot_a` from userspace fastbootd
(`adb reboot fastboot`; worked on a running recovery), or write it from a rooted system or from a
recovery. Keep a known-good `vendor_boot` image ready: a bad image bootloops until
it is restored with Odin.

## Proprietary files (not included)

The recovery needs binaries from the stock firmware `A556EXXSABYI4` that this
repository does not ship. `proprietary-files.txt` lists them with their target
paths. Extract them from your own matching firmware before building. Without
them the build or the TEE and decryption services will be missing.

`nuker.sh` is a third-party script (copyright Lyinceer, license unknown) and is
also left out. `BoardConfig.mk` keeps the LineageOS / Apache-2.0 header it started
with. A license for the files written for this tree has not been chosen yet.

## Credits

- AERA Recovery Project and its developers, for the recovery and the `aera-16.0` sources.
- TWRP, OrangeFox, LVGL and the Android Open Source Project, which AERA builds on.
- Samsung Open Source Release Center, for the vendor and kernel sources.
- The original TWRP device tree for the A55 that this tree grew out of.

## Gallery

All screenshots are from a real SM-A556E running alpha9. Network names are blacked out.

<table>
<tr><td align="center" width="33%"><img src="docs/screenshots/home.png" width="240"><br><sub><b>Home</b></sub></td><td align="center" width="33%"><img src="docs/screenshots/backup.png" width="240"><br><sub><b>Backup</b></sub></td><td align="center" width="33%"><img src="docs/screenshots/wipe.png" width="240"><br><sub><b>Wipe</b></sub></td></tr>
<tr><td align="center" width="33%"><img src="docs/screenshots/menu.png" width="240"><br><sub><b>Menu</b></sub></td><td align="center" width="33%"><img src="docs/screenshots/mounts.png" width="240"><br><sub><b>Mounts</b></sub></td><td align="center" width="33%"><img src="docs/screenshots/files.png" width="240"><br><sub><b>Files</b></sub></td></tr>
<tr><td align="center" width="33%"><img src="docs/screenshots/terminal.png" width="240"><br><sub><b>Terminal</b></sub></td><td align="center" width="33%"><img src="docs/screenshots/reboot.png" width="240"><br><sub><b>Reboot</b></sub></td><td align="center" width="33%"><img src="docs/screenshots/wifi.png" width="240"><br><sub><b>Wi-Fi (network names hidden)</b></sub></td></tr>
<tr><td align="center" width="33%"><img src="docs/screenshots/wifi-off.png" width="240"><br><sub><b>Wi-Fi off</b></sub></td><td align="center" width="33%"><img src="docs/screenshots/quick-settings.png" width="240"><br><sub><b>Quick settings: flashlight, PC connection</b></sub></td><td align="center" width="33%"><img src="docs/screenshots/doom.png" width="240"><br><sub><b>AERA Doom</b></sub></td></tr>
</table>

## Maintainer

Maintained by [simplehima](https://github.com/simplehima) (GitHub). The device tree sets
`AERA_MAINTAINER := simplehima` in `aera_a55x.mk`, which is the name AERA shows in the recovery (alpha11 and later; alpha8 to alpha10 still show the old name).

## Support

- Bug reports and questions: open an issue in this repository. Include the device (SM-A556E),
  the AERA version and channel (R1.0 Beta, unofficial), what you did, what you expected, and
  `/tmp/recovery.log` plus `adb logcat -d`. Remove passwords and tokens first.
- AERA project community (Telegram): https://t.me/aera_recovery_project, use the Device Requests topic.
- This is an unofficial community port. It is not an official AERA device and does not imply
  support from the AERA project.

## Releases

Pre-built images are on the Releases page of this repository. They are for `SM-A556E` /
`SM-A556B` only. A bad `vendor_boot` image bootloops until it is restored with Odin, so keep
your stock `vendor_boot` ready and flash with the phone in your hands.
