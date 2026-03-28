# Gestion des Jeux Olympiques

Ce projet est une application Python permettant de gérer et d'interroger une base de données SQLite sur les Jeux Olympiques, avec des données extraites à partir d'un fichier Excel.

## Fonctionnalités

Le programme principal (`main.py`) propose un menu interactif offrant les actions suivantes :
- Création de la base de données avec les tables, vues et triggers associés (via des scripts SQL).
- Insertion des données extraites du fichier d'origine `data/LesJO.xlsx` grâce à un extracteur Excel.
- Suppression complète de la base de données existante.
- Exécution de requêtes de test (ex: Liste des épreuves de Ski alpin).

## Architecture du projet

- `main.py` : Point d'entrée de l'application.
- `actions/` : Contient la logique pour interagir avec la base de données (`database_functions.py` et `database_queries.py`).
- `data/` : Contient les scripts SQL de création/suppression de la base (`v0_createDB.sql`, `v0_deleteDB.sql`, `triggers.sql`, `views.sql`) ainsi que les données Excel `LesJO.xlsx`.
- `utils/` : Contient les outils annexes comme le connecteur de la base de données et le script d'extraction (`excel_extractor.py`, `db.py`).

## Diagramme UML

Le modèle de données est illustré par le diagramme UML ci-dessous :

![Diagramme UML](image.png)

## Installation et Utilisation

1. Assurez-vous d'avoir Python 3.x installé.
2. Lancez le programme depuis votre terminal :

```bash
python main.py
```

3. Suivez les instructions à l'écran pour gérer la base de données et exécuter des requêtes.
