# À table

Mini-projet Flutter pour Android — sujet 37, **Menu QR et commande à table**.
Le client scanne le QR de sa table, choisit ses plats et envoie sa commande.
La cuisine voit les commandes et les fait passer de **Reçue** à **En préparation**,
puis **Prête** et **Servie**. Le client voit les changements dans « Mes commandes ».

## Aperçu en mode démo

| Carte de la table 3 | Commande en cuisine |
| --- | --- |
| <img src="screenshots/carte.png" width="215" alt="Carte de la table 3"> | <img src="screenshots/cuisine.png" width="215" alt="Commande de la table 3 en cuisine"> |

Captures de la version web en mode démo.

## Démarrer sans compte Firebase

Prérequis : Flutter stable (projet généré sous Flutter 3.50.1 / Dart 3.14),
Android SDK (Android Studio), et un appareil ou émulateur Android.

```sh
flutter pub get
flutter run
```

Dans l'application, toucher **Essayer la table 3**, ajouter un plat et envoyer
le panier. Passer à l'onglet **Cuisine** pour modifier le statut, puis retourner
dans **Mes commandes**. Le mode démo utilise la mémoire du téléphone pour la
session en cours. Il permet aussi de scanner un QR affiché sur un autre écran.

## Activer la synchronisation Firebase

1. Ouvrir le projet Firebase du binôme (en créer un si nécessaire), enregistrer l'application Android
   `ma.ac.ump.table_37` et créer la base Cloud Firestore en mode production.
2. Dans Authentication, activer **Anonyme** et **E-mail/Mot de passe**. Créer
   le compte de cuisine dans la console et copier son UID. Créer le document
   `kitchenStaff/<UID>` dans Firestore (par exemple avec `active: true`).
   L'existence de ce document accorde le rôle et sa suppression le retire.
3. Copier `.env.example` vers `.env` et renseigner
   les valeurs Android du projet. Dans `google-services.json`, elles sont
   `project_info.project_id`, `client[].client_info.mobilesdk_app_id`,
   `client[].api_key[].current_key` et `project_info.project_number`.
   Utiliser le client dont le package correspond à l'application.
4. Avec Firebase CLI, déployer les règles fournies sur votre projet.

   ```sh
   firebase login
   firebase deploy --only firestore:rules --project VOTRE_ID_PROJET
   flutter run --dart-define-from-file=.env
   ```

Connecter la cuisine sur un appareil et choisir **Commander à table** sur
l'autre. L'écran cuisine fournit les QR des tables 1 à 12. Pour fabriquer un
QR séparément, encoder le texte exact `table37:3` pour la table 3.
Le numéro contenu dans le code identifie la table et reste un code imprimable.

Les règles réservent les mises à jour de statut aux comptes cuisine autorisés.
Une session client anonyme lit uniquement ses commandes. Elle reste liée à
l'installation et à la session Firebase. Conserver la session client pour
retrouver les commandes après fermeture de l'application.

## Données Firestore

| Collection | Champs | Accès |
| --- | --- | --- |
| `orders` | `table` entier (1 à 12), `customerId` texte, `items` map identifiant de plat → quantité entière (1 à 20), `status` texte, `createdAt` horodatage serveur | Le client anonyme crée et lit ses commandes. Le personnel autorisé consulte la file et fait avancer le statut. |
| `kitchenStaff` | Identifiant du document égal à l’UID du compte cuisine | Le personnel connecté peut vérifier son propre document. Le binôme gère les autorisations dans la console Firebase. |

La carte et les numéros de table sont définis en Dart. Firestore partage les
commandes entre les téléphones, tandis que SQLite stocke les données sur un
seul appareil. Les commandes existantes conservent leur structure.

## Code et vérifications

- `lib/domain/` contient la carte, le modèle, les statuts et le contrat de stockage.
- `lib/data/` implémente Firestore et le stockage en mémoire de la démo.
- `lib/presentation/` regroupe la carte, le panier, le scanner et les écrans de suivi.
- Le panier utilise `Cart` (`ChangeNotifier`) avec Provider. Les commandes utilisent `StreamBuilder`.
- Le guide Firebase du cours sert de base pour l'authentification, les snapshots
  Firestore et les règles. Firestore permet à deux téléphones de partager les
  commandes, donc cette version persiste les commandes dans Firestore.

```sh
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release --dart-define-from-file=.env
```

Pour une distribution, configurer la signature de votre équipe.
Pour la validation du sujet sur appareils réels, scanner un QR valide puis un
QR sans rapport, envoyer une commande, suivre ses états sur deux téléphones,
et vérifier qu'un second client ne voit pas la commande du premier.

## Dépôt du sujet 37

Le dépôt du binôme doit inclure le code complet et être partagé avec l’enseignant.
Indiquer dans le rapport l’aide de ChatGPT et la contribution réelle de chaque membre.
Avant l’envoi, compléter les vérifications Android et Firebase sur deux appareils.

| Exigence | Écran ou fichier | Vérification |
| --- | --- | --- |
| Scan de table | Carte → Scanner le QR (`scan_page.dart`) | Test de validation du texte du QR. Scanner un QR valide et un QR inconnu sur Android, puis tester un refus caméra. |
| Commande | Carte → Voir le panier | Test du total, de la confirmation et de l’envoi en mode démo. Tester la conservation du panier après un refus Firestore. |
| Cuisine | Connexion → Cuisine (`orders_page.dart`) | Tester un compte autorisé et un compte sans document `kitchenStaff`. Vérifier un changement de statut sur deux appareils. |
| Suivi | Mes commandes (`orders_page.dart`) | Test des statuts en démo. Vérifier la synchronisation Firebase, la réouverture de l’app et l’isolation entre deux clients sur Android. |
| Code et historique | Dossiers `lib/` et dépôt du binôme | Confirmer les contributions et les 15 commits significatifs dans le dépôt partagé. |
| Dépôt final | README, APK, rapport, vidéo et support | Mettre à jour le rapport et les captures après le test réel, puis préparer le dépôt avant le 01/01/2027 à 00h00. |

Pour les tests sur appareils, relever le modèle, la version Android et le
résultat observé pour chaque scénario. Vérifier auprès du binôme les traces
des jalons J3, J4 et J5 avant de les mentionner dans le rapport.
