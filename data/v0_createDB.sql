PRAGMA foreign_keys = ON;

CREATE TABLE V0_LesDisciplines
(
  nomDi TEXT,
  CONSTRAINT DI_PK PRIMARY KEY(nomDi)
);

CREATE TABLE V0_LesSportifsEQ
(
  numSp INTEGER,
  nomSp TEXT,
  prenomSp TEXT,
  pays TEXT,
  categorieSp TEXT,
  dateNaisSp TEXT,
  CONSTRAINT SP_PK PRIMARY KEY(numSp),
  CONSTRAINT SP_UK UNIQUE(nomSp,prenomSp),
  CONSTRAINT SP_CK1 CHECK(numSp BETWEEN 1000 AND 1500),
  CONSTRAINT SP_CK2 CHECK(categorieSP IN ('feminin','masculin'))
);

CREATE TABLE V0_LesEpreuves
(
  numEp INTEGER,
  nomEp TEXT,
  formeEp TEXT,
  categorieEp TEXT,
  nbSportifsEp INTEGER,
  dateEp TEXT,
  nomDi TEXT NOT NULL,
  CONSTRAINT EP_PK PRIMARY KEY (numEp),
  CONSTRAINT EP_CK1 CHECK (formeEp IN ('individuelle','equipe','couple')),
  CONSTRAINT EP_CK2 CHECK (categorieEp IN ('feminin','masculin','mixte')),
  CONSTRAINT EP_CK3 CHECK (numEp > 0), 
  CONSTRAINT EP_CK4 CHECK (nbSportifsEp > 0), 
  CONSTRAINT EP_FK FOREIGN KEY (nomDi) REFERENCES V0_LesDisciplines(nomDi)
);

CREATE TABLE V0_LesEquipiers
(
  numSp INTEGER,
  numEq INTEGER,
  CONSTRAINT EQ_PK PRIMARY KEY(numSp,numEq),
  CONSTRAINT EQ_FK FOREIGN KEY(numSp) REFERENCES V0_LesSportifsEQ(numSp),
  CONSTRAINT EQ_CK CHECK(numEq BETWEEN 1 AND 100)
);

CREATE TABLE V0_LesInscriptions
(
  numIn INTEGER,
  numEp INTEGER,
  CONSTRAINT IN_PK PRIMARY KEY(numIn,numEp),
  CONSTRAINT IN_FK FOREIGN KEY(numEp) REFERENCES V0_LesEpreuves(numEp)
  -- numIn peut référencer soit un sportif soit une équipe
  -- cette contrainte ne peut pas être imposée par une FK
  -- elle devra être contrôlée par un TRIGGER
);

CREATE TABLE V0_LesResultats 
(
  numEp INTEGER,
  gold INTEGER,
  silver INTEGER,
  bronze INTEGER,
  CONSTRAINT RE_PK PRIMARY KEY(numEp),
  CONSTRAINT RE_FK_GOLD FOREIGN KEY (gold,numEp) REFERENCES V0_LesInscriptions(numIn,numEp),
  CONSTRAINT RE_FK_SILVER FOREIGN KEY (silver,numEp) REFERENCES V0_LesInscriptions(numIn,numEp),
  CONSTRAINT RE_FK_BRONZE FOREIGN KEY (bronze,numEp) REFERENCES V0_LesInscriptions(numIn,numEp),
  -- un participant ne peut gagner qu'une medaille dans une epreuve donnée 
  CONSTRAINT RE_CK1 CHECK(gold <> silver AND gold <> bronze AND silver <> bronze),
  -- si une médaille est attribuée, celles de rang supérieur le sont aussi.
  CONSTRAINT RE_CK2 CHECK(
    (bronze IS NULL OR (silver IS NOT NULL AND gold IS NOT NULL)) 
    AND 
    (silver IS NULL OR gold IS NOT NULL)
  )
);






