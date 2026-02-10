#!/bin/bash
# Install dependencies (assuming sudo access, otherwise user must install manually)
# sudo apt-get update && sudo apt-get install -y openjdk-17-jdk git wget unzipadb

# Setup Android SDK
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export ANDROID_HOME=$HOME/android-sdk

if [ ! -d "$ANDROID_HOME/cmdline-tools/latest" ]; then
    mkdir -p "$ANDROID_HOME/cmdline-tools"
    cd "$ANDROID_HOME"
    wget https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
    unzip -q commandlinetools-linux-*.zip -d cmdline-tools
    mv cmdline-tools/cmdline-tools cmdline-tools/latest
    rm commandlinetools-linux-*.zip
fi

export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$PATH
export PATH=$ANDROID_HOME/platform-tools:$PATH

# Install SDK Components
yes | sdkmanager --licenses
sdkmanager "platforms;android-34" "platform-tools" "build-tools;34.0.0" "ndk;25.0.8775105"

# Clone ExecuTorch Examples if not exists
if [ ! -d "executorch-examples" ]; then
    git clone https://github.com/meta-pytorch/executorch-examples.git
fi

# Configure local.properties
echo "sdk.dir=$ANDROID_HOME" > executorch-examples/llm/android/LlamaDemo/local.properties

# Build APK
cd executorch-examples/llm/android/LlamaDemo
chmod +x gradlew
./gradlew :app:assembleDebug
