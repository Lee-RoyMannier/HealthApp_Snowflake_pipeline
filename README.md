# 🏥 Pipeline de Données Snowflake – Logs d’une Application Santé
## 📌 Présentation du projet
Ce projet simule la construction d’un pipeline de données complet sur Snowflake à partir de logs générés par une application mobile de suivi d’activité physique.

L’objectif est de transformer des logs bruts non structurés en données exploitables grâce à une architecture data moderne utilisant Snowflake :
- ingérer des données via stages Snowflake (CSV / JSON)
- automatiser le chargement avec Snowpipe
- centraliser les événements dans une couche RAW
- transformer et structurer les logs en tables STAGING
- appliquer des règles de qualité et de validation des données
- mettre en place un traitement incrémental avec Streams
- orchestrer l’ensemble via des Tasks en DAG
- gérer les erreurs, le monitoring et la traçabilité des traitements
- implémenter un modèle de sécurité basé sur RBAC (roles & permissions)

## 📊 Description des données
Les données représentent des logs générés par une application mobile de santé / tracking sportif.

Chaque ligne correspond à un événement système (step tracking, capteurs, calculs, etc.).

## 🧾 Format des données brutes
Chaque enregistrement suit la structure suivante :

|  timestamp |  process_name |  process_id |  message | 
|---|---|---|---|

## 📌 Exemple de données
```
20171223-22:15:29:606|Step_LSC|30002312|onStandStepChanged 3579
20171223-22:15:29:615|Step_LSC|30002312|onExtend:1514038530000 14 0 4
20171223-22:15:29:633|Step_StandReportReceiver|30002312|onReceive action: android.intent.action.SCREEN_ON
20171223-22:15:29:635|Step_LSC|30002312|processHandleBroadcastAction action:android.intent.action.SCREEN_ON
20171223-22:15:29:635|Step_StandStepCounter|30002312|flush sensor data
20171223-22:15:29:635|Step_SPUtils|30002312|getTodayTotalDetailSteps = 1514038440000##6993##548365##8661##12266##27164404
20171223-22:15:29:636|Step_SPUtils|30002312|setTodayTotalDetailSteps=1514038440000##7007##548365##8661##12361##27173954
20171223-22:15:29:645|Step_ExtSDM|30002312|calculateCaloriesWithCache totalCalories=126775
20171223-22:15:29:648|Step_ExtSDM|30002312|calculateAltitudeWithCache totalAltitude=240
20171223-22:15:29:649|Step_StandReportReceiver|30002312|REPORT : 7007 5002 150089 240
```

## 🎯 Intérêt du dataset
Ce dataset est volontairement semi-structuré et bruité, ce qui reproduit des conditions réelles de production.

Il permet de simuler des cas typiques de data engineering :

- logs issus de plusieurs composants système
- données non structurées nécessitant parsing
- ingestion de flux d’événements
- besoin de traitement incrémental
- normalisation des données avant analyse

# 🛠️ Getting Started (Setup du projet)
## 🎯 Objectif

Cette section explique comment installer et configurer l’environnement nécessaire pour exécuter ce projet Snowflake de bout en bout.

## 🐍 1. Prérequis

Avant de commencer, assurez-vous d’avoir installé :

- Python 3.12+
- pip
- Git

Vérification :
```
python --version
```

## 🧪 2. Création de l’environnement virtuel

Il est recommandé d’isoler les dépendances du projet via un environnement virtuel Python.

📁 Créer l’environnement
```
python3 -m venv venv
```

## ▶️ Activer l’environnement

Mac / Linux
```
source venv/bin/activate
```

Windows (PowerShell)
```
venv\Scripts\activate
```

## ❄️ 3. Installation de Snowflake CLI
Le Snowflake CLI permet d’exécuter les scripts SQL et d’interagir avec Snowflake directement depuis le terminal.

📦 Installation
```
pip install snowflake-cli
```

## ☁️ 4. Création du compte Snowflake

Si vous n’avez pas encore de compte :

👉 https://signup.snowflake.com/

Étapes :

choisir un cloud provider (AWS / Azure / GCP)
sélectionner une région
activer le compte via email

## 🔐 5. Configuration de Snowflake CLI
Pourquoi un utilisateur dédié ?

Afin d'automatiser le déploiement du projet, il est recommandé d'utiliser un utilisateur technique dédié plutôt qu'un compte personnel.

