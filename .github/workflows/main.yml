name: APK Derle

on:
  push:
    branches: [ main ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Kodlari cek
        uses: actions/checkout@v4

      - name: Zip dosyasini ac ve main.dart ekle
        id: detect
        run: |
          mkdir -p project
          unzip -q *.zip -d project
          PUBSPEC=$(find project -name "pubspec.yaml" | head -n 1)
          DIR=$(dirname "$PUBSPEC")
          mkdir -p "$DIR/lib"
          cp lib/main.dart "$DIR/lib/main.dart"
          echo "dir=$DIR" >> $GITHUB_OUTPUT

      - name: Java 17 Kur
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'

      - name: Flutter Kur
        uses: subosito/flutter-action@v2
        with:
          channel: 'stable'

      - name: Android Olustur ve APK Derle
        working-directory: ${{ steps.detect.outputs.dir }}
        run: |
          if [ ! -d "android" ]; then
            flutter create --platforms=android .
          fi
          flutter pub get
          flutter build apk --release

      - name: APK Dosyasini Kaydet
        uses: actions/upload-artifact@v4
        with:
          name: Bilsem-APK
          path: |
            project/**/*.apk
