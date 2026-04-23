# Documentation Complète — MediAI Pro (Guide Technique Pédagogique)

Bienvenue dans la documentation complète de **MediAI Pro**. Ce document a été conçu pour expliquer en détail, mais avec des mots simples, comment fonctionne l'application, ce que contient chaque fichier et comment les données circulent.

---

## PARTIE 1 — EXPLICATION DE CHAQUE FICHIER (GROUPE 1)

Dans cette section, nous explorons les fichiers "moteurs" de l'application : ceux qui la lancent, ceux qui gèrent les données de base et ceux qui s'occupent de la sécurité (Authentification).

### 📁 Racine du Projet (`lib/`)

#### 📄 [main.dart](file:///c:/Users/MSI/Desktop/mediai/lib/main.dart)
*   **Rôle** : C'est le point de départ absolu. Comme la clé que l'on tourne dans une voiture.
*   **Ce qu'il fait** : 
    1. Initialise **Firebase** (le moteur cloud).
    2. S'assure que les widgets sont prêts avant de lancer l'app.
    3. Enveloppe toute l'application dans un `ProviderScope` (ce qui permet à **Riverpod** de gérer l'état partout).
*   **Variable clé** : `WidgetsFlutterBinding.ensureInitialized()` permet de préparer le terrain avant de charger le reste.

#### 📄 [app.dart](file:///c:/Users/MSI/Desktop/mediai/lib/app.dart)
*   **Rôle** : C'est la structure principale de l'application (le squelette).
*   **Ce qu'il contient** : 
    1. La configuration de **GoRouter** pour savoir quelle page afficher.
    2. Le thème visuel (Clair/Sombre).
    3. Les réglages de langue et de région.
*   **Important** : Il écoute les changements d'utilisateur (connexion/déconnexion) pour rediriger automatiquement vers la bonne page.

---

### 📁 Cœur de l'App (`lib/core/`)

#### 📄 [app_config.dart](file:///c:/Users/MSI/Desktop/mediai/lib/core/config/app_config.dart)
*   **Rôle** : Le coffre-fort des réglages.
*   **Contenu** : On y trouve l'URL de l'API (Groq/x.ai) et la clé secrète. Il permet de changer de modèle d'IA (ex: `grok-2` vers `grok-3`) en un seul endroit.

#### 📄 [app_database.dart](file:///c:/Users/MSI/Desktop/mediai/lib/core/database/app_database.dart)
*   **Rôle** : La mémoire locale (mémoire vive/disque dur du téléphone).
*   **Technologie** : Utilise **Drift (SQLite)**. 
*   **Pourquoi ?** : Pour sauvegarder des données même quand il n'y a pas internet. Il définit des tables (comme des feuilles Excel) pour les utilisateurs et les paramètres.

#### 📄 [app_router.dart](file:///c:/Users/MSI/Desktop/mediai/lib/core/router/app_router.dart)
*   **Rôle** : Le GPS de l'application. 
*   **Fonctionnement** : Il définit toutes les "routes" (chemins) vers les écrans (Home, Chat, Login). 
*   **Sécurité** : Il contient un `redirect`. Si un utilisateur essaie d'aller sur l'accueil sans être connecté, il est renvoyé vers la page de Login.

#### 📄 [app_theme.dart](file:///c:/Users/MSI/Desktop/mediai/lib/core/theme/app_theme.dart) & [app_colors.dart](file:///c:/Users/MSI/Desktop/mediai/lib/core/theme/app_colors.dart)
*   **Rôle** : Les stylistes.
*   **Détails** : `app_colors.dart` définit les codes de couleurs (le bleu MediAI, les dégradés premium). `app_theme.dart` applique ces couleurs aux boutons, textes et cartes pour que tout soit joli et uniforme.

---

### 📁 Authentification (`lib/features/auth/`)

#### 📄 [auth_provider.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/auth/providers/auth_provider.dart)
*   **Rôle** : Le gardien de la session.
*   **Ce qu'il fait** : Il surveille si un utilisateur est actuellement loggé ou non via **Firebase Auth**. 
*   **Méthodes importantes** : 
    - `signIn()` : Vérifie l'email/mot de passe.
    - `signUp()` : Crée un nouveau compte.
    - `signOut()` : Déconnecte proprement l'utilisateur et vide la mémoire locale.

#### 📄 [login_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/auth/presentation/login_screen.dart) & [signup_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/auth/presentation/signup_screen.dart)
*   **Rôle** : Les formulaires d'entrée.
*   **Logique** : Ils récupèrent ce que l'utilisateur tape, vérifient que l'email est valide, et appellent le `auth_provider` pour effectuer l'action. Ils affichent aussi des messages d'erreur si le mot de passe est faux.

---

---

### 📁 Consultation Médicale IA (`lib/features/consultation/`)

