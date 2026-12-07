#!/bin/sh
set -eu
[ "$(id -u)" -eq 0 ] || { echo '需要 sudo 以设置一次性备用唤醒'; exit 1; }
[ "$(tr -d '\000' </proc/device-tree/model)" = "Oneplus Pad Pro" ]
bat=/sys/class/power_supply/qcom-battmgr-bat
usb=/sys/class/power_supply/qcom-battmgr-usb
[ "$(cat "$bat/status")" = Discharging ] && [ "$(cat "$usb/online")" = 0 ] &&
    [ "$(cat "$bat/capacity")" -ge 20 ] || { echo 'STOP: unplug the charger and ensure at least 20% battery'; exit 1; }
test -r /sys/power/suspend_stats/success
alarm=/sys/class/rtc/rtc0/wakealarm
test -z "$(cat "$alarm")" || { echo 'STOP: 已有定时唤醒，不覆盖'; exit 1; }
case "$(cat /sys/power/mem_sleep)" in *'[deep]'*) ;; *) echo 'STOP: 当前不是前置检查时的 deep 模式'; exit 1;; esac
powerkey=$(find /sys/devices/platform/soc@0/c400000.spmi -path '*:pwrkey/power/wakeup' -print -quit)
test -n "$powerkey" && grep -qx enabled "$powerkey"
grep -qx enabled /sys/class/rtc/rtc0/device/power/wakeup
prev=$(cat /sys/power/suspend_stats/success)
fail=$(cat /sys/power/suspend_stats/fail)
boot=$(cat /proc/sys/kernel/random/boot_id)
old=""
clear() { if [ -n "$old" ] && [ "$(cat "$alarm" 2>/dev/null)" = "$old" ]; then printf '0\n' > "$alarm"; fi; }
trap clear EXIT
rtcwake -d rtc0 -m no -u -s 45 >/dev/null
old=$(cat "$alarm")
test -n "$old" || { echo 'STOP: 备用唤醒没有设成功，未休眠'; exit 1; }
echo 'SUSPEND_START: 黑屏后约 10 秒短按电源键；未唤醒就等 45 秒的备用定时器。'
systemctl suspend
for n in $(seq 1 50); do
 now=$(cat /sys/power/suspend_stats/success)
 if [ "$now" -gt "$prev" ]; then
   [ "$(cat /proc/sys/kernel/random/boot_id)" = "$boot" ]
   echo "SUSPEND_RESUMED: success $prev -> $now, same boot"
   for j in $(seq 1 15); do
      nmcli -t -f TYPE,STATE device status | grep -qx 'wifi:connected' && { echo WIFI_RECONNECTED; break; }
      sleep 1
   done
   exit 0
 fi
 if [ "$(cat /sys/power/suspend_stats/fail)" -gt "$fail" ]; then
   grep -H . /sys/power/suspend_stats/last_failed_* || :
   echo 'SUSPEND_FAILED'; exit 1
 fi
 sleep 1
done
echo 'SUSPEND_NO_KERNEL_SUCCESS'
exit 1
