#!/system/bin/sh
# Starts the FM controller. Must run as root.
am force-stop com.caf.fmradio >/dev/null 2>&1    # only one app can hold the FM chip
export BOOTCLASSPATH="$BOOTCLASSPATH:/system/framework/qcom.fmradio.jar"
export CLASSPATH="$1"
exec app_process /system/bin in.radio.FmHelper
