DROP TRIGGER IF EXISTS TR_Check_NumIn_Inscription;
DROP TRIGGER IF EXISTS TR_Min3InscriptionsParEpreuve;
DROP TRIGGER IF EXISTS TR_Min2SportifsParEquipe;
DROP TRIGGER IF EXISTS TR_Individuelle_Pas_Equipe;
DROP TRIGGER IF EXISTS TR_Equipe_Que_Equipes;

-- Vérifie que numIn référence soit un sportif soit une équipe
CREATE TRIGGER TR_Check_NumIn_Inscription
BEFORE INSERT ON V0_LesInscriptions
WHEN NOT EXISTS (
        SELECT * 
        FROM V0_LesSportifsEQ 
        WHERE numSp = NEW.numIn
     )
  AND NOT EXISTS (
        SELECT * 
        FROM V0_LesEquipiers
        WHERE numEq = NEW.numIn
     )
BEGIN
    SELECT RAISE(ABORT, 'numIn doit référencer un sportif (numSp) ou une équipe (numEq)');
END;
/

-- Au moins trois inscriptions par épreuve (ou 0 -voir UML-)
CREATE TRIGGER TR_Min3InscriptionsParEpreuve
BEFORE DELETE ON V0_LesInscriptions
WHEN (SELECT COUNT(*) 
      FROM V0_LesInscriptions 
      WHERE numEp = OLD.numEp) <= 3
BEGIN
    SELECT RAISE(ABORT, 'Une épreuve doit avoir au moins trois inscriptions');
END;
/

-- Au moins deux sportifs par équipe
CREATE TRIGGER TR_Min2SportifsParEquipe
BEFORE DELETE ON V0_LesEquipiers
WHEN (SELECT COUNT(*) 
      FROM V0_LesEquipiers 
      WHERE numEq = OLD.numEq) <= 2
BEGIN
    SELECT RAISE(ABORT, 'Une equipe doit avoir au moins deux sportifs');
END;
/

-- Une épreuve individuelle n'admet que des sportifs (pas d'équipe)
CREATE TRIGGER TR_Individuelle_Pas_Equipe
BEFORE INSERT ON V0_LesInscriptions
WHEN EXISTS (
    SELECT *
    FROM V0_LesEpreuves E
    JOIN V0_LesEquipiers Eq ON Eq.numEq = NEW.numIn AND E.numEp = NEW.numEp
    WHERE E.formeEp = 'individuelle'
)
BEGIN
    SELECT RAISE(ABORT, 'Une epreuve individuelle admet que des sportifs');
END;
/

-- Une épreuve par équipe n'admet que des équipes (pas de sportifs seuls)
CREATE TRIGGER TR_Equipe_Que_Equipes
BEFORE INSERT ON V0_LesInscriptions
WHEN EXISTS (
    SELECT *
    FROM V0_LesEpreuves E
    WHERE E.numEp = NEW.numEp
      AND E.formeEp = 'equipe'
)
AND NOT EXISTS (
    SELECT *
    FROM V0_LesEquipiers Eq
    WHERE Eq.numEq = NEW.numIn
)
BEGIN
    SELECT RAISE(ABORT, 'Une epreuve par equipe admet que des equipes');
END;
/


