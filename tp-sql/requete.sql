-- 1) UTILISATEURS
CREATE TABLE utilisateurs (
  id            BIGSERIAL PRIMARY KEY,
  nom           VARCHAR(100) NOT NULL,
  email         VARCHAR(255) NOT NULL UNIQUE,
  mot_de_passe  VARCHAR(255) NOT NULL,
  date_creation TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2) PRODUITS
CREATE TABLE produits (
  id          BIGSERIAL PRIMARY KEY,
  nom         VARCHAR(150) NOT NULL,
  prix        NUMERIC(10,2) NOT NULL CHECK (prix >= 0),
  stock       INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  description TEXT,
  date_creation TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3) COMMANDES
CREATE TABLE commandes (
  id             BIGSERIAL PRIMARY KEY,
  utilisateur_id BIGINT NOT NULL REFERENCES utilisateurs(id) ON DELETE RESTRICT,
  date_commande  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  statut         VARCHAR(30) NOT NULL DEFAULT 'EN_COURS'
    CHECK (statut IN ('EN_COURS','PAYEE','EXPEDIEE','ANNULEE'))
);

-- 4) LIGNES DE COMMANDE
CREATE TABLE lignes_commandes (
  id           BIGSERIAL PRIMARY KEY,
  commande_id  BIGINT NOT NULL REFERENCES commandes(id) ON DELETE CASCADE,
  produit_id   BIGINT NOT NULL REFERENCES produits(id) ON DELETE RESTRICT,
  quantite     INTEGER NOT NULL CHECK (quantite > 0),
  prix_unitaire NUMERIC(10,2) NOT NULL CHECK (prix_unitaire >= 0),


  UNIQUE (commande_id, produit_id)
);

-- 5) AVIS
CREATE TABLE avis (
  id            BIGSERIAL PRIMARY KEY,
  utilisateur_id BIGINT NOT NULL REFERENCES utilisateurs(id) ON DELETE CASCADE,
  produit_id     BIGINT NOT NULL REFERENCES produits(id) ON DELETE CASCADE,
  note           INTEGER NOT NULL CHECK (note BETWEEN 1 AND 5),
  commentaire    TEXT,
  horodatage     TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  UNIQUE (utilisateur_id, produit_id)
);

-- 6) LOGS D'ACTIVITE
CREATE TABLE journaux_activite (
  id            BIGSERIAL PRIMARY KEY,
  utilisateur_id BIGINT REFERENCES utilisateurs(id) ON DELETE SET NULL,
  action         VARCHAR(200) NOT NULL,
  horodatage     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  details        JSONB
);

-- Indexes utiles (performance JOIN / filtres)
CREATE INDEX idx_commandes_utilisateur ON commandes(utilisateur_id);
CREATE INDEX idx_lignes_commande ON lignes_commandes(commande_id);
CREATE INDEX idx_lignes_produit ON lignes_commandes(produit_id);
CREATE INDEX idx_avis_produit ON avis(produit_id);
CREATE INDEX idx_logs_user_time ON journaux_activite(utilisateur_id, horodatage);