Cet utilisateur sera utilisé par Snowflake CLI et pourra être réutilisé dans un pipeline CI/CD.

### Création de l'utilisateur

Créer un utilisateur nommé `deployment_user` depuis l'interface Snowflake.
Cet utilisateur sera utilisé pour exécuter les déploiements et les scripts SQL du projet.

```
CREATE OR REPLACE USER deployment_user TYPE=SERVICE;
```


### Authentification par clé RSA

Pour éviter l'utilisation d'un mot de passe dans les scripts de déploiement, Snowflake permet l'authentification par paire de clés RSA.

Génération de la clé privée
```
openssl genrsa 2048 | openssl pkcs8 -topk8 -inform PEM -out rsa_key.p8 -nocrypt
```
Cette commande génère une clé public stockée dans le fichier rsa_key.pub.

```
openssl rsa -in rsa_key.p8 -pubout -out rsa_key.pub
```
### Association de la clé publique à l'utilisateur
```
ALTER USER deployment_user  SET RSA_PUBLIC_KEY = 'contenue de la clé RSA'

GRANT ROLE dev_sec_ops_role TO USER deployment_user
```
### Configuration de Snowflake CLI

Créer une connexion :

L'identifiant du compte est visible dans l'URL Snowflake :

https://fc82594.eu-west-3.aws.snowflakecomputing.com

Dans cet exemple, l'account identifier est :

fc82594.eu-west-3.aws

```
snow connection add \
    --connection-name default \
    --user deployment_user \
    --authenticator SNOWFLAKE_JWT \
    --private-key-path ./rsa_key.p8 \
    --account <account_identifier> \
    --role
    --no-interactive

```

=> Dans le fichier config.tom, on rajouter la ligne
```
role = "DEV_SEC_OPS_ROLE"
```
✅ tester la connection
```
snow --config-file ./config.toml connection test -c default
```

Dans un contexte professionnel, la clé privée ne doit jamais être versionnée dans Git. Elle est généralement stockée dans un coffre de secrets (GitHub Secrets, Azure Key Vault, AWS Secrets Manager, etc.).

## Les rôles
<img width="1133" height="628" alt="image" src="https://github.com/user-attachments/assets/797bc3e7-8197-4f43-a9c6-0e4d6812717f" />

L'utilisateur aura 3 rôles, les 3 étant données par le role dev_sec_ops_role

le rôle devops_role:
    - doit pouvoir créer un schéma
    - doit pouvoir créer une table
    - doit pouvoir créer un stage
    - doit pouvoir créer des fonctions
    - doit pouvoir créer des procédures
    - doit pouvoir créer des pipes

le rôle engineer_role:
    - doit pouvoir executer les tasks

le rôle application_role:
    - doit pouvoir lire les données
    - doit pouvoir exécuter les tasks

## Schéma logique

