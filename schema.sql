-- ============================================
-- Schéma de Base de Données GreenCity
-- Système de Gestion Énergétique des Bâtiments
-- ============================================

-- Supprimer les tables si elles existent
DROP DATABASE IF EXISTS greencity_db;
CREATE DATABASE greencity_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE greencity_db;


-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 30-12-2025 a las 16:46:30
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `greencity_db`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `batiments`
--

CREATE TABLE `batiments` (
  `id_batiment` varchar(10) NOT NULL,
  `nom_batiment` varchar(150) NOT NULL,
  `id_region` varchar(10) NOT NULL,
  `id_client` varchar(10) NOT NULL,
  `type_batiment` enum('résidentiel','commercial','industriel','mixte') NOT NULL,
  `surface_m2` decimal(10,2) NOT NULL,
  `nombre_etages` int(11) DEFAULT NULL,
  `annee_construction` year(4) DEFAULT NULL,
  `adresse` text DEFAULT NULL,
  `statut` enum('actif','en_maintenance','inactif') DEFAULT 'actif',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Table des b??timents intelligents';



--
-- Estructura de tabla para la tabla `clients`
--

CREATE TABLE `clients` (
  `id_client` varchar(10) NOT NULL,
  `nom_client` varchar(100) NOT NULL,
  `prenom_client` varchar(100) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `telephone` varchar(20) DEFAULT NULL,
  `adresse` text DEFAULT NULL,
  `type_client` enum('particulier','entreprise','administration') NOT NULL,
  `date_inscription` date NOT NULL,
  `statut` enum('actif','inactif','suspendu') DEFAULT 'actif',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Table des clients (particuliers, entreprises, administrations)';

--
-- Volcado de datos para la tabla `clients`

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `compteurs`
--

CREATE TABLE `compteurs` (
  `id_compteur` varchar(20) NOT NULL,
  `id_batiment` varchar(10) NOT NULL,
  `id_type_energie` int(11) NOT NULL,
  `numero_serie` varchar(50) DEFAULT NULL,
  `date_installation` date NOT NULL,
  `date_derniere_maintenance` date DEFAULT NULL,
  `statut` enum('actif','en_panne','en_maintenance','remplac??') DEFAULT 'actif',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Table des compteurs d''??nergie (??lectricit??, eau, gaz)';

--
-- Volcado de datos para la tabla `compteurs`
--



--
-- Estructura de tabla para la tabla `consommations`
--

CREATE TABLE `consommations` (
  `id_consommation` bigint(20) NOT NULL,
  `id_compteur` varchar(20) NOT NULL,
  `id_batiment` varchar(10) NOT NULL,
  `id_region` varchar(10) NOT NULL,
  `id_type_energie` int(11) NOT NULL,
  `date_mesure` datetime NOT NULL,
  `consommation` decimal(12,3) NOT NULL,
  `unite` varchar(10) NOT NULL,
  `temperature_celsius` decimal(5,2) DEFAULT NULL COMMENT 'Temp??rature au moment de la mesure',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Table des mesures de consommation depuis les capteurs IoT';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `details_factures`
--

CREATE TABLE `details_factures` (
  `id_detail` int(11) NOT NULL,
  `id_facture` varchar(15) NOT NULL,
  `id_type_energie` int(11) NOT NULL,
  `consommation` decimal(12,3) NOT NULL,
  `prix_unitaire` decimal(10,4) NOT NULL,
  `montant` decimal(12,2) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `details_factures`
--

--
-- Estructura de tabla para la tabla `factures`
--

CREATE TABLE `factures` (
  `id_facture` varchar(15) NOT NULL,
  `id_client` varchar(10) NOT NULL,
  `id_batiment` varchar(10) NOT NULL,
  `date_facture` date NOT NULL,
  `date_echeance` date NOT NULL,
  `periode_debut` date NOT NULL,
  `periode_fin` date NOT NULL,
  `montant_ht` decimal(12,2) NOT NULL,
  `tva_pourcent` decimal(5,2) DEFAULT 20.00,
  `montant_tva` decimal(12,2) NOT NULL,
  `montant_ttc` decimal(12,2) NOT NULL,
  `statut_facture` enum('??mise','pay??e','en_retard','annul??e') DEFAULT '??mise',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Table des factures ??mises';

--
-- Volcado de datos para la tabla `factures`
--

--
-- Disparadores `factures`
--
DELIMITER $$
CREATE TRIGGER `before_facture_insert` BEFORE INSERT ON `factures` FOR EACH ROW BEGIN
    SET NEW.montant_tva = NEW.montant_ht * (NEW.tva_pourcent / 100);
    SET NEW.montant_ttc = NEW.montant_ht + NEW.montant_tva;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `before_facture_update` BEFORE UPDATE ON `factures` FOR EACH ROW BEGIN
    SET NEW.montant_tva = NEW.montant_ht * (NEW.tva_pourcent / 100);
    SET NEW.montant_ttc = NEW.montant_ht + NEW.montant_tva;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `paiements`
--

CREATE TABLE `paiements` (
  `id_paiement` varchar(15) NOT NULL,
  `id_facture` varchar(15) NOT NULL,
  `date_paiement` date NOT NULL,
  `montant_paye` decimal(12,2) NOT NULL,
  `mode_paiement` enum('esp??ces','ch??que','virement','carte_bancaire','pr??l??vement') NOT NULL,
  `reference_transaction` varchar(100) DEFAULT NULL,
  `statut_paiement` enum('valid??','en_attente','??chou??','rembours??') DEFAULT 'valid??',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Table des paiements re??us';

--
-- Volcado de datos para la tabla `paiements`
--


-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rapports_environnementaux`
--

CREATE TABLE `rapports_environnementaux` (
  `id_rapport` int(11) NOT NULL,
  `id_region` varchar(10) NOT NULL,
  `id_batiment` varchar(10) NOT NULL,
  `date_rapport` date NOT NULL,
  `emission_co2_kg` decimal(12,3) NOT NULL,
  `taux_recyclage` decimal(5,4) NOT NULL COMMENT 'Valeur entre 0 et 1',
  `quantite_dechets_kg` decimal(10,2) DEFAULT NULL,
  `quantite_recyclage_kg` decimal(10,2) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Table des indicateurs environnementaux mensuels';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `regions`
--

CREATE TABLE `regions` (
  `id_region` varchar(10) NOT NULL,
  `nom_region` varchar(100) NOT NULL,
  `pays` varchar(50) NOT NULL DEFAULT 'Maroc',
  `ville` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Table des sites/r??gions g??ographiques';

--
-- Volcado de datos para la tabla `regions`
--


-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `types_energie`
--

CREATE TABLE `types_energie` (
  `id_type_energie` int(11) NOT NULL,
  `type_energie` varchar(50) NOT NULL,
  `unite_mesure` varchar(10) NOT NULL,
  `prix_unitaire` decimal(10,4) NOT NULL,
  `facteur_emission_co2` decimal(10,6) NOT NULL COMMENT 'kg CO2 par unit??',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `types_energie`
--

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vue_consommation_batiment`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vue_consommation_batiment` (
`id_batiment` varchar(10)
,`nom_batiment` varchar(150)
,`nom_region` varchar(100)
,`nom_client` varchar(100)
,`type_energie` varchar(50)
,`mois` varchar(7)
,`consommation_totale` decimal(34,3)
,`unite_mesure` varchar(10)
,`cout_total` decimal(44,7)
,`emission_co2_kg` decimal(44,9)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vue_factures_client`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vue_factures_client` (
`id_facture` varchar(15)
,`id_client` varchar(10)
,`nom_client` varchar(100)
,`prenom_client` varchar(100)
,`nom_batiment` varchar(150)
,`nom_region` varchar(100)
,`date_facture` date
,`montant_ttc` decimal(12,2)
,`statut_facture` enum('??mise','pay??e','en_retard','annul??e')
,`montant_total_paye` decimal(34,2)
,`reste_a_payer` decimal(35,2)
);

-- --------------------------------------------------------

--
-- Estructura para la vista `vue_consommation_batiment`
--
DROP TABLE IF EXISTS `vue_consommation_batiment`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vue_consommation_batiment`  AS SELECT `b`.`id_batiment` AS `id_batiment`, `b`.`nom_batiment` AS `nom_batiment`, `r`.`nom_region` AS `nom_region`, `c`.`nom_client` AS `nom_client`, `te`.`type_energie` AS `type_energie`, date_format(`co`.`date_mesure`,'%Y-%m') AS `mois`, sum(`co`.`consommation`) AS `consommation_totale`, `te`.`unite_mesure` AS `unite_mesure`, sum(`co`.`consommation` * `te`.`prix_unitaire`) AS `cout_total`, sum(`co`.`consommation` * `te`.`facteur_emission_co2`) AS `emission_co2_kg` FROM ((((`consommations` `co` join `batiments` `b` on(`co`.`id_batiment` = `b`.`id_batiment`)) join `regions` `r` on(`b`.`id_region` = `r`.`id_region`)) join `clients` `c` on(`b`.`id_client` = `c`.`id_client`)) join `types_energie` `te` on(`co`.`id_type_energie` = `te`.`id_type_energie`)) GROUP BY `b`.`id_batiment`, `b`.`nom_batiment`, `r`.`nom_region`, `c`.`nom_client`, `te`.`type_energie`, date_format(`co`.`date_mesure`,'%Y-%m'), `te`.`unite_mesure` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vue_factures_client`
--
DROP TABLE IF EXISTS `vue_factures_client`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vue_factures_client`  AS SELECT `f`.`id_facture` AS `id_facture`, `c`.`id_client` AS `id_client`, `c`.`nom_client` AS `nom_client`, `c`.`prenom_client` AS `prenom_client`, `b`.`nom_batiment` AS `nom_batiment`, `r`.`nom_region` AS `nom_region`, `f`.`date_facture` AS `date_facture`, `f`.`montant_ttc` AS `montant_ttc`, `f`.`statut_facture` AS `statut_facture`, coalesce(sum(`p`.`montant_paye`),0) AS `montant_total_paye`, `f`.`montant_ttc`- coalesce(sum(`p`.`montant_paye`),0) AS `reste_a_payer` FROM ((((`factures` `f` join `clients` `c` on(`f`.`id_client` = `c`.`id_client`)) join `batiments` `b` on(`f`.`id_batiment` = `b`.`id_batiment`)) join `regions` `r` on(`b`.`id_region` = `r`.`id_region`)) left join `paiements` `p` on(`f`.`id_facture` = `p`.`id_facture`)) GROUP BY `f`.`id_facture`, `c`.`id_client`, `c`.`nom_client`, `c`.`prenom_client`, `b`.`nom_batiment`, `r`.`nom_region`, `f`.`date_facture`, `f`.`montant_ttc`, `f`.`statut_facture` ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `batiments`
--
ALTER TABLE `batiments`
  ADD PRIMARY KEY (`id_batiment`),
  ADD KEY `idx_batiment_region` (`id_region`),
  ADD KEY `idx_batiment_client` (`id_client`),
  ADD KEY `idx_batiment_type` (`type_batiment`);

--
-- Indices de la tabla `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`id_client`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_client_nom` (`nom_client`),
  ADD KEY `idx_client_type` (`type_client`),
  ADD KEY `idx_client_statut` (`statut`);

--
-- Indices de la tabla `compteurs`
--
ALTER TABLE `compteurs`
  ADD PRIMARY KEY (`id_compteur`),
  ADD UNIQUE KEY `numero_serie` (`numero_serie`),
  ADD KEY `idx_compteur_batiment` (`id_batiment`),
  ADD KEY `idx_compteur_energie` (`id_type_energie`),
  ADD KEY `idx_compteur_statut` (`statut`);

--
-- Indices de la tabla `consommations`
--
ALTER TABLE `consommations`
  ADD PRIMARY KEY (`id_consommation`),
  ADD UNIQUE KEY `unique_mesure` (`id_compteur`,`date_mesure`),
  ADD KEY `id_type_energie` (`id_type_energie`),
  ADD KEY `idx_conso_compteur` (`id_compteur`),
  ADD KEY `idx_conso_batiment` (`id_batiment`),
  ADD KEY `idx_conso_date` (`date_mesure`),
  ADD KEY `idx_conso_region` (`id_region`),
  ADD KEY `idx_consommation_created` (`created_at`);

--
-- Indices de la tabla `details_factures`
--
ALTER TABLE `details_factures`
  ADD PRIMARY KEY (`id_detail`),
  ADD KEY `id_type_energie` (`id_type_energie`),
  ADD KEY `idx_detail_facture` (`id_facture`);

--
-- Indices de la tabla `factures`
--
ALTER TABLE `factures`
  ADD PRIMARY KEY (`id_facture`),
  ADD KEY `idx_facture_client` (`id_client`),
  ADD KEY `idx_facture_batiment` (`id_batiment`),
  ADD KEY `idx_facture_date` (`date_facture`),
  ADD KEY `idx_facture_statut` (`statut_facture`),
  ADD KEY `idx_facture_periode` (`periode_debut`,`periode_fin`),
  ADD KEY `idx_facture_created` (`created_at`);

--
-- Indices de la tabla `paiements`
--
ALTER TABLE `paiements`
  ADD PRIMARY KEY (`id_paiement`),
  ADD KEY `idx_paiement_facture` (`id_facture`),
  ADD KEY `idx_paiement_date` (`date_paiement`);

--
-- Indices de la tabla `rapports_environnementaux`
--
ALTER TABLE `rapports_environnementaux`
  ADD PRIMARY KEY (`id_rapport`),
  ADD UNIQUE KEY `unique_rapport` (`id_batiment`,`date_rapport`),
  ADD KEY `idx_rapport_region` (`id_region`),
  ADD KEY `idx_rapport_batiment` (`id_batiment`),
  ADD KEY `idx_rapport_date` (`date_rapport`);

--
-- Indices de la tabla `regions`
--
ALTER TABLE `regions`
  ADD PRIMARY KEY (`id_region`),
  ADD KEY `idx_region_nom` (`nom_region`);

--
-- Indices de la tabla `types_energie`
--
ALTER TABLE `types_energie`
  ADD PRIMARY KEY (`id_type_energie`),
  ADD UNIQUE KEY `type_energie` (`type_energie`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `consommations`
--
ALTER TABLE `consommations`
  MODIFY `id_consommation` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `details_factures`
--
ALTER TABLE `details_factures`
  MODIFY `id_detail` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1501;

--
-- AUTO_INCREMENT de la tabla `rapports_environnementaux`
--
ALTER TABLE `rapports_environnementaux`
  MODIFY `id_rapport` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `types_energie`
--
ALTER TABLE `types_energie`
  MODIFY `id_type_energie` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `batiments`
--
ALTER TABLE `batiments`
  ADD CONSTRAINT `batiments_ibfk_1` FOREIGN KEY (`id_region`) REFERENCES `regions` (`id_region`),
  ADD CONSTRAINT `batiments_ibfk_2` FOREIGN KEY (`id_client`) REFERENCES `clients` (`id_client`);

--
-- Filtros para la tabla `compteurs`
--
ALTER TABLE `compteurs`
  ADD CONSTRAINT `compteurs_ibfk_1` FOREIGN KEY (`id_batiment`) REFERENCES `batiments` (`id_batiment`) ON DELETE CASCADE,
  ADD CONSTRAINT `compteurs_ibfk_2` FOREIGN KEY (`id_type_energie`) REFERENCES `types_energie` (`id_type_energie`);

--
-- Filtros para la tabla `consommations`
--
ALTER TABLE `consommations`
  ADD CONSTRAINT `consommations_ibfk_1` FOREIGN KEY (`id_compteur`) REFERENCES `compteurs` (`id_compteur`),
  ADD CONSTRAINT `consommations_ibfk_2` FOREIGN KEY (`id_batiment`) REFERENCES `batiments` (`id_batiment`),
  ADD CONSTRAINT `consommations_ibfk_3` FOREIGN KEY (`id_region`) REFERENCES `regions` (`id_region`),
  ADD CONSTRAINT `consommations_ibfk_4` FOREIGN KEY (`id_type_energie`) REFERENCES `types_energie` (`id_type_energie`);

--
-- Filtros para la tabla `details_factures`
--
ALTER TABLE `details_factures`
  ADD CONSTRAINT `details_factures_ibfk_1` FOREIGN KEY (`id_facture`) REFERENCES `factures` (`id_facture`) ON DELETE CASCADE,
  ADD CONSTRAINT `details_factures_ibfk_2` FOREIGN KEY (`id_type_energie`) REFERENCES `types_energie` (`id_type_energie`);

--
-- Filtros para la tabla `factures`
--
ALTER TABLE `factures`
  ADD CONSTRAINT `factures_ibfk_1` FOREIGN KEY (`id_client`) REFERENCES `clients` (`id_client`),
  ADD CONSTRAINT `factures_ibfk_2` FOREIGN KEY (`id_batiment`) REFERENCES `batiments` (`id_batiment`);

--
-- Filtros para la tabla `paiements`
--
ALTER TABLE `paiements`
  ADD CONSTRAINT `paiements_ibfk_1` FOREIGN KEY (`id_facture`) REFERENCES `factures` (`id_facture`);

--
-- Filtros para la tabla `rapports_environnementaux`
--
ALTER TABLE `rapports_environnementaux`
  ADD CONSTRAINT `rapports_environnementaux_ibfk_1` FOREIGN KEY (`id_region`) REFERENCES `regions` (`id_region`),
  ADD CONSTRAINT `rapports_environnementaux_ibfk_2` FOREIGN KEY (`id_batiment`) REFERENCES `batiments` (`id_batiment`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
