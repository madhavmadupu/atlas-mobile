#!/bin/bash
# Push model and tokenizer to Android device
# Usage: ./deploy_android.sh <path_to_model.pte> <path_to_tokenizer.json>

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <path_to_model.pte> <path_to_tokenizer.json>"
    exit 1
fi

MODEL_PATH=$1
TOKENIZER_PATH=$2

# Check for ADB device
if ! adb devices | grep -q "device$"; then
    echo "No Android device found. Please connect a device via USB or ADB WiFi."
    exit 1
fi

# Create directory on device
echo "Creating /data/local/tmp/llama directory on device..."
adb shell mkdir -p /data/local/tmp/llama
adb shell chmod 777 /data/local/tmp/llama

# Push files
echo "Pushing model ($MODEL_PATH)..."
adb push "$MODEL_PATH" /data/local/tmp/llama/
echo "Pushing tokenizer ($TOKENIZER_PATH)..."
adb push "$TOKENIZER_PATH" /data/local/tmp/llama/

echo "Files pushed successfully."
echo "Now open the LlamaDemo app on your phone:"
echo "1. Tap the gear icon (Settings)"
echo "2. Select Model -> navigate to /data/local/tmp/llama/ (if accessible) or just type path"
echo "Wait, typically you can't browse /data/local/tmp/llama directly from file picker easily on some phones without root."
echo "However, the app might be able to read it if you type the path or if it scans for models."
echo "Note: The LlamaDemo app checks specific directories. You might need to use 'adb shell' to verify file permissions."
