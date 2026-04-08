-- ============================================================
--  AutoÉcole La Réussite — Script SQL complet
--  Base de données : autoecole_db
--  Moteur         : MySQL 8+
-- ============================================================

CREATE DATABASE IF NOT EXISTS autoecole_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE autoecole_db;

-- ============================================================
--  TABLE : utilisateurs
--  Gère les comptes admin et élèves
-- ============================================================
CREATE TABLE IF NOT EXISTS utilisateurs (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  nom         VARCHAR(100) NOT NULL,
  prenom      VARCHAR(100) NOT NULL,
  email       VARCHAR(150) NOT NULL UNIQUE,
  mot_de_passe VARCHAR(255) NOT NULL,       -- hashé avec bcrypt
  role        ENUM('admin','eleve') NOT NULL DEFAULT 'eleve',
  actif       TINYINT(1) NOT NULL DEFAULT 1,
  cree_le     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
--  TABLE : moniteurs
-- ============================================================
CREATE TABLE IF NOT EXISTS moniteurs (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  nom             VARCHAR(100) NOT NULL,
  prenom          VARCHAR(100) NOT NULL,
  telephone       VARCHAR(20),
  permis          VARCHAR(50) DEFAULT 'B',
  disponible      TINYINT(1) NOT NULL DEFAULT 1,
  date_conge      DATE,
  cree_le         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
--  TABLE : eleves
-- ============================================================
CREATE TABLE IF NOT EXISTS eleves (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  utilisateur_id  INT UNIQUE,                -- lien vers le compte
  nom             VARCHAR(100) NOT NULL,
  prenom          VARCHAR(100) NOT NULL,
  telephone       VARCHAR(20),
  ville           VARCHAR(100),
  date_naissance  DATE,
  formation       ENUM('Permis B','Permis A','Code') NOT NULL DEFAULT 'Permis B',
  moniteur_id     INT,
  heures_faites   INT NOT NULL DEFAULT 0,
  heures_max      INT NOT NULL DEFAULT 20,
  statut          ENUM('Actif','En cours','Examen','Suspendu') NOT NULL DEFAULT 'Actif',
  date_inscription DATE NOT NULL DEFAULT (CURDATE()),
  cree_le         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE SET NULL,
  FOREIGN KEY (moniteur_id)    REFERENCES moniteurs(id)    ON DELETE SET NULL
);

-- ============================================================
--  TABLE : paiements
-- ============================================================
CREATE TABLE IF NOT EXISTS paiements (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  eleve_id    INT NOT NULL,
  montant     DECIMAL(10,2) NOT NULL,
  tranche     ENUM('1ere tranche','2eme tranche','Solde total','Autre') NOT NULL,
  mode        ENUM('Especes','MTN Money','Orange Money','Virement') NOT NULL DEFAULT 'Especes',
  statut      ENUM('Paye','Partiel','En retard') NOT NULL DEFAULT 'Paye',
  notes       TEXT,
  date_paiement DATE NOT NULL DEFAULT (CURDATE()),
  cree_le     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (eleve_id) REFERENCES eleves(id) ON DELETE CASCADE
);

-- ============================================================
--  TABLE : examens
-- ============================================================
CREATE TABLE IF NOT EXISTS examens (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  eleve_id    INT NOT NULL,
  moniteur_id INT,
  type        ENUM('Code','Conduite','Code blanc') NOT NULL,
  date_examen DATE NOT NULL,
  resultat    ENUM('En attente','Admis','Recale','Test interne') NOT NULL DEFAULT 'En attente',
  score       VARCHAR(20),
  notes       TEXT,
  cree_le     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (eleve_id)    REFERENCES eleves(id)    ON DELETE CASCADE,
  FOREIGN KEY (moniteur_id) REFERENCES moniteurs(id) ON DELETE SET NULL
);

-- ============================================================
--  TABLE : planning
-- ============================================================
CREATE TABLE IF NOT EXISTS planning (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  eleve_id    INT NOT NULL,
  moniteur_id INT NOT NULL,
  date_cours  DATE NOT NULL,
  heure_debut TIME NOT NULL,
  heure_fin   TIME NOT NULL,
  type_cours  VARCHAR(100) DEFAULT 'Conduite',
  vehicule    VARCHAR(100) DEFAULT 'Toyota Corolla',
  statut      ENUM('Confirme','Annule','En attente') NOT NULL DEFAULT 'Confirme',
  cree_le     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (eleve_id)    REFERENCES eleves(id)    ON DELETE CASCADE,
  FOREIGN KEY (moniteur_id) REFERENCES moniteurs(id) ON DELETE CASCADE
);

-- ============================================================
--  DONNÉES DE DÉMONSTRATION
-- ============================================================

-- Utilisateurs (mots de passe hashés avec bcrypt — "password123")
INSERT INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES
('Directeur',  'Admin',   'admin@autoecole.cm',   '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin'),
('Kamga',      'Rene',    'rene.kamga@email.cm',  '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'eleve'),
('Ndiaye',     'Fatou',   'fatou.ndiaye@email.cm','$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'eleve'),
('Mbarga',     'Sylvie',  'sylvie.mbarga@email.cm','$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'eleve');

-- Moniteurs
INSERT INTO moniteurs (nom, prenom, telephone, permis, disponible) VALUES
('Bello',  'Jean',  '+237 677 111 222', 'B, C', 1),
('Ateba',  'Paul',  '+237 655 333 444', 'B',    1),
('Ngono',  'Marie', '+237 699 555 666', 'B, A', 0);

-- Élèves
INSERT INTO eleves (utilisateur_id, nom, prenom, telephone, ville, formation, moniteur_id, heures_faites, heures_max, statut, date_inscription) VALUES
(2, 'Kamga',   'Rene',    '+237 677 123 456', 'Douala, Akwa',    'Permis B', 1, 18, 20, 'Actif',    '2025-01-15'),
(3, 'Ndiaye',  'Fatou',   '+237 655 234 567', 'Douala, Bonanjo', 'Permis B', 2, 12, 20, 'Actif',    '2025-01-20'),
(4, 'Mbarga',  'Sylvie',  '+237 699 345 678', 'Douala, Ndokoti', 'Permis A', 3,  4, 10, 'En cours', '2025-02-01'),
(NULL, 'Tabi', 'Charles', '+237 677 456 789', 'Douala, Bassa',   'Permis B', 1, 20, 20, 'Examen',   '2025-01-05'),
(NULL, 'Essomba','Brice', '+237 655 567 890', 'Douala, Logpom',  'Permis B', 2,  6, 20, 'Actif',    '2025-02-10'),
(NULL, 'Fouda','Lucie',   '+237 699 678 901', 'Douala, Makepe',  'Code',     NULL, 0,  0, 'Actif',    '2025-02-12');

-- Paiements
INSERT INTO paiements (eleve_id, montant, tranche, mode, statut, date_paiement) VALUES
(1, 150000, 'Solde total',   'Especes',     'Paye',      '2025-03-28'),
(2,  75000, '2eme tranche',  'MTN Money',   'Partiel',   CURDATE()),
(3,  50000, '1ere tranche',  'Orange Money','Partiel',   '2025-03-25'),
(4,  75000, '1ere tranche',  'Especes',     'Paye',      '2025-01-10'),
(5,  50000, '1ere tranche',  'MTN Money',   'Partiel',   '2025-02-15');

-- Examens
INSERT INTO examens (eleve_id, moniteur_id, type, date_examen, resultat, score) VALUES
(4, 1, 'Conduite',   '2025-04-05', 'En attente', NULL),
(6, NULL, 'Code',    '2025-04-07', 'En attente', NULL),
(1, 2, 'Conduite',   '2025-04-10', 'En attente', NULL),
(2, NULL, 'Code',    '2025-03-28', 'Admis',      '38/40'),
(5, NULL, 'Code blanc','2025-03-25','Recale',    '28/40');

-- Planning
INSERT INTO planning (eleve_id, moniteur_id, date_cours, heure_debut, heure_fin, type_cours, statut) VALUES
(1, 1, '2025-04-03', '08:00', '10:00', 'Conduite en ville',  'Confirme'),
(1, 1, '2025-04-05', '10:00', '12:00', 'Manoeuvres',         'Confirme'),
(2, 2, '2025-04-03', '14:00', '16:00', 'Conduite en ville',  'Confirme'),
(3, 3, '2025-04-04', '08:00', '09:00', 'Conduite moto',      'Confirme'),
(5, 2, '2025-04-04', '10:00', '12:00', 'Conduite en ville',  'Confirme');

-- ============================================================
--  VUES UTILES
-- ============================================================

-- Vue : liste des élèves avec leur moniteur
CREATE OR REPLACE VIEW vue_eleves AS
SELECT
  e.id,
  e.nom,
  e.prenom,
  e.telephone,
  e.ville,
  e.formation,
  e.heures_faites,
  e.heures_max,
  e.statut,
  e.date_inscription,
  CONCAT(m.prenom, ' ', m.nom) AS moniteur_nom,
  COALESCE(SUM(p.montant), 0)  AS total_verse,
  CASE e.formation
    WHEN 'Permis B' THEN 150000
    WHEN 'Permis A' THEN 80000
    WHEN 'Code'     THEN 35000
  END AS total_formation
FROM eleves e
LEFT JOIN moniteurs m  ON e.moniteur_id = m.id
LEFT JOIN paiements p  ON p.eleve_id = e.id AND p.statut = 'Paye'
GROUP BY e.id;

-- Vue : statistiques du tableau de bord
CREATE OR REPLACE VIEW vue_stats AS
SELECT
  (SELECT COUNT(*) FROM eleves WHERE statut != 'Suspendu') AS nb_eleves,
  (SELECT COUNT(*) FROM examens WHERE resultat = 'En attente') AS examens_a_venir,
  (SELECT COUNT(*) FROM paiements WHERE statut = 'En retard') AS paiements_retard,
  (SELECT COALESCE(SUM(montant), 0) FROM paiements WHERE MONTH(date_paiement) = MONTH(CURDATE())) AS revenus_mois;
