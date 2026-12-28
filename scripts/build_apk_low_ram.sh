#!/usr/bin/env bash
set -euo pipefail

# Script otimizado para PCs com 8 GB de RAM (sem Android Studio / sem emulador)
export FLUTTER_ROOT="/home/computer-development/development/flutter"
export ANDROID_HOME="/home/computer-development/Android/Sdk"
export PATH="$FLUTTER_ROOT/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

echo "1/5 -> A configurar Android SDK mínimo (API 35)..."
yes | sdkmanager --licenses >/dev/null || true
sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0"

echo "2/5 -> A gerar pasta android/ (se ainda não existir)..."
if [ ! -d "android" ]; then
  flutter create . --platforms=android --org com.atlasclinico
fi

echo "3/5 -> A aplicar limites de memória para 8 GB RAM em android/gradle.properties..."
cat > android/gradle.properties << 'PROPS'
org.gradle.jvmargs=-Xmx1536m -XX:MaxMetaspaceSize=512m -XX:+HeapDumpOnOutOfMemoryError
org.gradle.daemon=false
org.gradle.parallel=false
org.gradle.workers.max=2
android.useAndroidX=true
android.enableJetifier=false
PROPS

echo "4/5 -> A instalar dependências Dart..."
flutter pub get

echo "5/5 -> A compilar APK Release (arm64-v8a)..."
flutter build apk --release --target-platform android-arm64

echo "APK gerado em: build/app/outputs/flutter-apk/app-release.apk"
