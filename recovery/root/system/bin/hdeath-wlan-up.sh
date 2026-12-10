#!/system/bin/sh
# H-Death Recovery: bring up the Samsung SLSI "Maxwell" WLBT Wi-Fi (scsc_wlan) for AERA.
# Started by init.recovery.wifi.rc when AERA sets sys.aera.wlan.up=1 (after decrypt).
# Needs: vendor mounted at /tmp/vndr (hdeath-tee.sh does that) for the firmware, and the two
# dlkm logical partitions for rfkill.ko / cfg80211.ko / scsc_wlan.ko (they are not in the ramdisk).
B=/system/bin/busybox
RP=/system/bin/resetprop
gp() { $RP "$1" 2>/dev/null; }
sp() { $RP "$1" "$2" >/dev/null 2>&1; }
LOG=/tmp/hdeath-wlan.log
exec >>$LOG 2>&1
echo "== hdeath-wlan-up start $($B date)"

# Already up (second Enable after Disable): nothing to do, and do not touch the link.
if [ -e /sys/class/net/wlan0 ] && [ "$(gp wifi.driver.ready)" = "true" ]; then
  echo "driver already ready"; exit 0
fi

SLOT=$(gp ro.boot.slot_suffix)
[ -z "$SLOT" ] && SLOT=_a

# 1. firmware: the driver loads wifi/mx140*.{bin,hcf} through the kernel firmware path /vendor/firmware
i=0
while [ ! -e /tmp/vndr/firmware/wifi/mx140.bin ] && [ $i -lt 30 ]; do $B sleep 1; i=$((i+1)); done
if [ ! -e /tmp/vndr/firmware/wifi/mx140.bin ]; then echo "no wifi firmware in /tmp/vndr"; exit 1; fi
if [ ! -e /vendor/firmware/wifi/mx140.bin ]; then
  $B mkdir -p /vendor/firmware/wifi
  $B mount --bind /tmp/vndr/firmware/wifi /vendor/firmware/wifi || { echo "firmware bind failed"; exit 1; }
fi

# 2. modules: read-only mounts of the stock dlkm partitions
$B mkdir -p /tmp/dlkm_sys /tmp/dlkm_ven
[ -f /tmp/dlkm_sys/lib/modules/rfkill.ko ] || $B mount -t erofs -o ro /dev/block/mapper/system_dlkm$SLOT /tmp/dlkm_sys || echo "system_dlkm mount failed"
[ -f /tmp/dlkm_ven/lib/modules/scsc_wlan.ko ] || $B mount -t erofs -o ro /dev/block/mapper/vendor_dlkm$SLOT /tmp/dlkm_ven || { echo "vendor_dlkm mount failed"; exit 1; }
load() { # $1 = module name (as in /sys/module), $2 = .ko path
  [ -d /sys/module/$1 ] && { echo "$1 already loaded"; return 0; }
  insmod "$2" && echo "loaded $1" || { echo "insmod $1 failed"; return 1; }
}
load rfkill   /tmp/dlkm_sys/lib/modules/rfkill.ko   || exit 1
load cfg80211 /tmp/dlkm_ven/lib/modules/cfg80211.ko || exit 1
load scsc_wlan /tmp/dlkm_ven/lib/modules/scsc_wlan.ko || exit 1

# 3. wait for the netdev
i=0
while [ ! -e /sys/class/net/wlan0 ] && [ $i -lt 20 ]; do $B sleep 1; i=$((i+1)); done
[ -e /sys/class/net/wlan0 ] || { echo "wlan0 did not appear"; exit 1; }

# 4. stable per-device MAC. Stock reads /efs/wifi/.mac.info through a '../..' firmware path that the
#    6.1.177 kernel refuses, so the driver would invent a new address every boot. Locally administered, unicast.
SER=$(gp ro.serialno); [ -z "$SER" ] && SER=$(gp ro.boot.serialno)
if [ -n "$SER" ]; then
  H=$(echo "hdeath-wlan-$SER" | $B md5sum | $B cut -c1-10)
  MAC=$(echo "$H" | $B sed 's/\(..\)\(..\)\(..\)\(..\)\(..\)/02:\1:\2:\3:\4:\5/')
  ip link set wlan0 down
  ip link set wlan0 address "$MAC" && echo "mac $MAC" || echo "set mac failed (driver keeps its own)"
fi

# 5. link up boots the WLBT firmware (about 2-5 s)
ip link set wlan0 up || { echo "ip link up failed"; exit 1; }
i=0
while ! $B grep -q 1 /sys/class/net/wlan0/flags 2>/dev/null && [ $i -lt 10 ]; do $B sleep 1; i=$((i+1)); done
echo "wlan0 up: $(ip -o link show wlan0 | $B cut -c1-120)"
sp wifi.driver.ready true
echo "== hdeath-wlan-up done $($B date)"
