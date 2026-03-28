import sqlite3, pandas
from sqlite3 import IntegrityError

# Fonction permettant de lire le fichier Excel des JO et d'insérer les données dans la base
def read_excel_file_V0(data: sqlite3.Connection, file):
    cursor = data.cursor()

    # Lecture et insertion des sportifs et des équipiers
    df_sportifs = pandas.read_excel(file, sheet_name='LesSportifsEQ')

    for _, row in df_sportifs.iterrows():
        numSp = int(row['numSp'])
        nomSp = str(row['nomSp'])
        prenomSp = str(row['prenomSp'])
        pays = str(row['pays'])
        categorieSp = str(row['categorieSp'])

        dateNaisSp = row['dateNaisSp']
        if pandas.isna(dateNaisSp):
            dateNaisSp = None
        else:
            dateNaisSp = pandas.to_datetime(dateNaisSp).date().isoformat()

        try:
            cursor.execute(
                """
                INSERT OR IGNORE INTO V0_LesSportifsEQ
                (numSp, nomSp, prenomSp, pays, categorieSp, dateNaisSp)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (numSp, nomSp, prenomSp, pays, categorieSp, dateNaisSp)
            )
        except IntegrityError as err:
            print(err)

        numEq = row.get('numEq')
        if pandas.notna(numEq):
            try:
                cursor.execute(
                    """
                    INSERT OR IGNORE INTO V0_LesEquipiers
                    (numSp, numEq)
                    VALUES (?, ?)
                    """,
                    (numSp, int(numEq))
                )
            except IntegrityError as err:
                print(err)

    # Lecture et insertion des épreuves et des disciplines
    df_epreuves = pandas.read_excel(file, sheet_name='LesEpreuves')

    for nomDi in df_epreuves['nomDi'].dropna().unique():
        try:
            cursor.execute(
                "INSERT OR IGNORE INTO V0_LesDisciplines (nomDi) VALUES (?)",
                (str(nomDi),)
            )
        except IntegrityError as err:
            print(err)

    for _, row in df_epreuves.iterrows():
        numEp = int(row['numEp'])
        nomEp = str(row['nomEp'])

        formeEp = str(row['formeEp'])
        if formeEp == "par equipe":
            formeEp_db = "equipe"
        elif formeEp == "par couple":
            formeEp_db = "couple"
        else:
            formeEp_db = formeEp

        categorieEp = str(row['categorieEp'])

        nbSportifsEp = row.get('nbSportifsEp', None)
        if pandas.isna(nbSportifsEp):
            nbSportifsEp = None
        else:
            nbSportifsEp = int(nbSportifsEp)

        dateEp = row.get('dateEp', None)
        if pandas.isna(dateEp):
            dateEp = None
        else:
            dateEp = pandas.to_datetime(dateEp).date().isoformat()

        nomDi = str(row['nomDi'])

        try:
            cursor.execute(
                """
                INSERT INTO V0_LesEpreuves
                (numEp, nomEp, formeEp, categorieEp, nbSportifsEp, dateEp, nomDi)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """,
                (numEp, nomEp, formeEp_db, categorieEp, nbSportifsEp, dateEp, nomDi)
            )
        except IntegrityError as err:
            print(err)

    # Lecture et insertion des inscriptions
    df_inscriptions = pandas.read_excel(file, sheet_name='LesInscriptions')

    for _, row in df_inscriptions.iterrows():
        numIn = int(row['numIn'])
        numEp = int(row['numEp'])

        try:
            cursor.execute(
                """
                INSERT INTO V0_LesInscriptions
                (numIn, numEp)
                VALUES (?, ?)
                """,
                (numIn, numEp)
            )
        except IntegrityError as err:
            print(err)

    # Lecture et insertion des résultats
    df_resultats = pandas.read_excel(file, sheet_name='LesResultats')

    for _, row in df_resultats.iterrows():
        numEp = int(row['numEp'])

        gold = row['gold']
        silver = row['silver']
        bronze = row['bronze']

        gold = None if pandas.isna(gold) else int(gold)
        silver = None if pandas.isna(silver) else int(silver)
        bronze = None if pandas.isna(bronze) else int(bronze)

        try:
            cursor.execute(
                """
                INSERT INTO V0_LesResultats
                (numEp, gold, silver, bronze)
                VALUES (?, ?, ?, ?)
                """,
                (numEp, gold, silver, bronze)
            )
        except IntegrityError as err:
            print(err)