```mermaid
flowchart LR

    %% =========================
    %% RAW
    %% =========================

    subgraph RAW
        RAW_EVENTS["raw.raw_events"]
        DATA_TO_PROCESS["raw.data_to_process"]
        DATA_ANOMALY["raw.data_anomaly"]
        ARRIVE_TARDIVES["raw.arrive_tardives"]
        PIPELINE_STATUS["raw.transformation_pipeline_status"]

        EVENT_STREAM["raw.event_stream (STREAM)"]
    end

    %% =========================
    %% STAGING
    %% =========================

    subgraph STAGING

        STEP_DATA_CACHE["staging.step_data_cache"]
        STEP_SP_UTILS["staging.step_sp_utils"]
        STEP_LSC["staging.step_lsc"]
        STEP_NOTIFICATION_UTIL["staging.step_notification_util"]
        STEP_EXT_SDM["staging.step_ext_sdm"]
        STEP_HGNH["staging.step_hgnh"]
        STEP_SCREEN_UTIL["staging.step_screen_util"]
        STEP_STAND_REPORT_RECEIVER["staging.step_stand_report_receiver"]
        STEP_STAND_STEP_COUNTER["staging.step_stand_step_counter"]
        STEP_STAND_STEP_DATA_MANAGER["staging.step_stand_step_data_manager"]
        STEP_FLUSHABLE_STEP_DATA_CACHE["staging.step_flushable_step_data_cache"]

        HIH_HI_APP_UTIL["staging.hih_hi_app_util"]
        HIH_HI_SYNC_UTIL["staging.hih_hi_sync_util"]
        HIH_HI_SYNC_CONTROL["staging.hih_hi_sync_control"]
        HIH_HI_HEALTH_BINDER["staging.hih_hi_health_binder"]
        HIH_HI_HEALTH_DATA_INSERT_STORE["staging.hih_hi_health_data_insert_store"]
        HIH_HI_BROADCAST_UTIL["staging.hih_hi_broadcast_util"]

        HIH_LISTENER_MANAGER["staging.hih_listener_manager"]
        HIH_DATA_STAT_MANAGER["staging.hih_data_stat_manager"]

    end

    %% =========================
    %% COMMON
    %% =========================

    subgraph COMMON

        LOGGING["common.logging"]

        CHARGE_DATA["charge_data()"]
        DETECT_ARRIVE_TARDIVES["detect_arrive_tardives()"]

        TASK_CHARGE["TASK charge_into_stream"]
        TASK_ARRIVE["TASK arrive_tardives"]
        TASK_FINALIZE["TASK finalize_transformation"]

    end


    %% =========================
    %% PIPELINE
    %% =========================

    RAW_EVENTS --> EVENT_STREAM

    EVENT_STREAM --> TASK_CHARGE
    TASK_CHARGE --> CHARGE_DATA
    CHARGE_DATA --> DATA_TO_PROCESS

    DATA_TO_PROCESS --> TASK_ARRIVE
    TASK_ARRIVE --> DETECT_ARRIVE_TARDIVES
    DETECT_ARRIVE_TARDIVES --> ARRIVE_TARDIVES

    DATA_TO_PROCESS --> STEP_DATA_CACHE
    DATA_TO_PROCESS --> STEP_SP_UTILS
    DATA_TO_PROCESS --> STEP_LSC
    DATA_TO_PROCESS --> STEP_NOTIFICATION_UTIL
    DATA_TO_PROCESS --> STEP_EXT_SDM
    DATA_TO_PROCESS --> STEP_HGNH
    DATA_TO_PROCESS --> STEP_SCREEN_UTIL
    DATA_TO_PROCESS --> STEP_STAND_REPORT_RECEIVER
    DATA_TO_PROCESS --> STEP_STAND_STEP_COUNTER
    DATA_TO_PROCESS --> STEP_STAND_STEP_DATA_MANAGER
    DATA_TO_PROCESS --> STEP_FLUSHABLE_STEP_DATA_CACHE

    DATA_TO_PROCESS --> HIH_HI_APP_UTIL
    DATA_TO_PROCESS --> HIH_HI_SYNC_UTIL
    DATA_TO_PROCESS --> HIH_HI_SYNC_CONTROL
    DATA_TO_PROCESS --> HIH_HI_HEALTH_BINDER
    DATA_TO_PROCESS --> HIH_HI_HEALTH_DATA_INSERT_STORE
    DATA_TO_PROCESS --> HIH_HI_BROADCAST_UTIL

    DATA_TO_PROCESS --> HIH_LISTENER_MANAGER
    DATA_TO_PROCESS --> HIH_DATA_STAT_MANAGER

    TASK_FINALIZE --> PIPELINE_STATUS

    TASK_CHARGE --> LOGGING
    TASK_ARRIVE --> LOGGING
    TASK_FINALIZE --> LOGGING
```

# 🚀 Construction du pipeline

Nous allons maintenant déployer l'ensemble des composants Snowflake nécessaires au fonctionnement du pipeline.

```mermaid
flowchart LR

    A[File .log] --> B[Internal Stage]
    B --> C[Snowpipe]

    C --> D[raw.events]

    D --> E[raw.event_stream]

    E --> F[Task charge_into_stream]
    F --> G[raw.data_to_process]

    G --> H[Task arrive_tardives]
    H --> I[raw.arrive_tardives]

    G --> J[Task transformation]
    J --> K[staging.health_data]

    K --> L[Tasks métier]
    L --> M[logging]
```

L'ordre de création est important car certains objets dépendent des précédents.

## Création des roles
Script :

```
    grant_basic
```
Exécution :
```
snow --config-file ./config.toml sql -f  HealthApp/security/grants_basic.sql 
```

## Création de la db
Afin de respecter le principe du moindre privilège, les accès à la plateforme sont répartis entre plusieurs rôles ayant chacun une responsabilité spécifique.

