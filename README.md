# Haraka Move

Application mobile (Flutter) pour gérer un déménagement de bout en bout : inventaire (cartons + objets), logistique (camions proches), réservations/missions, notifications et pages utilitaires.

Le projet inclut aussi un **backend Symfony** (`backend/`) pour l’API et un **panel admin** (CRUD) connecté à une base **MySQL**.

## Fonctionnalités (MVP)

- **Dashboard** (Accueil) : actions rapides, accès logistique, historique.
- **Logistique** : carte + camions, bottom sheet de détails camion, création réservation.
- **Réservations** : liste + détails + annulation.
- **Inventaire** : cartons (QR), objets, photos, dictée, liste/checklist.
- **Notifications** : page inbox.
- **Paramètres** : pages et écrans MVP (certaines fonctionnalités ouvrent une page “À venir”).

## Structure du repository

- `lib/` : application Flutter
- `backend/` : Symfony (API + Admin)
- `android/`, `ios/`, `windows/`, `macos/`, `linux/`, `web/` : plateformes Flutter

## Prérequis

### Mobile (Flutter)

- Flutter (stable)
- Android SDK (pour Android)
- Un téléphone Android (USB debugging activé) ou un émulateur

### Backend (Symfony)

- PHP **8.2+**
- Composer
- MySQL (ou MariaDB)

## Installation (Flutter)

Depuis la racine du repo :

```bash
flutter pub get
flutter analyze
```

### Lancer en debug

```bash
flutter run
```

### Builder en APK release

```bash
flutter build apk --release
```

### Installer sur un téléphone Android connecté

1. Vérifier que l’appareil est détecté :

```bash
flutter devices
```

2. Installer :

```bash
flutter install --release
```

## Installation (Backend Symfony + MySQL)

Le backend se trouve dans `backend/`.

### 1) Créer la base MySQL

Créer une base de données (exemple) :

```sql
CREATE DATABASE haraka_move CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### 2) Configurer la connexion DB

Éditer `backend/.env` (ou mieux : `backend/.env.local`) et renseigner `DATABASE_URL`.

Exemple :

```dotenv
DATABASE_URL="mysql://USER:PASSWORD@127.0.0.1:3306/haraka_move?serverVersion=8.0.32&charset=utf8mb4"
```

### 3) Installer les dépendances

Dans `backend/` :

```bash
composer install
```

### 4) Migrations

Après création des entités :

```bash
php bin/console doctrine:migrations:diff
php bin/console doctrine:migrations:migrate
```

### 5) Lancer le serveur Symfony

Sans Symfony CLI, tu peux lancer le serveur PHP built-in :

```bash
php -S 127.0.0.1:8000 -t public
```

L’API sera disponible sur :

- `http://127.0.0.1:8000/`

## Admin (EasyAdmin)

Le panel admin (EasyAdmin) permet de gérer :

- Camions
- Réservations
- Notifications
- Inventaire (cartons / objets)
- Utilisateurs

L’URL exacte dépend de la configuration Symfony (routes du dashboard admin).

## API

L’API Symfony expose des endpoints JSON (API Platform) pour :

- Camions
- Réservations
- Notifications
- Cartons / Objets

## Configuration Flutter ↔ API

Quand l’API est en place, l’app Flutter doit pointer vers le backend via une `baseUrl` (ex : `http://10.0.2.2:8000` sur émulateur Android, ou l’IP LAN de la machine sur un téléphone).

Notes :

- Sur un **téléphone** : `http://127.0.0.1:8000` ne marche pas, il faut l’IP du PC.
- Sur un **émulateur** : `10.0.2.2` pointe vers la machine hôte.

## Commandes utiles

### Flutter

```bash
flutter analyze
flutter test
flutter build apk --release
```

### Symfony

```bash
php bin/console
php bin/console doctrine:database:create
php bin/console make:entity
php bin/console doctrine:migrations:diff
php bin/console doctrine:migrations:migrate
```

## Licence

Projet privé (à adapter). 
