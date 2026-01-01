-- ============================================
-- DATA WAREHOUSE GREENCITY
-- Schéma en étoile (Star Schema)
-- 3 Data Marts thématiques
-- ============================================

-- Créer la base de données Data Warehouse
DROP DATABASE IF EXISTS greencity_dw;
CREATE DATABASE greencity_dw CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE greencity_dw;

-- ============================================
-- DIMENSIONS COMMUNES AUX 3 DATA MARTS
-- ============================================

-- ============================================
-- Dimension Temps (partagée par tous les Data Marts)
-- ============================================
CREATE TABLE dim_temps (
    id_temps INT AUTO_INCREMENT PRIMARY KEY,
    date_complete DATE NOT NULL,
    annee INT NOT NULL,
    trimestre INT NOT NULL,
    mois INT NOT NULL,
    nom_mois VARCHAR(20) NOT NULL,
    semaine INT NOT NULL,
    jour_mois INT NOT NULL,
    jour_semaine INT NOT NULL,
    nom_jour VARCHAR(20) NOT NULL,
    jour_annee INT NOT NULL,
    est_weekend BOOLEAN NOT NULL,
    est_ferie BOOLEAN DEFAULT FALSE,
    saison VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_date (date_complete),
    INDEX idx_annee_mois (annee, mois),
    INDEX idx_trimestre (annee, trimestre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Dimension Région
-- ============================================
CREATE TABLE dim_region (
    id_region_sk INT AUTO_INCREMENT PRIMARY KEY,
    id_region VARCHAR(10) NOT NULL,
    nom_region VARCHAR(100) NOT NULL,
    pays VARCHAR(50) NOT NULL,
    ville VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_region (id_region),
    INDEX idx_region_nom (nom_region)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Dimension Client
-- ============================================
CREATE TABLE dim_client (
    id_client_sk INT AUTO_INCREMENT PRIMARY KEY,
    id_client VARCHAR(10) NOT NULL,
    nom_client VARCHAR(100) NOT NULL,
    prenom_client VARCHAR(100),
    type_client ENUM('particulier', 'entreprise', 'administration') NOT NULL,
    statut VARCHAR(20) NOT NULL,
    date_inscription DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_client (id_client),
    INDEX idx_type_client (type_client),
    INDEX idx_nom_client (nom_client)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Dimension Bâtiment
-- ============================================
CREATE TABLE dim_batiment (
    id_batiment_sk INT AUTO_INCREMENT PRIMARY KEY,
    id_batiment VARCHAR(10) NOT NULL,
    nom_batiment VARCHAR(150) NOT NULL,
    id_region_sk INT NOT NULL,
    id_client_sk INT NOT NULL,
    type_batiment ENUM('résidentiel', 'commercial', 'industriel', 'mixte') NOT NULL,
    surface_m2 DECIMAL(10,2),
    nombre_etages INT,
    annee_construction YEAR,
    statut VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_region_sk) REFERENCES dim_region(id_region_sk),
    FOREIGN KEY (id_client_sk) REFERENCES dim_client(id_client_sk),
    UNIQUE KEY unique_batiment (id_batiment),
    INDEX idx_type_batiment (type_batiment),
    INDEX idx_region (id_region_sk),
    INDEX idx_client (id_client_sk)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Dimension Type d'Énergie
-- ============================================
CREATE TABLE dim_type_energie (
    id_type_energie_sk INT AUTO_INCREMENT PRIMARY KEY,
    type_energie VARCHAR(50) NOT NULL,
    unite_mesure VARCHAR(10) NOT NULL,
    prix_unitaire DECIMAL(10,4),
    facteur_emission_co2 DECIMAL(10,6) COMMENT 'kg CO2 par unité',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_type_energie (type_energie),
    INDEX idx_type_energie (type_energie)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- DATA MART 1 : CONSOMMATION ÉNERGÉTIQUE
-- ============================================

-- Dimension Compteur (spécifique au Data Mart 1)
CREATE TABLE dim_compteur (
    id_compteur_sk INT AUTO_INCREMENT PRIMARY KEY,
    id_compteur VARCHAR(20) NOT NULL,
    id_batiment_sk INT NOT NULL,
    id_type_energie_sk INT NOT NULL,
    numero_serie VARCHAR(50),
    date_installation DATE,
    statut VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_batiment_sk) REFERENCES dim_batiment(id_batiment_sk),
    FOREIGN KEY (id_type_energie_sk) REFERENCES dim_type_energie(id_type_energie_sk),
    UNIQUE KEY unique_compteur (id_compteur),
    INDEX idx_batiment (id_batiment_sk),
    INDEX idx_type_energie (id_type_energie_sk)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table de faits : Consommation Énergétique
CREATE TABLE fait_consommation (
    id_fait_consommation BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_temps INT NOT NULL,
    id_compteur_sk INT NOT NULL,
    id_batiment_sk INT NOT NULL,
    id_region_sk INT NOT NULL,
    id_client_sk INT NOT NULL,
    id_type_energie_sk INT NOT NULL,
    
    -- Mesures
    consommation DECIMAL(12,3) NOT NULL COMMENT 'Consommation en kWh ou m3',
    cout_unitaire DECIMAL(10,4) NOT NULL,
    cout_total DECIMAL(12,2) NOT NULL,
    temperature_celsius DECIMAL(5,2) COMMENT 'Température lors de la mesure',
    
    -- Timestamps audit
    date_chargement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_temps) REFERENCES dim_temps(id_temps),
    FOREIGN KEY (id_compteur_sk) REFERENCES dim_compteur(id_compteur_sk),
    FOREIGN KEY (id_batiment_sk) REFERENCES dim_batiment(id_batiment_sk),
    FOREIGN KEY (id_region_sk) REFERENCES dim_region(id_region_sk),
    FOREIGN KEY (id_client_sk) REFERENCES dim_client(id_client_sk),
    FOREIGN KEY (id_type_energie_sk) REFERENCES dim_type_energie(id_type_energie_sk),
    
    INDEX idx_temps (id_temps),
    INDEX idx_batiment (id_batiment_sk),
    INDEX idx_region (id_region_sk),
    INDEX idx_client (id_client_sk),
    INDEX idx_type_energie (id_type_energie_sk),
    INDEX idx_date_chargement (date_chargement)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- DATA MART 2 : RENTABILITÉ ÉCONOMIQUE
-- ============================================

-- Table de faits : Rentabilité Économique
CREATE TABLE fait_rentabilite (
    id_fait_rentabilite BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_temps INT NOT NULL,
    id_batiment_sk INT NOT NULL,
    id_region_sk INT NOT NULL,
    id_client_sk INT NOT NULL,
    id_type_energie_sk INT NOT NULL,
    
    -- Mesures financières
    montant_ht DECIMAL(12,2) NOT NULL COMMENT 'Chiffre d\'affaires HT',
    montant_tva DECIMAL(12,2) NOT NULL,
    montant_ttc DECIMAL(12,2) NOT NULL COMMENT 'Chiffre d\'affaires TTC',
    cout_energie DECIMAL(12,2) NOT NULL COMMENT 'Coût de l\'énergie consommée',
    marge DECIMAL(12,2) NOT NULL COMMENT 'Marge = CA TTC - Coût énergie',
    taux_marge DECIMAL(5,2) COMMENT 'Taux de marge en %',
    montant_paye DECIMAL(12,2) DEFAULT 0 COMMENT 'Montant effectivement payé',
    reste_a_payer DECIMAL(12,2) DEFAULT 0 COMMENT 'Reste à payer',
    taux_recouvrement DECIMAL(5,2) COMMENT 'Taux de paiement en %',
    
    -- Références
    numero_facture VARCHAR(15) COMMENT 'Référence facture source',
    statut_facture VARCHAR(20),
    
    -- Timestamps audit
    date_chargement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_temps) REFERENCES dim_temps(id_temps),
    FOREIGN KEY (id_batiment_sk) REFERENCES dim_batiment(id_batiment_sk),
    FOREIGN KEY (id_region_sk) REFERENCES dim_region(id_region_sk),
    FOREIGN KEY (id_client_sk) REFERENCES dim_client(id_client_sk),
    FOREIGN KEY (id_type_energie_sk) REFERENCES dim_type_energie(id_type_energie_sk),
    
    INDEX idx_temps (id_temps),
    INDEX idx_batiment (id_batiment_sk),
    INDEX idx_region (id_region_sk),
    INDEX idx_client (id_client_sk),
    INDEX idx_type_energie (id_type_energie_sk),
    INDEX idx_date_chargement (date_chargement)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- DATA MART 3 : IMPACT ENVIRONNEMENTAL
-- ============================================

-- Table de faits : Impact Environnemental
CREATE TABLE fait_environnement (
    id_fait_environnement BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_temps INT NOT NULL,
    id_batiment_sk INT NOT NULL,
    id_region_sk INT NOT NULL,
    
    -- Mesures environnementales
    emission_co2_kg DECIMAL(12,3) NOT NULL COMMENT 'Émissions CO2 en kg',
    taux_recyclage DECIMAL(5,4) NOT NULL COMMENT 'Taux de recyclage (0 à 1)',
    quantite_dechets_kg DECIMAL(10,2) COMMENT 'Quantité totale de déchets en kg',
    quantite_recyclage_kg DECIMAL(10,2) COMMENT 'Quantité recyclée en kg',
    
    -- Indicateurs calculés
    emission_co2_par_m2 DECIMAL(10,3) COMMENT 'Émissions CO2 par m² de surface',
    score_environnemental DECIMAL(5,2) COMMENT 'Score global (0-100)',
    
    -- Timestamps audit
    date_chargement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_temps) REFERENCES dim_temps(id_temps),
    FOREIGN KEY (id_batiment_sk) REFERENCES dim_batiment(id_batiment_sk),
    FOREIGN KEY (id_region_sk) REFERENCES dim_region(id_region_sk),
    
    INDEX idx_temps (id_temps),
    INDEX idx_batiment (id_batiment_sk),
    INDEX idx_region (id_region_sk),
    INDEX idx_date_chargement (date_chargement)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- VUES ANALYTIQUES
-- ============================================

-- Vue : Consommation mensuelle par bâtiment et type d'énergie
CREATE VIEW vue_consommation_mensuelle AS
SELECT 
    dt.annee,
    dt.mois,
    dt.nom_mois,
    db.nom_batiment,
    dr.nom_region,
    dc.nom_client,
    dte.type_energie,
    dte.unite_mesure,
    SUM(fc.consommation) as consommation_totale,
    SUM(fc.cout_total) as cout_total,
    AVG(fc.temperature_celsius) as temperature_moyenne,
    COUNT(*) as nb_mesures
FROM fait_consommation fc
JOIN dim_temps dt ON fc.id_temps = dt.id_temps
JOIN dim_batiment db ON fc.id_batiment_sk = db.id_batiment_sk
JOIN dim_region dr ON fc.id_region_sk = dr.id_region_sk
JOIN dim_client dc ON fc.id_client_sk = dc.id_client_sk
JOIN dim_type_energie dte ON fc.id_type_energie_sk = dte.id_type_energie_sk
GROUP BY dt.annee, dt.mois, dt.nom_mois, db.nom_batiment, 
         dr.nom_region, dc.nom_client, dte.type_energie, dte.unite_mesure;

-- Vue : Rentabilité par client et région
CREATE VIEW vue_rentabilite_client AS
SELECT 
    dt.annee,
    dt.mois,
    dr.nom_region,
    dc.nom_client,
    dc.type_client,
    SUM(fr.montant_ttc) as ca_total,
    SUM(fr.cout_energie) as cout_total,
    SUM(fr.marge) as marge_totale,
    AVG(fr.taux_marge) as taux_marge_moyen,
    SUM(fr.montant_paye) as total_paye,
    AVG(fr.taux_recouvrement) as taux_recouvrement_moyen,
    COUNT(DISTINCT fr.numero_facture) as nb_factures
FROM fait_rentabilite fr
JOIN dim_temps dt ON fr.id_temps = dt.id_temps
JOIN dim_region dr ON fr.id_region_sk = dr.id_region_sk
JOIN dim_client dc ON fr.id_client_sk = dc.id_client_sk
GROUP BY dt.annee, dt.mois, dr.nom_region, dc.nom_client, dc.type_client;

-- Vue : Impact environnemental par région et période
CREATE VIEW vue_impact_environnemental AS
SELECT 
    dt.annee,
    dt.trimestre,
    dt.mois,
    dr.nom_region,
    db.nom_batiment,
    db.type_batiment,
    SUM(fe.emission_co2_kg) as emission_co2_totale,
    AVG(fe.taux_recyclage) as taux_recyclage_moyen,
    AVG(fe.emission_co2_par_m2) as emission_co2_moyenne_par_m2,
    AVG(fe.score_environnemental) as score_moyen,
    COUNT(*) as nb_rapports
FROM fait_environnement fe
JOIN dim_temps dt ON fe.id_temps = dt.id_temps
JOIN dim_region dr ON fe.id_region_sk = dr.id_region_sk
JOIN dim_batiment db ON fe.id_batiment_sk = db.id_batiment_sk
GROUP BY dt.annee, dt.trimestre, dt.mois, dr.nom_region, 
         db.nom_batiment, db.type_batiment;

-- ============================================
-- PROCÉDURES STOCKÉES UTILITAIRES
-- ============================================

DELIMITER //

-- Procédure pour peupler la dimension temps (2020-2030)
CREATE PROCEDURE sp_populate_dim_temps()
BEGIN
    DECLARE v_date DATE;
    DECLARE v_end_date DATE;
    
    SET v_date = '2020-01-01';
    SET v_end_date = '2030-12-31';
    
    WHILE v_date <= v_end_date DO
        INSERT IGNORE INTO dim_temps (
            date_complete, annee, trimestre, mois, nom_mois, semaine,
            jour_mois, jour_semaine, nom_jour, jour_annee, est_weekend, saison
        )
        VALUES (
            v_date,
            YEAR(v_date),
            QUARTER(v_date),
            MONTH(v_date),
            DATE_FORMAT(v_date, '%M'),
            WEEK(v_date),
            DAY(v_date),
            DAYOFWEEK(v_date),
            DATE_FORMAT(v_date, '%W'),
            DAYOFYEAR(v_date),
            IF(DAYOFWEEK(v_date) IN (1, 7), TRUE, FALSE),
            CASE 
                WHEN MONTH(v_date) IN (12, 1, 2) THEN 'Hiver'
                WHEN MONTH(v_date) IN (3, 4, 5) THEN 'Printemps'
                WHEN MONTH(v_date) IN (6, 7, 8) THEN 'Été'
                ELSE 'Automne'
            END
        );
        
        SET v_date = DATE_ADD(v_date, INTERVAL 1 DAY);
    END WHILE;
END//

DELIMITER ;

-- ============================================
-- COMMENTAIRES SUR LES TABLES
-- ============================================
ALTER TABLE dim_temps COMMENT = 'Dimension temps partagée par tous les Data Marts';
ALTER TABLE dim_region COMMENT = 'Dimension région géographique';
ALTER TABLE dim_client COMMENT = 'Dimension client (SCD Type 1)';
ALTER TABLE dim_batiment COMMENT = 'Dimension bâtiment intelligent';
ALTER TABLE dim_type_energie COMMENT = 'Dimension type d\'énergie';
ALTER TABLE dim_compteur COMMENT = 'Dimension compteur (spécifique DM1)';

ALTER TABLE fait_consommation COMMENT = 'Faits de consommation énergétique (Data Mart 1)';
ALTER TABLE fait_rentabilite COMMENT = 'Faits de rentabilité économique (Data Mart 2)';
ALTER TABLE fait_environnement COMMENT = 'Faits d\'impact environnemental (Data Mart 3)';

-- Peupler automatiquement la dimension temps
CALL sp_populate_dim_temps();

-- Afficher un résumé
SELECT 'Data Warehouse créé avec succès!' as Message;
SELECT COUNT(*) as nb_dates FROM dim_temps;
SELECT 'Prêt pour l\'ETL' as Statut;
