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

## Gestion des Roles et des GRANT

```
create role if not exists dev_sec_ops_role;
GRANT ROLE dev_sec_ops_role TO USER serviermannier;
GRANT USAGE ON DATABASE HeathApp TO ROLE dev_sec_ops_role;

USE SECONDARY ROLES NONE;
ALTER USER serviermannier
SET default_secondary_roles= ();

GRANT CREATE DATABASE ON ACCOUNT TO ROLE dev_sec_ops_role;
GRANT CREATE ROLE ON ACCOUNT TO ROLE  dev_sec_ops_role;
GRANT CREATE USER ON ACCOUNT TO ROLE  dev_sec_ops_role;
GRANT CREATE WAREHOUSE ON ACCOUNT TO ROLE dev_sec_ops_role;
GRANT EXECUTE TASK ON ACCOUNT TO ROLE dev_sec_ops_role WITH GRANT OPTION;
GRANT MANAGE GRANTS ON ACCOUNT TO ROLE dev_sec_ops_role;
CREATE OR REPLACE WAREHOUSE my_wh WITH WAREHOUSE_SIZE='X-SMALL' 
INITIALLY_SUSPENDED=TRUE;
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
