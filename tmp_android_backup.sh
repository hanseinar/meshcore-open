mkdir -p shots; : > flutter.log
adb shell settings put secure immersive_mode_confirmations confirmed
python3 android_backup_driver.py > driver.log 2>&1 &
driver=$!
timeout 900 flutter test integration_test/android_backup_test.dart -d emulator-5554 2>&1 | tee flutter.log
code=${PIPESTATUS[0]}
kill $driver 2>/dev/null
cat driver.log
echo "--- files"
adb shell ls -l /sdcard/Download
adb shell content query --uri content://media/external/file --projection _display_name:mime_type:relative_path --where "\"_display_name LIKE '%.json'\""
for f in $(adb shell ls /sdcard/Download | tr -d '\r' | grep json | tr ' ' '?'); do
  adb exec-out "cat /sdcard/Download/$f" > out.json
  python3 -c "import json;d=json.load(open('out.json'));print('valid JSON', '$f', d.get('format'), len(d.get('items',[])), 'items', d if len(str(d))<100 else '')" || code=1
done
exit $code