Les rôles suivants sont créés :
- DEV_OPS_ROLE : déploiement des objets techniques (tables, stages, procédures, fonctions, pipes).
- ENGINEER_ROLE : accès en lecture aux données pour l'analyse et la validation.
- APP_ROLE : exécution des traitements automatisés avec les droits nécessaires sur les données et les tâches Snowflake.

Script :

```
    create-db
```
Exécution :
```
snow --config-file ./config.toml sql -f  HealthApp/ddl/create_db.sql
```

## Finalisation des GRANTS
Script :

```
    rbac.sql
```
Exécution :
```
snow --config-file ./config.toml sql -f  HealthApp/ddl/rbac.sql
```

## Création de table table RAW
Script :

```
    init.sql
```
Exécution :
```
snow --config-file ./config.toml sql --database HealthApp --warehouse my_wh --role dev_ops_role -f HealthApp/ddl/init.sql 
```

## Création du File Format
Les données mis à disposition sont sous 2 formats de donnée:
    -CSV
    -JSON

Script :

```
    file_format.sql
```
Exécution :
```
snow --config-file ./config.toml sql --database HealthApp --warehouse my_wh --role dev_ops_role -f HealthApp/ddl/file_format.sql
```

## Création des Stages
Les stages sont des espace de stockage interne temporaire permettant l'ingestion de donnée de façon plus facile

Script :

```
    stages.sql
```
Exécution :
```
snow --config-file ./config.toml sql --database HealthApp --warehouse my_wh --role dev_ops_role -f HealthApp/ddl/stages.sql 
```

## Création des snowpipes
le snowpipe nous permet d'avoir un chargement des données automatique quand il y a présence de nouveau fichiers dans les stages

Script :

```
    snow_pipes.sql
```
Exécution :
```
snow --config-file ./config.toml sql --database HealthApp --warehouse my_wh --role dev_ops_role -f HealthApp/ddl/snow_pipes.sql 
```

## Création des fonctions
Ce fichier sql regroupe toutes les fonctions utile pour la gestion des données

Script :

```
    functions.sql
```
Exécution :
```
snow --config-file ./config.toml sql --warehouse my_wh --role dev_ops_role --database HealthApp -f HealthApp/ddl/functions.sql 
```

## Création des procedures
Ce fichier sql regroupe toutes les procédures utilisées pour la gestion des données

Script :

```
    procedures.sql
```
Exécution :
```
snow --config-file ./config.toml sql --warehouse my_wh --role dev_ops_role --database HealthApp -f HealthApp/ddl/procedures.sql 
```

## Création des tables annexes
Ce fichier sql regroupe toutes les requetes SQL pouvant crééer nos tables

Script :

```
    create_tables.sql
```
Exécution :
```
snow --config-file ./config.toml sql --warehouse my_wh --role dev_ops_role --database HealthApp -f HealthApp/ddl/create_tables.sql
```

## Création du stream
Un Stream Snowflake est un mécanisme qui garde la trace des lignes ajoutées, modifiées ou supprimées dans une table afin de ne traiter que les changements au lieu de relire toute la table.
Script :

```
    streams.sql
```
Exécution :
```
snow --config-file ./config.toml sql --warehouse my_wh --role dev_ops_role --database HealthApp -f HealthApp/ddl/streams.sql
```

## Création des tasks
Les tâches sont un moyen puissant d’automatiser le traitement des données et d’optimiser les procédures commerciales sur votre pipeline de données.

Les tâches peuvent être exécutées à des heures programmées ou peuvent être déclenchées par des événements tels que l’arrivée de nouvelles données dans un flux.

Script :

```
    tasks.sql
```
Exécution :
```
snow --config-file ./config.toml sql --warehouse my_wh --role app_role --database HealthApp -f HealthApp/ddl/tasks.sql  
```

## Exécution des tasks

Script :

```
    init_tasks.sql
```
Exécution :
```
snow --config-file ./config.toml sql --warehouse my_wh --role app_role --database HealthApp -f HealthApp/ddl/init_tasks.sql  
```

## Ingestion des fichier dans les stages
```
snow --config-file ./config.toml stage copy ./HealthApp/data/test_last.log  @HealthApp.raw.internal_csv_stage --database HealthApp --role dev_ops_role
```
