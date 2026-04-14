# MediAI — Médecin IA

![MediAI Banner](assets/images/splash_logo.png)

MediAI est une application mobile de pré-diagnostic médical alimentée par l'intelligence artificielle (Claude API d'Anthropic). L'utilisateur décrit ses symptômes, et l'IA les analyse pour retourner une évaluation structurée incluant un niveau d'urgence, des causes possibles, et des recommandations.

> ⚠️ **Avertissement** : Cette application ne remplace en aucun cas l'avis d'un professionnel de la santé. En cas d'urgence, contactez immédiatement les secours.

## 📱 Fonctionnalités Principales

- **Évaluation des symptômes par l'IA** : Analyse instantanée des symptômes via l'API Claude 3.5 Sonnet.
- **Niveau d'Urgence** : Indication claire du niveau d'urgence (Faible, Modéré, Élevé).
- **Historique Local** : Sauvegarde hors-ligne sécurisée des consultations grâce à Drift (SQLite).
- **Multilingue** : Support complet du Français, de l'Anglais, et de l'Arabe (RTL).
- **Thème Personnalisable** : Prise en charge des thèmes Clair et Sombre.

## 🛠 Stack Technique

- **Framework** : Flutter 3.5+ (Dart avec Null Safety)
- **State Management** : `flutter_riverpod` (^2.5.0)
- **Navigation** : `go_router` (^13.0.0)
- **Base de Données Locale** : `drift` (^2.18.0) avec SQLite
- **Réseau / API** : `dio` (^5.4.0)
- **Variables d'environnement** : `flutter_dotenv` (^5.1.0)
- **Animations** : `lottie` (^3.1.0)

## 🏗 Architecture du Projet

L'application suit les principes de la **Clean Architecture** mixée avec l'approche "Feature-first" pour une meilleure scalabilité :

```
lib/
├── main.dart
├── app.dart
├── core/               # Configurations globales (Routeur, Thème, Exceptions, Utils)
├── features/           # Fonctionnalités cloisonnées (Splash, Home, Consultation, History, Profile)
├── shared/             # Code réutilisable par plusieurs features (Widgets, Providers utiles)
└── l10n/               # Fichiers de traduction (.arb)
```

## 🚀 Installation & Lancement

### Prérequis
- Flutter 3.5 ou supérieur
- Un appareil physique ou un émulateur iOS/Android
- Une clé API [Anthropic Claude](https://console.anthropic.com/)

### Étapes d'installation

1. **Cloner le repository** :
   ```bash
   git clone <repo_url>
   cd mediai
   ```

2. **Installer les dépendances** :
   ```bash
   flutter pub get
   ```

3. **Générer le code (Drift et Localizations)** :
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Configurer la clé API** :
   Créez un fichier `.env` à la racine du projet et ajoutez votre clé API Anthropic :
   ```env
   CLAUDE_API_KEY=votre_cle_api_ici
   ```

5. **Lancer l'application** :
   ```bash
   flutter run
   ```

## 🔑 Obtenir une clé API Anthropic

1. Rendez-vous sur la [Console Anthropic](https://console.anthropic.com/).
2. Créez un compte ou connectez-vous.
3. Allez dans la section `API Keys` et générez une nouvelle clé secrète.
4. Copiez cette clé et placez-la dans votre fichier `.env`.


<!-- Test Git -->
