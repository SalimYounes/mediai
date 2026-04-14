# Documentation Complète du Projet MediAI Pro

Cette documentation offre une explication détaillée et accessible du projet MediAI Pro, un assistant médical intelligent conçu avec Flutter.

---

## PARTIE 1 — VUE D'ENSEMBLE DU PROJET

**Qu'est-ce que MediAI Pro ?**
MediAI Pro est une application mobile de santé qui utilise l'intelligence artificielle (Grok-3 par x.ai) pour aider les utilisateurs à comprendre leurs symptômes. Elle ne remplace pas un médecin, mais sert d'outil de pré-diagnostic pour orienter l'utilisateur vers les bons spécialistes ou actions à entreprendre.

**Pour qui ?**
Elle s'adresse à toute personne souhaitant une première analyse rapide de ses symptômes, suivre sa santé au quotidien ou gérer ses rappels de médicaments.

**Problèmes résolus :**
- **Incertitude médicale** : Fournit une explication rapide sur des symptômes complexes.
- **Organisation** : Centralise l'historique médical et les rappels de soins.
- **Suivi** : Permet de suivre ses habitudes de vie (sommeil, stress, activité) via un score santé.

**Liste des fonctionnalités :**
- **Analyse de symptômes IA** : Un formulaire multi-étapes pour décrire ses maux et recevoir un diagnostic probabiliste.
- **Chatbot Dr. MediAI** : Une interface de discussion directe avec une IA pour poser des questions de santé.
- **Historique des consultations** : Sauvegarde locale et cloud de toutes les analyses passées.
- **Score Santé Quotidien** : Un tracker permettant d'évaluer sa forme physique et mentale chaque jour.
- **Rappels de médicaments** : Système de notifications locales pour ne plus oublier ses traitements.
- **Profil Médical** : Gestion sécurisée des données personnelles (poids, taille, allergies, maladies chroniques).
- **Contacts d'urgence** : Accès rapide aux numéros de secours et contact d'urgence personnel.

---

## PARTIE 2 — STRUCTURE DES DOSSIERS

Voici l'arborescence simplifiée du projet et le rôle de chaque dossier :

```text
lib/
├── core/                # Le cœur de l'application (configuration, thèmes, navigation)
│   ├── config/          # Fichier de configuration API et constantes globales
│   ├── constants/       # Valeurs fixes (clés API, chaînes de caractères répétées)
│   ├── database/        # Configuration de la base de données locale (Drift/SQLite)
│   ├── router/          # Logique de navigation (GoRouter)
│   ├── theme/           # Définitions des couleurs, polices et styles graphiques
│   └── utils/           # Outils partagés (formateurs de date, validateurs)
├── features/            # Les modules de l'application (un dossier par fonctionnalité)
│   ├── auth/            # Inscription et connexion via Firebase
│   ├── chat/            # Discussion IA (interface et logique)
│   ├── consultation/    # Diagnostic IA (formulaire, appel API, résultats)
│   ├── health_score/    # Suivi quotidien et calcul du score santé
│   ├── history/         # Liste des anciennes analyses
│   ├── profile/         # Gestion des données de l'utilisateur
│   ├── reminders/       # Gestion des médicaments et notifications
│   └── ...              # Autres fonctionnalités mineures (splash, onboarding)
├── shared/              # Éléments réutilisables par plusieurs fonctionnalités
│   ├── providers/       # États globaux (thème, langue)
│   └── widgets/         # Boutons, cartes et composants UI communs
├── main.dart            # Point d'entrée de l'application (initialisation)
└── app.dart             # Configuration principale de l'application (MaterialApp)
```

**Fichiers importants :**
- **main.dart** : Initialise Firebase et le système de notifications avant de lancer l'app.
- **app.dart** : Définit les thèmes, les langues supportées et branche le routeur.
- **pubspec.yaml** : Le "catalogue" du projet listant toutes les bibliothèques et images utilisées.

---

## PARTIE 3 — EXPLICATION DE L'ARCHITECTURE

Le projet utilise le modèle **Clean Architecture** (Architecture Propre) organisée par **Features**.

**C'est quoi la Clean Architecture ?**
C'est une façon d'organiser le code pour qu'il soit comme des briques de LEGO : chaque pièce a un rôle précis et on peut en changer une sans tout casser.

