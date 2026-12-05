# Flight Delays Data Warehouse

## 1. Présentation du projet

Ce projet consiste à concevoir et à implémenter un Data Warehouse permettant d'analyser les retards, les annulations et les coûts associés aux vols aériens.

Le projet repose sur le dataset **US Flight Delays**, qui contient des informations sur les vols, les compagnies aériennes et les aéroports.

L'objectif est de transformer les données brutes en données structurées et exploitables pour faciliter les analyses décisionnelles.

### Technologies utilisées

- **Oracle Database 21c** : stockage des données de staging et du Data Warehouse.
- **KNIME Analytics Platform** : conception et exécution des workflows ETL.
- **CSV** : format des données sources.
- **SQL** : création des tables et vérification des données.

---

## 2. Architecture générale du processus ETL

Le processus ETL est organisé en trois grandes phases :

1. **Extraction** : lecture des fichiers CSV avec KNIME.
2. **Transformation** : nettoyage, préparation, enrichissement et agrégation des données.
3. **Chargement** : alimentation des tables du Data Warehouse dans Oracle.

Architecture générale :

```text
                 FICHIERS SOURCES CSV
                         |
          +--------------+--------------+
          |              |              |
      airlines.csv   airports.csv   flights.csv
          |              |              |
          +--------------+--------------+
                         |
                    KNIME ETL
                         |
                  EXTRACTION
                         |
                         v
                TABLES DE STAGING
                    (ORACLE)
                         |
                         v
                  TRANSFORMATION
              Nettoyage et préparation
              Conversion des données
              Déduplication
              Jointures
              Agrégations
              Calcul des indicateurs
                         |
                         v
                   CHARGEMENT
                         |
                         v
                DATA WAREHOUSE
                         |
          +--------------+--------------+
          |              |              |
      DIMENSIONS       FAIT_VOL      FAIT_RETARD
          |                              |
          +------------------------------+
                         |
                      FAIT_COUT
```

L'ensemble des opérations ETL est organisé dans un workflow KNIME unique, comportant plusieurs branches correspondant aux différentes dimensions et tables de faits.

---

## 3. Première étape : extraction des fichiers CSV

Les données proviennent de trois fichiers CSV.

### 3.1. airlines.csv

Ce fichier contient les informations relatives aux compagnies aériennes.

Colonnes :
- `IATA_CODE`
- `AIRLINE`

### 3.2. airports.csv

Ce fichier contient les informations relatives aux aéroports.

Colonnes :
- `IATA_CODE`
- `AIRPORT`
- `CITY`
- `STATE`
- `COUNTRY`
- `LATITUDE`
- `LONGITUDE`

### 3.3. flights.csv

Ce fichier contient les informations détaillées sur les vols, notamment les dates, les horaires, les retards, les annulations et les causes de retard.

Il comporte 31 colonnes :
- `YEAR`, `MONTH`, `DAY`, `DAY_OF_WEEK`
- `AIRLINE`, `FLIGHT_NUMBER`, `TAIL_NUMBER`
- `ORIGIN_AIRPORT`, `DESTINATION_AIRPORT`
- `SCHEDULED_DEPARTURE`, `DEPARTURE_TIME`, `DEPARTURE_DELAY`
- `TAXI_OUT`, `WHEELS_OFF`, `SCHEDULED_TIME`
- `ELAPSED_TIME`, `AIR_TIME`, `DISTANCE`
- `WHEELS_ON`, `TAXI_IN`
- `SCHEDULED_ARRIVAL`, `ARRIVAL_TIME`, `ARRIVAL_DELAY`
- `DIVERTED`, `CANCELLED`, `CANCELLATION_REASON`
- `AIR_SYSTEM_DELAY`, `SECURITY_DELAY`, `AIRLINE_DELAY`
- `LATE_AIRCRAFT_DELAY`, `WEATHER_DELAY`

### 3.4. Lecture avec KNIME

Les fichiers sont importés dans KNIME à l'aide du nœud `CSV Reader`.

Chaque fichier est lu séparément afin de conserver sa structure et ses colonnes d'origine.

