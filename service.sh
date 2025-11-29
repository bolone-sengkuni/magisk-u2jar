#!/system/bin/sh

DEBUG=false
MODDIR=${0%/*}
MODULE_PROP="/data/adb/modules/magisk-u2jar/module.prop"
TMP_DIR="/data/local/tmp"


# Wait for boot completion
while [ "$(getprop sys.boot_completed)" != 1 ]; do
   sleep 1
done

# Additional stabilization delay
sleep 5


echo_status() {
  local msg="$*"
  echo "$msg"
  sed -i "s/^description=.*/description=[$msg]/" "$MODULE_PROP"
}


cek_server() {
  local port=9008
  netstat -an 2>/dev/null | grep -E "[:.]${port}"
}


start_server() {
  echo_status "INFO: Start server u2.jar ✅"
  CLASSPATH=$TMP_DIR/u2.jar app_process / com.wetest.uia2.Main > $TMP_DIR/u2.log 2>&1 &
}



if ! test -f "$TMP_DIR/u2.jar"; then
   echo_status "INFO: Copy file u2.jar to tmp dir ✅"
   cp -f "$MODDIR/files/u2.jar" "$TMP_DIR/u2.jar"
   sleep 2
   start_server
else
   start_server
fi


(
  while sleep 5; do
    if cek_server >/dev/null; then
      echo_status "INFO: Port 9008 LISTEN ✅"
    else
      echo_status "ERROR: Port 9008 NOT LISTEN ❌"
      start_server
    fi
  done
) &