**Les trois couches utilisées :**
1.  **Data Layer (Données)** : S'occupe de chercher les informations (Appel API ou Base de données). *Exemple : `ai_service.dart`.*
2.  **Domain Layer (Domaine)** : Définit les règles et les objets. C'est le "cerveau" qui ne dépend d'aucune technologie. *Exemple : `diagnosis_result.dart`.*
3.  **Presentation Layer (Présentation)** : Ce que l'utilisateur voit (Écrans et Boutons). *Exemple : `result_screen.dart`.*  

**Exemple concret (Le flux d'une consultation) :**
- **UI** : L'utilisateur appuie sur "Analyser" dans `consultation_form_screen.dart`.
- **Logic** : Le `consultation_provider` récupère les données du formulaire.
- **Service** : L' `ai_service.dart` (Data) envoie les données à l'IA x.ai via Internet.
- **Model** : La réponse JSON de l'IA est transformée en un objet `DiagnosisResult` (Domain).
- **UI** : L'écran `result_screen.dart` (Presentation) affiche les conseils et les causes possibles à l'utilisateur.

---

## PARTIE 4 — GESTION D'ÉTAT (STATE MANAGEMENT)

Pour gérer la mémoire de l'application, nous utilisons **Riverpod**.

**Pourquoi Riverpod au lieu de setState ?**
- `setState` ne fonctionne que dans un seul écran.
- **Riverpod** permet de partager des informations (comme le profil utilisateur) entre TOUS les écrans de l'application facilement.

**Concepts clés :**
- **Provider** : Une boîte qui contient une donnée accessible partout.
- **StateNotifier / Notifier** : Une classe qui contient une donnée ET les fonctions pour la modifier.

**Providers principaux du projet :**
- `authStateProvider` : Contient l'utilisateur Firebase (connecté ou non). *Utilisé par : Router, Login, Profile.*
- `profileProvider` : Contient les informations médicales de l'utilisateur. *Utilisé par : Home, Profile, Consultation.*
- `consultationFormProvider` : Gère le passage d'une étape à l'autre dans le formulaire de diagnostic.
- `chatProvider` : Gère l'historique des messages du Dr. MediAI.
- `medicationsStreamProvider` : Écoute en temps réel les rappels stockés dans Firebase.

---

## PARTIE 5 — NAVIGATION

L'application utilise **GoRouter**, qui gère les déplacements entre écrans comme des adresses Web.

**Routes principales :**
- `/splash` : Premier écran de chargement.
- `/login` / `/signup` : Accès à l'application.
- `/home` : Le tableau de bord principal.
- `/consultation` : Début de l'analyse.
- `/analyzing` : Écran d'attente (chargement IA).
- `/result` : Affichage du diagnostic.
- `/reminders` : Gestion des médicaments.

**Le garde d'authentification (Auth Guard) :**
Au démarrage, l'application regarde si l'utilisateur est connecté via Firebase.
- Si **OUI** : Elle le redirige automatiquement vers `/home`.
- Si **NON** : Elle le bloque sur l'écran `/login`.

---

## PARTIE 6 — INTÉGRATION FIREBASE

**Authentification :**
- **Firebase Auth** gère la sécurité. Quand vous créez un compte, Firebase crypte votre mot de passe et vous donne un identifiant unique (UID).
- Le compte est créé avec `createUserWithEmailAndPassword`.

**Base de données Firestore (Cloud) :**
Nous utilisons Firestore pour synchroniser les données sur Internet :
- **Collection `users`** : Chaque document (nommé par l'UID) contient le profil (Nom, âge, sexe).
- **Sous-collection `reminders`** : Liste des médicaments de l'utilisateur.
- **Collection `health_scores`** : Historique des scores quotidiens.

**Structure Simplifiée :**
```text
[users] 
  └── [UID_123] 
        ├── name: "Jean"
        ├── [reminders] -> { medName: "Doliprane", time: "08:00" }
[health_scores]
  └── { userId: "UID_123", score: 85, date: "2026-04-10" }
```

---

## PARTIE 7 — INTÉGRATION DE L'IA

**L'appel API étape par étape :**
1.  **Prompt Building** : L'application prépare un texte (le "prompt") contenant vos symptômes et vos antécédents médicaux.
2.  **Requête POST** : Une requête HTTP "POST" envoie ce texte de manière sécurisée aux serveurs de x.ai.
3.  **Prompt Système** : On dit à l'IA : "Tu es un docteur bienveillant, réponds uniquement en JSON".
4.  **Réception** : L'IA renvoie un bloc de code (JSON).
5.  **Parsing** : L'app décode ce JSON pour remplir l'objet `DiagnosisResult` (Causes, Urgence, Conseils).

**Concepts techniques :**
- **429 Error** : Signifie "Trop de requêtes". L'application attend alors quelques secondes avant de réessayer automatiquement (**Retry Logic**).
- **JSON** : Format de texte structuré `{ "nom": "valeur" }` que l'app et l'IA utilisent pour se parler.

---

## PARTIE 8 — BASE DE DONNÉES LOCALE (DRIFT)

En plus de Firebase (Cloud), nous utilisons **Drift** (SQLite) pour stocker des données sur le téléphone.

**Pourquoi ?**
- Pour que l'application soit rapide même sans connexion.
- Pour stocker l'historique imposant des consultations sans saturer le forfait data.

**Tables Drift :**
- `ConsultationsTable` : Historique complet des diagnostics IA.
- `HealthTrackerTable` : Détails des habitudes quotidiennes (sommeil, eau, stress).
- `ChatMessagesTable` : Historique des discussions avec Dr. MediAI.

---

## PARTIE 9 — PACKAGES CLÉS EXPLIQUÉS

- **riverpod** : Le gestionnaire d'état qui fait circuler les données.
- **go_router** : Le guide qui gère les écrans et l'adresse URL.
- **drift** : Le classeur qui range les dossiers sur le téléphone (Base de données).
- **firebase_auth** : Le vigile qui gère les comptes et la sécurité.
- **cloud_firestore** : Le coffre-fort sur Internet (Base de données cloud).
- **http** : Le facteur qui envoie et reçoit les messages vers l'IA.
- **flutter_local_notifications** : La cloche qui sonne pour vos médicaments.
- **fl_chart** : L'artiste qui dessine les graphiques de votre santé.
- **shared_preferences** : Le petit post-it pour retenir si vous avez déjà vu l'introduction (Onboarding).
- **google_fonts** : Le typographe qui donne de belles polices d'écriture.

---

## PARTIE 10 — PARCOURS D'UNE FONCTIONNALITÉ (STORY)

**Histoire d'une consultation :**
1.  **Le Début** : Marie se sent mal, elle ouvre MediAI et clique sur "Consulter" (`HomeScreen`).
2.  **Le Formulaire** : Elle remplit ses symptômes via `ConsultationFormScreen`. Le `consultationFormProvider` retient tout ce qu'elle écrit.
3.  **L'Attente** : Elle clique sur "Analyser". L'app l'envoie sur `AnalyzingScreen`. Une belle animation Lottie tourne pendant que `AiMedicalService.analyze()` travaille en arrière-plan.
4.  **La Magie** : Le service envoie un message aux serveurs x.ai (Grok). L'IA analyse tout et répond : "Probabilité de grippe : 80%".
5.  **La Fin** : `AnalyzingScreen` reçoit ce résultat, le transforme en `DiagnosisResult` et l'envoie à `ResultScreen`. Marie voit ses conseils et le diagnostic s'afficher clairement.

---

## PARTIE 11 — CONCEPTS FLUTTER COURANTS

- **Stateless/StatefulWidget** : Un `Stateless` ne bouge jamais (image fixe). Un `Stateful` change d'apparence (un compteur qui monte).
- **async / await** : Utilisé pour dire : "Attends que le serveur réponde avant de continuer".
- **Future / Stream** : Un `Future` est un cadeau qui arrivera une seule fois. Un `Stream` est un robinet ouvert d'informations (comme un chat en temps réel).
- **Try / Catch** : Sert à dire : "Essaie de faire ça, et si ça plante (ex: pas d'internet), fais plutôt ceci pour ne pas faire bugger l'app".
- **JSON Parsing** : Transformer du texte informatique en liste ou en objet lisible par Flutter.

---

## PARTIE 12 — GLOSSAIRE

- **Widget** : Le composant de base de Flutter (un bouton, un texte, une image).
- **Provider** : Une source d'information partagée.
- **State** : La mémoire actuelle de l'application.
- **Route** : Le chemin vers un écran précis.
- **Collection** : Un dossier dans la base de données Firebase.
- **Document** : Une fiche dans un dossier Firebase.
- **API** : Un guichet automatique sur Internet pour demander des services (ex: l'IA).
- **JSON** : Le langage universel pour échanger des données.
- **UID** : L'identifiant unique d'un utilisateur.
- **Scaffold** : La structure de base d'une page (avec barre de titre et corps).
- **Context** : La position actuelle d'un élément dans l'arbre de l'application.

---
*Documentation générée pour MediAI Pro. Gardez ce fichier précieusement pour comprendre l'architecture du projet.*