Les données extraites sont ensuite transmises aux nœuds de chargement vers Oracle.

---

## 4. Deuxième étape : chargement des tables de staging

Les données brutes sont d'abord stockées dans des tables intermédiaires appelées tables de staging.

Cette étape permet de séparer les données sources des données transformées destinées au Data Warehouse.

Les tables de staging créées dans Oracle sont :

| Table | Source | Nombre de colonnes |
|---|---|---:|
| `STG_AIRLINES` | airlines.csv | 2 |
| `STG_AIRPORTS` | airports.csv | 7 |
| `STG_FLIGHTS` | flights.csv | 31 |

### Workflow KNIME

Pour chaque fichier :

1. Le nœud `CSV Reader` lit le fichier CSV.
2. Les données sont transmises au nœud `DB Writer`.
3. Le `DB Writer` utilise la connexion Oracle.
4. La table de staging correspondante est sélectionnée comme destination.
5. Les colonnes du CSV sont associées aux colonnes de la table Oracle.

Les noms des colonnes sont conservés afin de faciliter les transformations ultérieures.

Les colonnes des tables de staging sont définies en `VARCHAR2` pour faciliter l'importation initiale des données brutes. Les conversions nécessaires sont réalisées dans KNIME pendant la phase de transformation.

---

## 5. Troisième étape : transformation et alimentation des dimensions

Après le chargement des tables de staging, les données sont extraites depuis Oracle à l'aide des nœuds `DB Table Selector` et `DB Reader`.

Les transformations sont réalisées dans KNIME à travers plusieurs branches du workflow.

### 5.1. Dimension COMPAGNIE

**Source :** `STG_AIRLINES`

Étapes de transformation :

1. Lecture des données de la table `STG_AIRLINES`.
2. Conservation des colonnes `IATA_CODE` et `AIRLINE`.
3. Élimination des doublons.
4. Renommage des colonnes :
   - `IATA_CODE` devient `ID_COMPAGNIE`.
   - `AIRLINE` devient `NOM_COMPAGNIE`.
5. Chargement dans la table `COMPAGNIE` avec le nœud `DB Writer`.

La clé `COMPAGNIE_KEY` est générée automatiquement par Oracle.

### 5.2. Dimension AEROPORT

**Source :** `STG_AIRPORTS`

Étapes de transformation :

1. Lecture de la table `STG_AIRPORTS`.
2. Conservation des informations relatives aux aéroports.
3. Élimination des doublons sur le code IATA.
4. Renommage des colonnes pour correspondre à la structure de la dimension :
   - `IATA_CODE` devient `ID_AEROPORT`.
   - `AIRPORT` devient `NOM_AEROPORT`.
   - `CITY` devient `VILLE`.
   - `COUNTRY` devient `PAYS`.
   - `LATITUDE` et `LONGITUDE` sont converties en valeurs numériques.
5. Chargement dans `AEROPORT`.

La clé `AEROPORT_KEY` est générée automatiquement par Oracle.

### 5.3. Dimension Date

**Source :** `STG_FLIGHTS`

Colonnes utilisées :
- `YEAR`
- `MONTH`
- `DAY`
- `DAY_OF_WEEK`

Étapes de transformation :

1. Sélection des quatre colonnes nécessaires.
2. Élimination des doublons sur `YEAR`, `MONTH` et `DAY`.
3. Conversion des colonnes numériques dans les types appropriés.
4. Création de `DATE_KEY` au format AAAAMMJJ à partir de l'année, du mois et du jour.
5. Construction de `DATE_COMPLETE` au format date.
6. Calcul du trimestre à partir du mois.
7. Création du jour de la semaine à partir de `DAY_OF_WEEK`.
8. Renommage des colonnes pour correspondre à la structure Oracle.
9. Chargement dans la table `"Date"`.

La clé `DATE_KEY` est calculée dans KNIME et représente la date sous la forme AAAAMMJJ.

### 5.4. Dimension HEURE

**Source :** `STG_FLIGHTS`

Colonnes utilisées :
- `SCHEDULED_DEPARTURE`
- `DEPARTURE_TIME`
- `SCHEDULED_ARRIVAL`
- `ARRIVAL_TIME`

