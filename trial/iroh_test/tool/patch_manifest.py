"""Adds the foreground service to the manifest `flutter create` made."""
import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()
permissions = [
    "INTERNET",
    "POST_NOTIFICATIONS",
    "FOREGROUND_SERVICE",
    "FOREGROUND_SERVICE_CONNECTED_DEVICE",
    "WAKE_LOCK",
    "CHANGE_NETWORK_STATE",
]
lines = "".join(
    f'    <uses-permission android:name="android.permission.{p}"/>\n'
    for p in permissions
)
service = """        <service
            android:name="com.pravera.flutter_foreground_task.service.ForegroundService"
            android:exported="false"
            android:foregroundServiceType="connectedDevice"
            android:stopWithTask="true" />
"""
assert text.count("    <application") == 1 and text.count("    </application>") == 1
text = text.replace("    <application", lines + "    <application")
text = text.replace("    </application>", service + "    </application>")
open(path, "w", encoding="utf-8").write(text)
