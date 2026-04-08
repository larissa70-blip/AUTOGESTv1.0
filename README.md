# AutoÉcole La Réussite — Interface Administrateur

Application web de gestion d'auto-école, **réservée aux administrateurs**.  
**Stack : React + Node.js/Express + MySQL**

---

## 🗂️ Structure du projet

```
autoecole_admin/
├── frontend/          ← Application React (déployée sur Vercel)
├── backend/           ← API Node.js/Express (déployée sur Render.com)
└── database/
    └── autoecole_db.sql  ← Script SQL complet
```

---

## 🖥️ DÉVELOPPEMENT LOCAL AVEC XAMPP (Windows)

### Étape 1 — Installer les outils requis

1. **XAMPP** → https://www.apachefriends.org/fr/index.html  
   (cocher Apache + MySQL lors de l'installation)

2. **Node.js** → https://nodejs.org (version 18 ou plus)

3. **Git** → https://git-scm.com (optionnel mais recommandé)

---

### Étape 2 — Démarrer XAMPP et créer la base de données

1. Ouvrir le **Panneau de contrôle XAMPP**
2. Cliquer **Start** sur **Apache** et **MySQL**
3. Ouvrir votre navigateur → http://localhost/phpmyadmin
4. Cliquer **Nouveau** → nommer la base `autoecole_db` → cliquer **Créer**
5. Cliquer sur `autoecole_db` → onglet **Importer**
6. Choisir le fichier `database/autoecole_db.sql` → cliquer **Exécuter**

✅ Les tables sont créées avec des données de test.

**Compte admin par défaut :**
| Email | Mot de passe |
|-------|-------------|
| admin@autoecole.cm | password123 |

---

### Étape 3 — Configurer et démarrer le backend

Ouvrir un terminal (CMD ou PowerShell) :

```bash
cd backend

# Copier le fichier de configuration
copy .env.example .env
```

Ouvrir le fichier `.env` avec le Bloc-notes et renseigner :

```
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=          ← laisser vide si pas de mot de passe XAMPP
DB_NAME=autoecole_db
JWT_SECRET=autoecole_admin_secret_2025_changez_ceci
PORT=5000
FRONTEND_URL=http://localhost:3000
```

```bash
# Installer les dépendances
npm install

# Démarrer le serveur
npm run dev
```

Le serveur tourne sur http://localhost:5000  
Tester : http://localhost:5000/api

---

### Étape 4 — Démarrer le frontend

Ouvrir un **second terminal** :

```bash
cd frontend

# Installer les dépendances
npm install

# Démarrer l'application
npm start
```

L'application s'ouvre automatiquement sur http://localhost:3000

---

## 🚀 DÉPLOIEMENT EN PRODUCTION (Vercel + Render + PlanetScale/FreeSQLDB)

### Option recommandée : Render.com (backend gratuit) + Vercel (frontend gratuit)

---

### Étape A — Base de données MySQL en ligne (gratuit)

**Option 1 : PlanetScale** (recommandé)
1. Créer un compte sur https://planetscale.com
2. Créer une base de données → copier les identifiants de connexion

**Option 2 : Railway.app**
1. Créer un compte sur https://railway.app
2. New Project → Add MySQL → copier les variables de connexion

**Option 3 : FreeSQLDatabase**
1. Aller sur https://www.freesqldatabase.com
2. Créer une base MySQL gratuite → noter host, user, password, dbname

Une fois la base créée, importer le fichier `database/autoecole_db.sql` via phpMyAdmin de votre hébergeur.

---

### Étape B — Déployer le backend sur Render.com

1. Créer un compte sur https://render.com
2. Mettre le dossier `backend/` sur GitHub (repo séparé ou sous-dossier)
3. Dans Render → **New Web Service** → connecter votre repo GitHub
4. Configurer :
   - **Build Command** : `npm install`
   - **Start Command** : `npm start`
   - **Runtime** : Node
5. Dans **Environment Variables**, ajouter :

| Variable | Valeur |
|----------|--------|
| `DB_HOST` | host de votre MySQL en ligne |
| `DB_PORT` | 3306 |
| `DB_USER` | user de votre MySQL |
| `DB_PASSWORD` | mot de passe MySQL |
| `DB_NAME` | autoecole_db |
| `JWT_SECRET` | une longue chaîne aléatoire secrète |
| `FRONTEND_URL` | https://votre-app.vercel.app |

6. Cliquer **Create Web Service**
7. Copier l'URL du backend, ex : `https://autoecole-admin.onrender.com`

---

### Étape C — Déployer le frontend sur Vercel

1. Créer un compte sur https://vercel.com
2. Mettre le dossier `frontend/` sur GitHub
3. Dans Vercel → **New Project** → importer le repo

4. **Modifier** le fichier `frontend/.env.production` :
```
REACT_APP_API_URL=https://votre-backend.onrender.com/api
```

5. Dans Vercel → **Environment Variables**, ajouter :
   - `REACT_APP_API_URL` = `https://votre-backend.onrender.com/api`

6. **Build Settings** :
   - Framework : Create React App
   - Build Command : `npm run build`
   - Output Directory : `build`

7. Cliquer **Deploy**

✅ Votre app sera accessible sur `https://votre-app.vercel.app`

---

## 📱 ACCÈS MOBILE (Android / iPhone)

L'application React est un **Progressive Web App (PWA)** automatiquement.  
Pour l'installer sur mobile :

**Android (Chrome) :**
1. Ouvrir l'URL Vercel dans Chrome
2. Menu (⋮) → **Ajouter à l'écran d'accueil**
3. L'app apparaît comme une vraie application

**iPhone (Safari) :**
1. Ouvrir l'URL Vercel dans Safari
2. Bouton partage (□↑) → **Sur l'écran d'accueil**
3. L'app apparaît comme une vraie application

---

## 🔐 Sécurité — Interface Admin uniquement

- ✅ Seuls les comptes avec `role = 'admin'` peuvent se connecter
- ✅ L'API vérifie le rôle admin sur chaque requête
- ✅ Les pages élève (Mon dossier, Mes cours) ont été supprimées
- ✅ Toutes les routes nécessitent un token JWT valide

---

## 📋 Routes API disponibles

```
POST   /api/auth/login          Connexion admin
POST   /api/auth/register       Créer un admin (admin requis)
GET    /api/auth/profil         Mon profil

GET    /api/eleves              Liste des élèves
POST   /api/eleves              Ajouter un élève
GET    /api/eleves/:id          Un élève
PUT    /api/eleves/:id          Modifier un élève
DELETE /api/eleves/:id          Supprimer un élève

GET    /api/paiements           Liste des paiements
POST   /api/paiements           Enregistrer un paiement
DELETE /api/paiements/:id       Supprimer un paiement

GET    /api/examens             Liste des examens
POST   /api/examens             Programmer un examen
PUT    /api/examens/:id         Mettre à jour résultat

GET    /api/planning            Planning
POST   /api/planning            Réserver un créneau
DELETE /api/planning/:id        Supprimer

GET    /api/moniteurs           Liste des moniteurs
POST   /api/moniteurs           Ajouter un moniteur
```

---

## ❓ Résolution de problèmes courants

**Le backend ne démarre pas :**
- Vérifier que MySQL est démarré dans XAMPP
- Vérifier les identifiants dans le fichier `.env`
- Vérifier que le port 5000 n'est pas occupé

**Erreur CORS sur Vercel :**
- Vérifier que `FRONTEND_URL` dans les variables Render correspond à votre URL Vercel exacte (sans slash final)

**MySQL XAMPP — mot de passe vide :**
- Par défaut XAMPP n'a pas de mot de passe MySQL
- Laisser `DB_PASSWORD=` vide dans le `.env`

---

*AutoÉcole La Réussite — Douala, Cameroun 🇨🇲*