Étapes de transformation :

1. Sélection des quatre colonnes horaires.
2. Utilisation du nœud `Unpivot` pour transformer les quatre colonnes en lignes.
3. Élimination des valeurs manquantes.
4. Conversion des valeurs horaires en nombres.
5. Extraction de l'heure avec la formule :

   `HEURE = floor(HEURE_SOURCE / 100)`

6. Extraction des minutes avec la formule :

   `MINUTE = HEURE_SOURCE - (HEURE * 100)`

7. Suppression des doublons sur `HEURE` et `MINUTE`.
8. Création de la tranche horaire :
   - Nuit
   - Matin
   - Après-midi
   - Soirée
9. Chargement dans la table `HEURE`.

### 5.5. Dimension CAUSE_RETARD

**Source :** `STG_FLIGHTS`

Colonnes utilisées :
- `AIR_SYSTEM_DELAY`
- `SECURITY_DELAY`
- `AIRLINE_DELAY`
- `LATE_AIRCRAFT_DELAY`
- `WEATHER_DELAY`

Étapes de transformation :

1. Sélection des cinq colonnes représentant les causes de retard.
2. Utilisation du nœud `Unpivot` pour transformer les colonnes en lignes.
3. Renommage des colonnes générées en `CODE_CAUSE` et `MINUTES_RETARD`.
4. Élimination des doublons sur `CODE_CAUSE`.
5. Utilisation du nœud `Rule Engine` pour créer les libellés des causes.
6. Création de la catégorie correspondante.
7. Conservation des colonnes :
   - `CODE_CAUSE`
   - `NOM_CAUSE`
   - `CATEGORIE`
8. Chargement dans `CAUSE_RETARD`.

Les cinq causes représentées sont :
- Air System Delay
- Security Delay
- Airline Delay
- Late Aircraft Delay
- Weather Delay

### 5.6. Dimension CAUSE_ANNULATION

**Source :** `STG_FLIGHTS`

Colonne utilisée : `CANCELLATION_REASON`.

Étapes de transformation :

1. Extraction de la colonne `CANCELLATION_REASON`.
2. Suppression des valeurs manquantes.
3. Élimination des doublons.
4. Utilisation du nœud `Rule Engine` pour associer les codes aux libellés :

| Code | Libellé |
|---|---|
| A | Carrier |
| B | Weather |
| C | National Air System |
| D | Security |
| Autre | Unknown |

5. Renommage des colonnes pour correspondre à la dimension.
6. Chargement dans `CAUSE_ANNULATION`.

### 5.7. Dimension SCENARIO_COUT

Cette dimension contient les hypothèses de coût utilisées pour estimer l'impact financier des retards et des annulations.

Trois scénarios sont définis :

| Scénario | Coût par minute | Coût par annulation |
|---|---:|---:|
| Optimiste | 1,50 USD | 5 000 USD |
| Réaliste | 3,00 USD | 10 000 USD |
| Pessimiste | 5,00 USD | 20 000 USD |

Ces valeurs sont des hypothèses illustratives définies pour le projet et ne représentent pas des coûts officiels des compagnies aériennes.

Le fichier `scenario_cout.csv` est lu avec `CSV Reader`, puis chargé directement dans `SCENARIO_COUT` avec `DB Writer`.

---

## 6. Quatrième étape : alimentation des tables de faits

Après le chargement des dimensions, les données de `STG_FLIGHTS` sont utilisées pour construire les tables de faits.

Les clés étrangères sont récupérées par des jointures avec les dimensions correspondantes.

### 6.1. Table de faits FAIT_VOL

**Source :** `STG_FLIGHTS`

Cette table contient les informations détaillées de chaque vol.

Les données sélectionnées comprennent :

- Les informations temporelles du vol.
- La compagnie aérienne.
- L'aéroport de départ et d'arrivée.
- La cause d'annulation.
- Les mesures de retard, de durée et de distance.

Étapes de transformation :

