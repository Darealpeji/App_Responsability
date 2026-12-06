# Mon Aventure

Application mobile enfant « Mon Aventure » — aventure fantastique, colorée et rassurante.
React Native + Expo, 100 % d'assets SVG originaux (aucun personnage, logo ou asset tiers).

## Installation et lancement

```bash
cd mon-aventure
npm install
npm start          # puis scanner le QR code avec Expo Go (Android/iOS)
# ou directement :
npm run android
npm run ios
npm run web
```

Prérequis : Node.js LTS et l'application **Expo Go** sur le téléphone.

## Vérification

```bash
npm run typecheck  # tsc --noEmit
```

## Structure

```
mon-aventure/
├── App.tsx                  Entrée (chargement des polices Fredoka/Nunito)
├── src/
│   ├── theme/               Couleurs, polices, espacements, rayons, ombres
│   ├── data/demo.ts         Données de démonstration (mondes, niveaux, récompenses)
│   ├── store/               Couche de persistance abstraite (ProgressRepository)
│   ├── components/          GameButton, GameCard, WorldCard, LevelNode, RewardBadge,
│   │   │                    ProgressBar, StarRating, StarBurst, BottomTabBar, AppHeader
│   │   ├── icons.tsx        Icônes SVG originales (étoile, trophée, coffre, …)
│   │   └── illustrations/   Logo, héros, compagnon, décors, mondes, avatars (SVG)
│   ├── screens/             Accueil, Mondes, Carte des niveaux, Niveau,
│   │                        Récompenses, Profil, Paramètres, Espace adulte
│   └── navigation/          React Navigation (onglets + pile)
└── assets/                  Icônes d'app générées (PNG)
```

## Écrans

1. **Accueil** — logo, décor de prairie avec château original, héros et compagnon, bouton « Jouer », accès « Mes succès » / « Paramètres », tuiles Cadeaux / Carte / Étoiles.
2. **Mondes** — Prairie des nuages, Canyon doré, Lagon magique (cartes illustrées, progression, verrouillage).
3. **Carte des niveaux** — chemin sinueux, pastilles verrouillé / disponible / terminé, étoiles sous chaque niveau.
4. **Niveau** — mini-défi « toucher les 3 étoiles », célébration, étoiles attribuées.
5. **Récompenses** — total d'étoiles, trophées/badges/objets obtenU / à découvrir, animation de célébration.
6. **Profil** — avatar personnalisable, nom, niveau et progression.
7. **Paramètres** — musique / effets sonores, espace adulte protégé par un calcul.

## Éléments fictifs ou à connecter

- **Sauvegarde** : `DemoProgressRepository` garde tout en mémoire. Remplacer par AsyncStorage ou un backend via l'interface `ProgressRepository` (`src/store/ProgressContext.tsx`).
- **Progression réelle** : les niveaux sont des mini-défis de démonstration.
- **Sons** : interrupteurs fonctionnels, mais aucun son n'est encore branché (prévu via `expo-av`).
- **Contrôle parental** : la porte est un calcul de démo, à remplacer par un code parent ou une authentification réelle.
- **Authentification / comptes** : non inclus.

## Accessibilité

- Cibles tactiles ≥ 48 dp, libellés textuels, états non transmis uniquement par la couleur
  (verrou = cadenas + « À découvrir »), animations courtes (150–300 ms) désactivées si
  la préférence système « réduire les animations » est active, zones de sécurité iOS/Android respectées.
