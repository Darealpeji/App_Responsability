# Mission Champion — APK autonome (hors ligne)

App 100 % locale embarquée via Capacitor : aucune serveur, aucune connexion requise.
Données stockées dans le téléphone (localStorage).

## Compiler l'APK (une fois, sur le PC avec Android Studio installé)

```bash
cd pwa-app
npm install
npx cap add android        # déjà fait, le dossier android/ est fourni
npx cap sync
cd android
# Windows : gradlew.bat assembleRelease   (Linux/Mac : ./gradlew assembleRelease)
gradlew.bat assembleRelease
```

Si `gradlew` ne trouve pas Java, pointe JAVA_HOME sur le JDK d'Android Studio :
```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
```

L'APK sort dans :
```
pwa-app/android/app/build/outputs/apk/release/app-release.apk
```

## Installer
Transfère `app-release.apk` sur chaque portable (USB, Drive, mail...) → ouvre-le → « Installer ».
L'icône 🏆 « Mission Champion » apparaît sur l'écran d'accueil. Fonctionne hors ligne.
