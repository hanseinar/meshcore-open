# TEMPORARY, not merged: presses the buttons in Android's save and open
# dialogs while integration_test/android_backup_test.dart runs.
import base64, re, subprocess, sys, time, xml.etree.ElementTree as ET

def adb(*a, binary=False):
    r = subprocess.run(["adb", *a], capture_output=True)
    return r.stdout if binary else r.stdout.decode("utf8", "replace")

def nodes():
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    try:
        return [n.attrib for n in ET.fromstring(adb("exec-out", "cat", "/sdcard/ui.xml")).iter("node")]
    except ET.ParseError:
        return []

def tap(n):
    x1, y1, x2, y2 = map(int, re.findall(r"\d+", n["bounds"]))
    adb("shell", "input", "tap", str((x1 + x2) // 2), str((y1 + y2) // 2))

shots = 0
def shot(name):
    global shots
    shots += 1
    open(f"shots/{shots:02d}-{name}.png", "wb").write(adb("exec-out", "screencap", "-p", binary=True))

def find(ns, **kw):
    for n in ns:
        if all(re.search(v, n.get(k.replace("_", "-"), ""), re.I) for k, v in kw.items()):
            return n

# The order in which the test opens the dialogs.
steps = ["save1", "save2", "cancel", "over1", "over2", "open"]
navigated = False
end = time.time() + 14 * 60
while steps and time.time() < end:
    state = steps[0]
    ns = nodes()
    allow = find(ns, resource_id=r"permission_allow(_foreground_only|_one_time)?_button")
    if allow:
        print("DRIVER permission", flush=True)
        tap(allow); time.sleep(1); continue
    picker = [n for n in ns if "documentsui" in n.get("package", "")]
    if not picker:
        time.sleep(0.5); continue
    print("DRIVER", state, [n["text"] or n["content-desc"] for n in picker if n["text"] or n["content-desc"]], flush=True)
    if state == "cancel" and find(picker, resource_id="android:id/title$", text="^overwrite.json$") or state == "cancel" and any(n["class"].endswith("EditText") and n["text"] == "overwrite.json" for n in picker):
        steps.pop(0); continue
    if state == "cancel":
        shot("cancel"); adb("shell", "input", "keyevent", "4"); time.sleep(3)
        if not any("documentsui" in n.get("package", "") for n in nodes()): steps.pop(0)
        continue
    if state == "open":
        f = find(picker, text=r"^meshcore-open_.*\.json$")
        if f:
            print("DRIVER open enabled:", f["enabled"], flush=True)
            shot("open"); tap(f); steps.pop(0); time.sleep(5); shot("opened")
        continue
    if state == "over2":
        ok = find(picker, resource_id=r"android:id/button1", text="^(ok|overwrite|replace|yes)$")
        if ok:
            shot("overwrite"); tap(ok); steps.pop(0); time.sleep(3); continue
    if state == "save2" and not navigated:
        # Through the device's own storage instead of the Downloads shortcut.
        device = [n for n in picker if re.search(r"^(android )?sdk|emulator|gphone|storage", n["text"], re.I)]
        if device:
            shot("roots"); tap(device[-1]); time.sleep(3)
            d = find(nodes(), text="^Download$")
            print("DRIVER folder Download found:", bool(d), flush=True)
            if d: tap(d); time.sleep(3)
            navigated = True
            continue
        roots = find(picker, content_desc="^show roots$")
        if roots: tap(roots); time.sleep(2); continue
    save = find(picker, resource_id=r"android:id/button1", text="^save$")
    if save and save["enabled"] == "true":
        shot(state); tap(save); time.sleep(4)
        if state != "over2":
            steps.pop(0); shot(state + "-after")
print("DRIVER left:", steps, flush=True)
