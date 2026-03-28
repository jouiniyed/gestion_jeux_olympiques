DROP VIEW IF EXISTS ClassementPays;
DROP VIEW IF EXISTS AgeMoyenEquipesOr;
DROP VIEW IF EXISTS LesNbsEquipiers;
DROP VIEW IF EXISTS LesAgesSportifs;

CREATE VIEW LesAgesSportifs AS 
SELECT numSp, nomSp, prenomSp, pays, categorieSp, dateNaisSp, strftime('%Y', 'now') - dateNaisSp AS ageSp 
FROM V0_LesSportifsEQ;

CREATE VIEW LesNbsEquipiers AS
SELECT numEq, COUNT(numSp) AS nbEquipiersEq
FROM V0_LesEquipiers
GROUP BY numEq;

CREATE VIEW AgeMoyenEquipesOr AS
SELECT numEq, AVG(ageSp) AS ageMoyen
FROM V0_LesEquipiers
JOIN LesAgesSportifs USING(numSp)
JOIN V0_LesResultats ON(numEq = gold)
GROUP BY numEq;


CREATE VIEW ClassementPays AS
SELECT pays, SUM(nbOr)     AS nbOr, SUM(nbArgent) AS nbArgent, SUM(nbBronze) AS nbBronze
FROM (
    -- médailles d'or : individus
    SELECT DISTINCT S.pays, R.numEp, 1 AS nbOr, 0 AS nbArgent, 0 AS nbBronze
    FROM V0_LesResultats R
    JOIN V0_LesSportifsEQ S ON R.gold = S.numSp
    UNION
    -- médailles d'or : équipes
    SELECT DISTINCT S.pays, R.numEp, 1 AS nbOr, 0 AS nbArgent, 0 AS nbBronze
    FROM V0_LesResultats R
    JOIN V0_LesEquipiers E ON R.gold = E.numEq
    JOIN V0_LesSportifsEQ S ON E.numSp = S.numSp

    UNION

    -- médailles d'argent : individus 
    SELECT DISTINCT S.pays, R.numEp, 0 AS nbOr, 1 AS nbArgent, 0 AS nbBronze
    FROM V0_LesResultats R
    JOIN V0_LesSportifsEQ S ON R.silver = S.numSp
    UNION
    -- médailles d'argent : équipes
    SELECT DISTINCT S.pays, R.numEp, 0 AS nbOr, 1 AS nbArgent, 0 AS nbBronze
    FROM V0_LesResultats R
    JOIN V0_LesEquipiers E ON R.silver = E.numEq
    JOIN V0_LesSportifsEQ S ON E.numSp = S.numSp

    UNION

    -- médailles de bronze : individus
    SELECT DISTINCT S.pays, R.numEp, 0 AS nbOr, 0 AS nbArgent, 1 AS nbBronze
    FROM V0_LesResultats R
    JOIN V0_LesSportifsEQ S ON R.bronze = S.numSp
    UNION
    -- médailles de bronze : équipes
    SELECT DISTINCT S.pays, R.numEp, 0 AS nbOr, 0 AS nbArgent, 1 AS nbBronze
    FROM V0_LesResultats R
    JOIN V0_LesEquipiers E ON R.bronze = E.numEq
    JOIN V0_LesSportifsEQ S ON E.numSp = S.numSp
) M
GROUP BY pays
ORDER BY (SUM(nbOr) + SUM(nbArgent) + SUM(nbBronze)) DESC;