1. Lecture de `STG_FLIGHTS`.
2. Sélection des colonnes nécessaires.
3. Création d'un identifiant technique `ID_VOL` unique pour chaque ligne.
4. Extraction de la clé de date par jointure avec `"Date"`.
5. Récupération des clés horaires par jointures avec `HEURE`.
6. Récupération de `COMPAGNIE_KEY` par jointure avec `COMPAGNIE`.
7. Récupération de `AEROPORT_DEPART_KEY` et `AEROPORT_ARRIVEE_KEY` par deux jointures distinctes avec `AEROPORT`.
8. Récupération de `CAUSE_ANNULATION_KEY` par jointure avec `CAUSE_ANNULATION`.
9. Renommage des mesures pour respecter les colonnes de la table cible.
10. Sélection des colonnes finales.
11. Chargement dans `FAIT_VOL` avec `DB Writer`.

Les mesures conservées sont :

- `RETARD_DEPART`
- `RETARD_ARRIVEE`
- `DUREE_PREVUE`
- `DUREE_REELLE`
- `TEMPS_EN_VOL`
- `DISTANCE`
- `TEMPS_ROULAGE_DEPART`
- `TEMPS_ROULAGE_ARRIVEE`

### 6.2. Table de faits FAIT_RETARD

**Source :** `STG_FLIGHTS`

Cette table permet d'analyser les retards selon la date, l'heure de départ prévue, la compagnie, l'aéroport d'origine et la cause du retard.

Étapes de transformation :

1. Lecture de `STG_FLIGHTS`.
2. Sélection des colonnes temporelles, de la compagnie, de l'aéroport d'origine et des cinq colonnes de causes de retard.
3. Utilisation du nœud `Unpivot` pour transformer les cinq causes de retard en lignes.
4. Renommage des colonnes générées en `CODE_CAUSE` et `MINUTES_RETARD`.
5. Filtrage des valeurs manquantes et des valeurs non positives.
6. Extraction de `DATE_KEY` par jointure avec `"Date"`.
7. Extraction de `HEURE_DEPART_PREVUE_KEY` par jointure avec `HEURE`, à partir de `SCHEDULED_DEPARTURE`.
8. Récupération de `COMPAGNIE_KEY` par jointure avec `COMPAGNIE`.
9. Récupération de `AEROPORT_ORIGINE_KEY` par jointure avec `AEROPORT`.
10. Récupération de `CAUSE_RETARD_KEY` par jointure avec `CAUSE_RETARD`.
11. Utilisation du nœud `GroupBy` pour agréger les données.

Les colonnes de regroupement sont :

- `DATE_KEY`
- `HEURE_DEPART_PREVUE_KEY`
- `COMPAGNIE_KEY`
- `AEROPORT_ORIGINE_KEY`
- `CAUSE_RETARD_KEY`

Les agrégations réalisées sont :

- Somme de `MINUTES_RETARD`.
- Comptage des vols concernés.

Le résultat est chargé dans `FAIT_RETARD`.

### 6.3. Table de faits FAIT_COUT

**Source :** `STG_FLIGHTS`, `Date`, `COMPAGNIE` et `SCENARIO_COUT`.

Cette table permet d'estimer les coûts financiers des retards et des annulations selon les différents scénarios.

Étapes de transformation :

1. Lecture des données de `STG_FLIGHTS`.
2. Sélection des colonnes :
   - `YEAR`
   - `MONTH`
   - `DAY`
   - `AIRLINE`
   - `DEPARTURE_DELAY`
   - `CANCELLED`
3. Utilisation du nœud `Rule Engine` pour créer `RETARD_FACTURABLE`, en conservant uniquement les minutes de retard positives.
4. Utilisation du nœud `GroupBy` pour regrouper les données par année, mois, jour et compagnie.
5. Calcul de la somme des minutes de retard facturables.
6. Calcul du nombre d'annulations.
7. Jointure avec `"Date"` pour récupérer `DATE_KEY`.
8. Jointure avec `COMPAGNIE` pour récupérer `COMPAGNIE_KEY`.
9. Lecture de `SCENARIO_COUT`.
10. Utilisation du nœud `Cross Joiner` pour associer chaque combinaison date-compagnie aux trois scénarios de coût.

