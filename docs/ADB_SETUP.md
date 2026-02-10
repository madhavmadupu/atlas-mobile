# Android ADB Setup & Troubleshooting

If `adb devices` shows "no permissions" or an empty list, follow these steps:

## 1. Check USB Connection
Ensure your Android device is connected via USB and "USB debugging" is enabled in Developer Options.

## 2. Check Permissions (Linux)

If you see `no permissions` in `adb devices`:

1.  **Check your username**:
    ```bash
    whoami
    ```

2.  **Add user to plugdev group** (if applicable):
    ```bash
    sudo usermod -aG plugdev $USER
    ```

3.  **Create/Update Udev Rules**:
    Create a file `/etc/udev/rules.d/51-android.rules` with the following content (you need sudo):
    ```
    SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0666", GROUP="plugdev"
    ```
    *Note: Replace `18d1` with your device's vendor ID if different. You can find it using `lsusb`.*

4.  **Reload Udev Rules**:
    ```bash
    sudo udevadm control --reload-rules
    sudo udevadm trigger
    ```

5.  **Restart ADB Server**:
    ```bash
    adb kill-server
    adb start-server
    ```

6.  **Re-connect Device**:
    Unplug and plug your device back in. Check the prompt on your phone to "Allow USB debugging".

## 3. Verify
Run `adb devices` again. It should show `device`.

```bash
adb devices
# List of devices attached
# XXXXXXXXXXXXX   device
```
