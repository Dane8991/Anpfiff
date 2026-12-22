# Release bauen

1. Keystore einmalig erzeugen (Passwörter selbst wählen und sicher aufbewahren – ohne den Key sind keine Updates möglich):

   ```
   keytool -genkeypair -v -keystore android/anpfiff-release.jks -alias anpfiff -keyalg RSA -keysize 2048 -validity 10000
   ```

2. `android/key.properties` anlegen (liegt in `.gitignore`, wird nie committet):

   ```
   storeFile=anpfiff-release.jks
   storePassword=<Passwort>
   keyAlias=anpfiff
   keyPassword=<Passwort>
   ```

3. Bauen:

   ```
   flutter build apk --release        # APK zum direkten Installieren
   flutter build appbundle --release  # AAB für den Play Store
   ```

Ohne `key.properties` wird mit dem Debug-Key signiert (reicht zum Testen mit `flutter run --release`).

Version: in `pubspec.yaml` unter `version: x.y.z+build` (build = Android-versionCode, bei jedem Store-Upload erhöhen).

Hinweis: Die Application-ID ist noch `com.example.score_app`. Für den Play Store sollte sie vorher geändert werden; eine neue ID installiert sich aber als separate App, die vorhandenen Daten (Kader, Spiele) gehen dabei nicht mit.