#### 📄 [ai_service.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/consultation/data/ai_service.dart)
*   **Rôle** : Le traducteur et le cerveau médical.
*   **Ce qu'il fait** : Il prend les symptômes saisis par l'utilisateur et les envoie à l'IA (Grok/x.ai) avec des instructions très précises pour obtenir un diagnostic structuré.
*   **Important** : C'est ici qu'on définit le "Prompt" (les consignes données à l'IA) pour qu'elle réponde toujours de la même manière (Urgence, Causes possibles, Recommandations).

#### 📄 [consultation_provider.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/consultation/providers/consultation_provider.dart)
*   **Rôle** : Le coordinateur du formulaire.
*   **Détails** : Il garde en mémoire ce que l'utilisateur remplit à chaque étape (nom, âge, symptômes, antécédents). C'est lui qui "porte" les données du début à la fin du tunnel de consultation.

#### 📄 [consultation_form_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/consultation/presentation/consultation_form_screen.dart)
*   **Rôle** : L'interface de saisie. 
*   **Visualisation** : Un formulaire multi-étapes avec des animations fluides. Il permet de sélectionner des symptômes via des "chips" (petites bulles) et de décrire son état.

#### 📄 [analyzing_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/consultation/presentation/analyzing_screen.dart) & [result_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/consultation/presentation/result_screen.dart)
*   **Analyzizg** : Un écran "d'attente premium" qui montre que l'IA réfléchit.
*   **Result** : Affiche le verdict final. Il utilise des couleurs (Vert/Orange/Rouge) pour indiquer le niveau d'urgence.

---

### 📁 Dr. MediAI — ChatBot (`lib/features/chat/`)

#### 📄 [chat_service.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/chat/data/chat_service.dart)
*   **Rôle** : Gérer la conversation continue.
*   **Logique** : Contrairement au diagnostic, ici l'IA garde un historique des messages pour pouvoir répondre intelligemment au contexte.

#### 📄 [chat_provider.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/chat/providers/chat_provider.dart)
*   **Rôle** : Gérer l'affichage des messages en temps réel.
*   **Point fort** : Il enregistre chaque message dans **Firestore** pour que vous puissiez retrouver votre conversation plus tard.

#### 📄 [chat_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/chat/presentation/chat_screen.dart)
*   **Rôle** : La fenêtre de discussion.
*   **Détails** : Elle ressemble à WhatsApp avec des bulles de message, un indicateur quand l'IA "est en train d'écrire" et un bouton pour effacer l'historique.

---

---

### 📁 Score Santé (`lib/features/health_score/`)

#### 📄 [health_score_provider.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/health_score/providers/health_score_provider.dart) & [health_score_repository.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/health_score/data/health_score_repository.dart)
*   **Rôle** : Calculer et stocker votre forme du jour.
*   **Fonctionnement** : Il pose 4 questions (sommeil, activité, alimentation, stress) et donne une note sur 100. Les données sont ensuite envoyées dans **Firestore** pour créer un graphique hebdomadaire.

#### 📄 [health_score_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/health_score/presentation/health_score_screen.dart)
*   **Rôle** : Affichage visuel du score.
*   **Visualisation** : Utilise une jauge circulaire animée et un graphique (`fl_chart`) pour montrer l'évolution de votre santé sur 7 jours.

---

### 📁 Rappels Médicaments (`lib/features/reminders/`)

#### 📄 [medication_repository.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/reminders/data/medication_repository.dart)
*   **Rôle** : Gérer la liste de vos médicaments.
*   **Action** : Sauvegarde dans le cloud pour que vos rappels soient synchronisés même si vous changez de téléphone.

#### 📄 [notification_service.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/reminders/services/notification_service.dart)
*   **Rôle** : Faire sonner votre téléphone.
*   **Technique** : Utilise les "Local Notifications" pour afficher une alerte sur l'écran de verrouillage à l'heure précise, même si l'app est fermée.

---

### 📁 Suivi Poids & IMC (`lib/features/weight/`)

#### 📄 [weight_service.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/weight/data/weight_service.dart) & [weight_ai_service.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/weight/data/weight_ai_service.dart)
*   **Rôle** : Gérer l'historique de votre poids et l'analyse intelligente.
*   **Action** : Sauvegarde de manière synchronisée vos entrées dans Firestore et communique avec l'IA Groq pour fournir des conseils nutritionnels personnalisés.

#### 📄 [weight_provider.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/weight/providers/weight_provider.dart)
*   **Rôle** : Le coordinateur des données pondérales.
*   **Détails** : Gère la synchronisation bidirectionnelle (si vous changez votre poids ici, le profil se met à jour, et vice versa). Il s'occupe également du calcul en direct de l'IMC et du déclenchement des confettis quand vous franchissez un palier !

#### 📄 [weight_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/weight/presentation/weight_screen.dart) & Onglets
*   **Rôle** : Moniteur de suivi interactif.
*   **Visuel** : Utilise 3 onglets fluides. On y trouve un carrousel 3D dynamique pour le poids, une jauge colorée d'IMC en temps réel, et un graphique d'évolution (`fl_chart`) qui compare votre progression avec votre ligne d'objectif fixée.

---

### 📁 Profil & Historique (`lib/features/profile/` & `lib/features/history/`)

#### 📄 [profile_provider.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/profile/providers/profile_provider.dart)
*   **Rôle** : Votre fiche médicale.
*   **Détails** : Stocke votre nom, âge, groupe sanguin et surtout vos contacts d'urgence. Calcul aussi automatiquement votre IMC.

#### 📄 [history_screen.dart](file:///c:/Users/MSI/Desktop/mediai/lib/features/history/presentation/history_screen.dart)
*   **Rôle** : Vos archives.
*   **Détails** : Liste toutes vos consultations passées. Vous pouvez filtrer par niveau d'urgence ou rechercher un symptôme précis.

---

### 📁 Widgets Partagés (`lib/shared/widgets/`)

#### 📄 [glass_card.dart](file:///c:/Users/MSI/Desktop/mediai/lib/shared/widgets/glass_card.dart) & [premium_card.dart](file:///c:/Users/MSI/Desktop/mediai/lib/shared/widgets/premium_card.dart)
*   **Rôle** : Le design "Glassmorphism".
*   **Visualisation** : Ce sont les briques de base de l'app. Elles donnent cet effet de "verre dépoli" transparent et moderne que l'on voit partout.

#### 📄 [primary_gradient_button.dart](file:///c:/Users/MSI/Desktop/mediai/lib/shared/widgets/primary_gradient_button.dart)
*   **Rôle** : Le bouton principal.
*   **Détails** : Un bouton au dégradé bleu/cyan avec une ombre douce, utilisé pour toutes les actions importantes.

---

## PARTIE 2 — LES PROVIDERS EN DÉTAIL (L'ÉTAT)

L'application utilise **Riverpod**. Imaginez que chaque "Provider" est une station de radio :
- Les **Services** diffusent des données.
- Les **Écrans** écoutent ces données et se mettent à jour dès que la musique (la donnée) change.

**Liste des stations principales :**
1.  `authStateProvider` : Diffuse l'état "Connecté" ou "Déconnecté".
2.  `consultationFormProvider` : Diffuse les champs que vous êtes en train de remplir.
3.  `chatProvider` : Diffuse la liste des messages de la discussion.
4.  `userHealthScoresProvider` : Diffuse vos derniers scores pour le graphique.

---

---

## PARTIE 3 — DÉTAIL DES ÉCRANS (UI & INTERACTIONS)

1.  **Home Screen (Accueil)** :
    - **Quoi ?** Le tableau de bord principal.
    - **Widgets** : Utilise un `WaveHeader` (dégradé en forme de vague) et des `StatCards`.
    - **Actions** : Cliquer sur "Consulter" lance le tunnel d'IA. Cliquer sur "Score Santé" ouvre le bilan hebdomadaire.

2.  **Consultation tunnel** :
    - **Quoi ?** 4 étapes : Infos Persos -> Symptômes -> Contexte Médical -> Analyse.
    - **Logique** : Si vous quittez l'écran, les données restent grâce au `consultationFormProvider`.

3.  **Chat Screen** :
    - **Quoi ?** Une discussion en direct avec l'IA.
    - **Interaction** : Le bouton "Envoyer" ajoute instantanément votre message à la liste, puis affiche "Dr. MediAI est en train d'écrire..." pendant que l'IA réfléchit.

---

## PARTIE 4 — DÉTAIL DES APPELS API (IA GROQ)

L'application communique avec le modèle **Grok-3 (x.ai)** via **Groq**.

-   **URL** : `https://api.groq.com/openai/v1/chat/completions`
-   **En-têtes (Headers)** : Contient la clé API pour l'autorisation.
-   **Corps (Body)** : 
    - `model` : "grok-3-mini" (ou autre modèle configuré).
    - `messages` : L'historique des messages et les instructions système.
-   **Traitement** : Si l'API échoue (quota épuisé ou pas de réseau), l'application affiche un message clair via `AppErrorMessages`.

---

## PARTIE 5 — DÉTAIL DES BASES DE DONNÉES

MediAI utilise deux types de stockage :

1.  **Cloud (Cloud Firestore)** : 
    - **Cible** : Données qui doivent être synchronisées entre vos appareils.
    - **Structure** : 
        - `users/{uid}/consultations` : Tous vos diagnostics.
        - `users/{uid}/chats` : Historique de discussion.
        - `users/{uid}/reminders` : Rappels de médicaments.

2.  **Local (Drift / SQLite)** :
    - **Cible** : Réglages locaux et cache. 
    - **Structure** : Table `users` (stocke les préférences locales) et table `settings`.

---

---

## PARTIE 6 — FLUX DE NAVIGATION (GOROUTER)

La navigation est gérée par **GoRouter**. C'est comme un système d'aiguillage de train :
1.  **Splash** : On vérifie si vous êtes connecté.
2.  **Login/Signup** : Si vous n'avez pas de compte.
3.  **Home** : La gare centrale.
4.  **Consultation** : Un tunnel à sens unique (étapes 1 à 4).
5.  **History/Profile/Reminders** : Des embranchements depuis l'accueil.

*Astuce* : Si vous appuyez sur le bouton "Retour" pendant une consultation, l'app vous demande confirmation pour ne pas perdre vos données.

---

## PARTIE 7 — FLUX D'AUTHENTIFICATION (PAS À PAS)

Voici comment MediAI vous reconnaît :
1.  **Inscription** : Vous entrez email + mot de passe. Firebase crée un profil. L'app crée ensuite un dossier vide pour vous dans Firestore.
2.  **Connexion** : Firebase vérifie vos accès. Le `auth_provider` passe à l'état `authenticated`.
3.  **Persistance** : Si vous fermez l'app et la rouvrez, Firebase vous reconnaît automatiquement. Pas besoin de se reconnecter à chaque fois !

---

## PARTIE 8 — INJECTION DE DÉPENDANCES (RIVERPOD)

L'injection de dépendances, c'est comme fournir des outils à un ouvrier sans qu'il ait besoin de savoir où les acheter.
- **Exemple** : Quand un écran a besoin de l'IA, il demande le `aiServiceProvider`. 
- **Avantage** : Si demain on remplace Groq par un autre service, on n'a qu'à changer un seul fichier, pas tous les écrans.

---

## PARTIE 9 — GESTION DES ERREURS

L'application est robuste face aux imprévus :
- **Pas d'Internet** : Un message apparaît pour vous dire que la connexion est perdue.
- **Erreur API** : Si l'IA est surchargée, l'app vous propose de réessayer.
- **Formulaire incomplet** : Les boutons "Suivant" restent grisés tant que les champs obligatoires ne sont pas remplis.

---

## PARTIE 10 — SCHÉMAS DE FLUX DE DONNÉES (TEXTE)

**Exemple : Faire une consultation**
1.  **UI** : L'utilisateur tape ses symptômes.
2.  **Provider** : Stocke temporairement ces informations.
3.  **Service IA** : Envoie les symptômes à Groq.
4.  **Réponse IA** : Arrive sous forme de texte brut.
5.  **Domaine** : Transforme ce texte en un bel objet "Diagnostic".
6.  **Firestore** : Sauvegarde le diagnostic pour l'historique.
7.  **UI** : Affiche le résultat final.

---

## PARTIE 11 — CONCEPTS FLUTTER AVEC CODE RÉEL

-   **Widgets** : Tout ce que vous voyez est un widget (boutons, textes, cartes).
-   **State (État)** : C'est la mémoire de ce qui est affiché. Quand l'IA finit de répondre, l'état change et l'écran se "redessine" tout seul.
-   **Streams** : Utilisés pour l'historique et les messages. C'est comme un robinet ouvert : dès qu'une nouvelle donnée arrive dans le cloud, elle coule directement dans l'application.

---

## PARTIE 12 — FAQ POUR DÉBUTANTS (10 QUESTIONS)

1.  **C'est quoi Riverpod ?** C'est le chef d'orchestre qui gère les données de l'app.
2.  **Pourquoi utiliser Firebase ?** Pour que vos données soient en sécurité dans le cloud et accessibles partout.
3.  **Comment changer l'IA ?** Dans `app_config.dart`, changez simplement le modèle.
4.  **C'est quoi un Model ?** C'est un plan papier qui définit à quoi ressemble une donnée (ex: un utilisateur a un nom et un âge).
5.  **Pourquoi GoRouter ?** Pour gérer la navigation comme des liens web, c'est plus simple et plus propre.
6.  **C'est quoi Clean Architecture ?** C'est ranger ses vêtements par catégorie (Données, Logique, Visuel) pour s'y retrouver.
7.  **L'app fonctionne-t-elle sans internet ?** Pour l'IA, non. Pour vos rappels et réglages locaux, oui.
8.  **C'est quoi un "AsyncValue" ?** C'est une boîte qui contient soit une donnée, soit un chargement, soit une erreur.
9.  **Comment sont gérées les couleurs ?** Via `AppColors`, ce qui permet de changer tout le look de l'app en 2 minutes.
10. **Qui est Dr. MediAI ?** C'est notre agent intelligent qui utilise Grok-3 pour vous aider.

---
*Fin de la Documentation Complète — MediAI Pro*
