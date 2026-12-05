-- ============================================================
-- Vérification des tables du Data Warehouse
-- Oracle Database 21c - schéma SYSTEM
-- ============================================================

-- 1. Vérifier la présence des tables
SELECT table_name
FROM user_tables
WHERE table_name IN (
    'Date',
    'HEURE',
    'COMPAGNIE',
    'AEROPORT',
    'CAUSE_RETARD',
    'CAUSE_ANNULATION',
    'SCENARIO_COUT',
    'FAIT_VOL',
    'FAIT_RETARD',
    'FAIT_COUT'
)
ORDER BY table_name;

-- 2. Vérifier le nombre de lignes dans les dimensions
SELECT 'Date' AS table_name, COUNT(*) AS nb_lignes FROM SYSTEM."Date"
UNION ALL
SELECT 'HEURE', COUNT(*) FROM SYSTEM.HEURE
UNION ALL
SELECT 'COMPAGNIE', COUNT(*) FROM SYSTEM.COMPAGNIE
UNION ALL
SELECT 'AEROPORT', COUNT(*) FROM SYSTEM.AEROPORT
UNION ALL
SELECT 'CAUSE_RETARD', COUNT(*) FROM SYSTEM.CAUSE_RETARD
UNION ALL
SELECT 'CAUSE_ANNULATION', COUNT(*) FROM SYSTEM.CAUSE_ANNULATION
UNION ALL
SELECT 'SCENARIO_COUT', COUNT(*) FROM SYSTEM.SCENARIO_COUT;

-- 3. Vérifier le nombre de lignes dans les tables de faits
SELECT 'FAIT_VOL' AS table_name, COUNT(*) AS nb_lignes FROM SYSTEM.FAIT_VOL
UNION ALL
SELECT 'FAIT_RETARD', COUNT(*) FROM SYSTEM.FAIT_RETARD
UNION ALL
SELECT 'FAIT_COUT', COUNT(*) FROM SYSTEM.FAIT_COUT;

-- 4. Vérifier les scénarios de coût
SELECT
    scenario_key,
    nom_scenario,
    cout_minute,
    cout_annulation_unitaire,
    devise
FROM SYSTEM.SCENARIO_COUT
ORDER BY scenario_key;

-- 5. Vérifier la cohérence de DATE_KEY avec DATE_COMPLETE
SELECT date_key, date_complete
FROM SYSTEM."Date"
WHERE date_key <> TO_NUMBER(TO_CHAR(date_complete, 'YYYYMMDD'));

-- 6. Vérifier les clés étrangères manquantes dans FAIT_COUT
SELECT COUNT(*) AS lignes_avec_cle_manquante
FROM SYSTEM.FAIT_COUT
WHERE date_key IS NULL
   OR compagnie_key IS NULL
   OR scenario_key IS NULL;
