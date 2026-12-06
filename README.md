# ⭐ Les missions du champion

Application familiale de suivi des responsabilités quotidiennes de votre enfant :
une mission par jour, validée par l'enfant, **1 € gagné par semaine parfaite**,
et un objectif final : **débloquer le droit de jouer à la Switch** après un nombre
de semaines parfaites configurable.

Deux parents, deux téléphones Android, **les données sont synchronisées** via un
petit backend : chacun voit les mêmes missions, le même total d'euros et le même
avancement.

## Architecture

```
app-missions/
├── backend/     API Node.js + Express + SQLite (JWT, validation zod, rate-limit)
├── mobile/      App Flutter (Android) — un seul code pour les deux téléphones
└── index.html   Version web autonome (sans serveur, données locales)
```

### Modèle de données (backend)

- `families` : nom, prénom de l'enfant, objectif Switch (semaines), **code d'invitation**
- `users` : un compte par parent, rattaché à une famille (email + mot de passe hashé bcrypt)
- `weeks` : une ligne par famille et par semaine (lundi `YYYY-MM-DD`)
- `tasks` : 7 missions par semaine (index 0 = lundi … 6 = dimanche)
- `rewards` : grand livre des euros gagnés (1 € par semaine parfaite, immuable)
- `refresh_tokens` : rotation des jetons (un rejeu = révocation)

### Règles métier

- Les 7 missions cochées → **+1 €** attribué une seule fois (une mission décochée
  ensuite ne retire pas l'euro ; seul un reset parental explicite le fait).
- `semaines parfaites >= objectif` → **Switch débloquée**.
- Le lundi de la semaine courante est la clé de semaine ; navigation possible vers
  les semaines passées (lecture seule en pratique).

## Lancer le backend

```bash
cd backend
cp .env.example .env        # renseigner des secrets forts en production
npm install
npm start                   # http://localhost:3000
npm test                    # 34 tests de bout en bout
```

API principale :

| Méthode | Route | Description |
|---|---|---|
| POST | `/api/auth/register` | créer une famille (ou rejoindre via `inviteCode`) |
| POST | `/api/auth/login` | connexion → access + refresh tokens |
| POST | `/api/auth/refresh` | rotation du refresh token |
| GET | `/api/auth/me` | session courante |
| GET/PUT | `/api/family` | voir / modifier prénom + objectif Switch + code invitation |
| GET | `/api/weeks/:weekStart` | détail d'une semaine (7 missions) |
| PUT | `/api/weeks/:weekStart/tasks/:index` | cocher/décocher une mission |
| POST | `/api/weeks/:weekStart/reset` | remise à zéro de la semaine |
| GET | `/api/stats` | euros, semaines parfaites, Switch débloquée ou non |

## Compiler l'app Android (une seule fois, à partager)

Prérequis : [Flutter SDK](https://docs.flutter.dev/get-started/install) installé.

```bash
cd mobile
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=http://<IP_LAN_DU_PC>:3000
# l'APK est dans build/app/outputs/flutter-apk/app-release.apk
```

> `API_BASE_URL` doit être l'adresse **LAN** du serveur (ex. `http://192.168.1.20:3000`),
> identique sur les deux téléphones, qui doivent être sur le même Wi-Fi que le serveur.
> Par défaut (`http://10.0.2.2:3000`) ça pointe vers l'émulateur Android.

## Installer sur les deux téléphones

1. Transférer `app-release.apk` sur chaque téléphone (cloud, clé USB, mail…).
2. Sur chaque téléphone : autoriser « Installer des applications inconnues » pour le
   gestionnaire de fichiers, puis ouvrir l'APK.
3. Au premier lancement sur le téléphone n°1 : créer le compte famille → noter le
   **code d'invitation** (visible dans Réglages).
4. Sur le téléphone n°2 : « S'inscrire » avec ce code → les deux comptes sont dans
   la même famille et voient les mêmes données en temps réel.

## Version web hors ligne

`index.html` à la racine fonctionne sans serveur (données stockées localement dans
le navigateur) — pratique pour un test rapide sur tablette.

## Nom et icône de l'app sur l'écran d'accueil Android
Après `flutter create --platforms android .` :
1. Ouvre `mobile/android/app/src/main/AndroidManifest.xml` et remplace `android:label="missions_champion"` par `android:label="Mission Champion"`
2. Génère l'icône coupe 🏆 (déjà fournie dans `mobile/assets/app_icon.png`) :
   ```bash
   cd mobile
   dart run flutter_launcher_icons
   ```

## Nom et icône de l'app sur l'écran d'accueil Android
Après `flutter create --platforms android .` :
1. Ouvre `mobile/android/app/src/main/AndroidManifest.xml` et remplace `android:label="missions_champion"` par `android:label="Mission Champion"`
2. Génère l'icône coupe 🏆 (déjà fournie dans `mobile/assets/app_icon.png`) :
   ```bash
   cd mobile
   dart run flutter_launcher_icons
   ```


## Version connectée (synchro entre les 2 portables) — déploiement gratuit

Le backend se déploie en 1 clic sur **Render** (gratuit) grâce à `render.yaml` :

1. Sur https://render.com → New → Blueprint → connecte ton dépôt GitHub `App_Responsability`
2. Render détecte `render.yaml` → Deploy (Node + disque persistant 1 Go pour la base SQLite)
3. Récupère l'URL publique, ex. `https://mission-champion-api.onrender.com`

Puis rebuild l'APK connecté avec cette URL :
```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://mission-champion-api.onrender.com
```
→ installe cet APK sur les 2 portables : synchro en temps réel, n'importe où.
