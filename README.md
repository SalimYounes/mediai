# MediAI Pro — Votre Compagnon Santé Intelligent

![MediAI Banner](assets/images/splash_logo.png)

MediAI Pro est une application mobile de santé avancée qui utilise l'intelligence artificielle (Groq Llama 3.3) pour fournir des analyses de symptômes précises et des conseils médicaux personnalisés. L'utilisateur décrit ses maux, et l'IA génère un rapport structuré incluant l'urgence, les causes possibles et les recommandations.

> [!WARNING]
> **Avertissement** : Cette application est un outil de pré-diagnostic et ne remplace en aucun cas l'avis d'un professionnel de la santé. En cas d'urgence, contactez immédiatement le 15 ou le 112.

## 📱 Fonctionnalités Principales

- **Analyse de symptômes par l'IA** : Analyse instantanée via l'API Groq (Llama 3.3 70b).
- **Chatbot Dr. MediAI** : Discussion interactive pour poser vos questions de santé.
- **Score Santé Quotidien** : Suivi de vos habitudes (sommeil, stress, hydratation).
- **Rappels de Médicaments** : Notifications locales pour ne plus oublier vos traitements.
- **Historique Sécurisé** : Sauvegarde locale (Drift/SQLite) et Cloud (Firebase) de vos consultations.
- **Multilingue** : Support complet du Français, Anglais et Arabe.
- **Thème Premium** : Design moderne avec modes Clair et Sombre.

## 🛠 Stack Technique

- **Framework** : Flutter 3.5+
- **Gestion d'État** : `flutter_riverpod`
- **Navigation** : `go_router`
- **Base de Données Locale** : `drift` (SQLite)
- **Services Cloud** : `Firebase` (Auth, Firestore)
- **Réseau / API** : `http`
- **Inférence IA** : `Groq API` (Llama 3.3)
- **Animations** : `lottie`

## 🏗 Architecture

Le projet suit les principes de la **Clean Architecture** organisée par fonctionnalités (**Feature-first**) pour garantir une maintenance et une scalabilité optimales.

## 🚀 Installation & Lancement

### Prérequis
- Flutter SDK (version 3.38.4 ou supérieure)
- Un compte Firebase configuré
- Une clé API [Groq](https://console.groq.com/)

### Étapes d'installation

1. **Clonage du projet** :
   ```bash
   git clone https://github.com/SalimYounes/mediai
   cd mediai
   ```

2. **Installation des dépendances** :
   ```bash
   flutter pub get
   ```

3. **Configuration des secrets (Clés API)** :
   Afin de protéger vos clés, elles sont ignorées par Git. Vous devez les configurer manuellement :
   - Copiez `lib/core/config/api_keys.dart.example` vers `lib/core/config/api_keys.dart` et insérez votre clé Groq.
   - Placez votre fichier `google-services.json` (téléchargé depuis la console Firebase) dans `android/app/`. Utilisez `google-services.json.example` comme modèle si besoin.

4. **Génération de code** :
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

5. **Exécution** :
   ```bash
   flutter run
   ```

---
*Projet développé avec passion pour une santé plus accessible.*