Le `Cross Joiner` permet de calculer trois estimations différentes pour chaque combinaison date-compagnie.

#### Calcul des coûts

Coût estimé des retards :

`COUT_RETARD_ESTIME = MINUTES_RETARD_FACTURABLES × COUT_MINUTE`

Coût estimé des annulations :

`COUT_ANNULATION_ESTIME = NOMBRE_ANNULATIONS × COUT_ANNULATION_UNITAIRE`

Coût total :

`COUT_TOTAL_ESTIME = COUT_RETARD_ESTIME + COUT_ANNULATION_ESTIME`

Les colonnes `COUT_MINUTE` et `COUT_ANNULATION_UNITAIRE` sont utilisées uniquement pour les calculs. Elles ne sont pas insérées dans la table de faits.

Les colonnes finales chargées dans `FAIT_COUT` sont :

- `DATE_KEY`
- `COMPAGNIE_KEY`
- `SCENARIO_KEY`
- `MINUTES_RETARD_FACTURABLES`
- `NOMBRE_ANNULATIONS`
- `COUT_RETARD_ESTIME`
- `COUT_ANNULATION_ESTIME`
- `COUT_TOTAL_ESTIME`

---

## 7. Chargement dans Oracle Database

Le chargement des données transformées est réalisé à l'aide du nœud `DB Writer` de KNIME.

Pour chaque branche du workflow :

1. Le résultat des transformations est transmis au `DB Writer`.
2. La connexion Oracle est sélectionnée.
3. La table cible est choisie.
4. Les colonnes KNIME sont associées aux colonnes Oracle.
5. Les colonnes de clés techniques générées automatiquement par Oracle ne sont pas alimentées manuellement.
6. Les données sont insérées dans les tables du Data Warehouse.

Les tables de faits sont alimentées après les dimensions afin de garantir la disponibilité des clés étrangères.

---

## 8. Contrôle et validation des données

Des vérifications sont réalisées dans Oracle après les chargements.

Elles permettent notamment de contrôler :

- Le nombre de lignes de chaque table.
- La présence des données dans les dimensions.
- La cohérence des clés primaires.
- La correspondance des clés étrangères.
- La cohérence entre `DATE_KEY` et `DATE_COMPLETE`.
- La présence des trois scénarios de coût.
- La cohérence des valeurs calculées dans `FAIT_COUT`.

Exemple de vérification :

```sql
SELECT COUNT(*) FROM SYSTEM.FAIT_VOL;
SELECT COUNT(*) FROM SYSTEM.FAIT_RETARD;
SELECT COUNT(*) FROM SYSTEM.FAIT_COUT;
```

Vérification des scénarios :

```sql
SELECT
    NOM_SCENARIO,
    COUT_MINUTE,
    COUT_ANNULATION_UNITAIRE
FROM SYSTEM.SCENARIO_COUT;
```

---

## 9. Organisation du workflow KNIME

Le projet utilise un workflow KNIME unique.

Il est organisé en plusieurs branches :

- Importation des CSV vers les tables de staging.
- Alimentation des dimensions.
- Alimentation de `FAIT_VOL`.
- Alimentation de `FAIT_RETARD`.
- Alimentation de `FAIT_COUT`.

Les branches partagent la même connexion Oracle et utilisent les dimensions chargées comme référentiels pour récupérer les clés techniques.

---

## 10. Résultat attendu

À la fin du processus ETL, le Data Warehouse contient :

### Dimensions

1. `Date`
2. `HEURE`
3. `COMPAGNIE`
4. `AEROPORT`
5. `CAUSE_RETARD`
6. `CAUSE_ANNULATION`
7. `SCENARIO_COUT`

### Tables de faits

1. `FAIT_VOL`
2. `FAIT_RETARD`
3. `FAIT_COUT`

Cette architecture permet d'effectuer des analyses multidimensionnelles sur les vols, les retards, les causes de retard, les annulations et leurs impacts financiers.

Les données sont ainsi organisées pour faciliter leur exploitation dans des outils de reporting et de Business Intelligence.
