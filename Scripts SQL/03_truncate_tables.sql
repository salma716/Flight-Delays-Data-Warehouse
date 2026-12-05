-- ============================================================
-- VIDAGE DES TABLES
-- ATTENTION : TRUNCATE supprime définitivement toutes les lignes.
-- Les tables et leurs structures sont conservées.
-- Exécuter les tables de faits avant les dimensions.
-- ============================================================

-- Tables de faits
TRUNCATE TABLE SYSTEM.FAIT_COUT;
TRUNCATE TABLE SYSTEM.FAIT_RETARD;
TRUNCATE TABLE SYSTEM.FAIT_VOL;

-- Dimensions
TRUNCATE TABLE SYSTEM.CAUSE_RETARD;
TRUNCATE TABLE SYSTEM.CAUSE_ANNULATION;
TRUNCATE TABLE SYSTEM.SCENARIO_COUT;
TRUNCATE TABLE SYSTEM.HEURE;
TRUNCATE TABLE SYSTEM.AEROPORT;
TRUNCATE TABLE SYSTEM.COMPAGNIE;
TRUNCATE TABLE SYSTEM."Date";

-- Tables de staging (si tu souhaites également les vider)
TRUNCATE TABLE SYSTEM.STG_FLIGHTS;
TRUNCATE TABLE SYSTEM.STG_AIRLINES;
TRUNCATE TABLE SYSTEM.STG_AIRPORTS;
