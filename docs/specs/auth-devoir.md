# Spec — Authentification (Devoir)

| Champ | Valeur |
|---|---|
| ID | AUTH-DEV |
| Statut | Implémenté (code) — configuration Firebase à finaliser côté projet |
| Dépend de | Firebase project configuré (`flutterfire configure` / `google-services.json`) |

## 1. Objectif

Permettre à un utilisateur de créer un compte et de se connecter avec Firebase Authentication, avec un parcours propre (validation, erreurs lisibles, états de chargement).

## 2. Parcours

- **Inscription (`/signup`)** : Nom complet, E-mail, Mot de passe.
- **Connexion (`/login`)** : E-mail, Mot de passe.
- **Accueil (`/home`)** : écran protégé affichant le nom/e-mail de l’utilisateur connecté + déconnexion.

## 3. Critères d’acceptation

### Inscription
- [x] Formulaire avec 3 champs : Nom complet, E-mail, Mot de passe.
- [x] `Form` + `GlobalKey<FormState>`.
- [x] Chaque `TextFormField` a un `validator` et un `onSaved`.
- [x] Soumission : `validate()` → si valide `save()` → appel Firebase. Aucun appel réseau si invalide.
- [x] Création du compte via `FirebaseAuth.createUserWithEmailAndPassword`.
- [x] `displayName` enregistré via `updateDisplayName` puis `reload`.
- [x] Redirection vers `/home` après succès.

### Connexion
- [x] Formulaire E-mail + Mot de passe.
- [x] `Form` + `GlobalKey<FormState>`.
- [x] Chaque `TextFormField` a un `validator` et un `onSaved`.
- [x] Soumission : `validate()` → si valide `save()` → appel Firebase.
- [x] Connexion via `FirebaseAuth.signInWithEmailAndPassword`.
- [x] Redirection vers `/home` après succès.

### Validation
- [x] E-mail : non vide + format valide.
- [x] Mot de passe : non vide + minimum 6 caractères (cohérent avec Firebase).
- [x] Nom complet : non vide + minimum 2 caractères.
- [x] Messages d’erreur clairs sous les champs.

### Erreurs Firebase (FR)
- [x] `FirebaseAuthException` mappée en messages lisibles (email invalide, déjà utilisé, identifiants incorrects, réseau, trop de tentatives, etc.).
- [x] Aucune trace brute Firebase affichée à l’écran.

### États UI
- [x] Indicateur de chargement pendant l’appel.
- [x] Bouton désactivé pendant l’envoi (anti double soumission).
- [x] Message d’erreur visible en cas d’échec (SnackBar).

### Architecture
- [x] Clean + Cubit.
- [x] Couche domain obligatoire (`entities`, `repositories` abstraits, `usecases`).
- [x] Aucun appel `FirebaseAuth` depuis un widget.
- [x] Firebase uniquement dans `data/`.
- [x] DI via `get_it`, routing via `go_router` avec redirection selon l’état auth.

## 4. Fichiers principaux

- `lib/features/auth/domain/*` : `AppUser`, `AuthRepository`, use cases (`SignIn`, `SignUp`, `SignOut`, `WatchAuthState`, `GetCurrentUser`)
- `lib/features/auth/data/*` : `AppUserModel`, `AuthRepositoryImpl` (mapping erreurs Firebase FR)
- `lib/features/auth/presentation/cubit/*` : `LoginCubit/State`, `SignUpCubit/State`
- `lib/features/auth/presentation/pages/*` : `login_page.dart`, `sign_up_page.dart`
- `lib/core/di/injection.dart` : enregistrement des dépendances
- `lib/core/router/app_router.dart` : routes + garde auth
- `lib/main.dart` / `lib/app.dart` : init Firebase + app

## 5. Hors périmètre (respecté)

- Aucune écriture Firestore.
- Pas de stockage utilisateur supplémentaire.
- Pas de providers sociaux.
