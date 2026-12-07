CREATE TABLE faj
(
  faj_id   INT          NOT NULL,
  faj_nev  VARCHAR2(30) NOT NULL,
  PRIMARY KEY (faj_id),
  UNIQUE (faj_nev)
);

CREATE TABLE gondozo
(
  gondozo_id       INT          NOT NULL,
  nev              VARCHAR2(60) NOT NULL,
  belepes_datuma   DATE         NOT NULL,
  PRIMARY KEY (gondozo_id)
);

CREATE TABLE gazdi
(
  gazdi_id       INT           NOT NULL,
  nev            VARCHAR2(60)  NOT NULL,
  email          VARCHAR2(100),                -- opcionális (O)
  varos          VARCHAR2(40)  NOT NULL,       -- a lakcím összetett attribútum
  utca_hazszam   VARCHAR2(60)  NOT NULL,       -- komponenseire bontva
  PRIMARY KEY (gazdi_id),
  UNIQUE (email)                               -- egyedi (U), több NULL megengedett
);

CREATE TABLE gazdi_telefon                     -- többértékű attribútum külön táblában
(
  gazdi_id     INT          NOT NULL,
  telefonszam  VARCHAR2(20) NOT NULL,
  PRIMARY KEY (gazdi_id, telefonszam),
  FOREIGN KEY (gazdi_id) REFERENCES gazdi(gazdi_id)
);

CREATE TABLE allat
(
  allat_id          INT          NOT NULL,
  nev               VARCHAR2(40) NOT NULL,
  nem               CHAR(1)      NOT NULL CHECK (nem IN ('H', 'N')),   -- H = hím, N = nőstény
  szuletesi_ev      INT          NOT NULL CHECK (szuletesi_ev BETWEEN 1990 AND 2100),
  chip_szam         CHAR(15),                                         -- opcionális (O), egyedi (U)
  befogadas_datuma  DATE         NOT NULL,
  faj_id            INT          NOT NULL,
  gondozo_id        INT          NOT NULL,
  PRIMARY KEY (allat_id),
  UNIQUE (chip_szam),
  FOREIGN KEY (faj_id)     REFERENCES faj(faj_id),
  FOREIGN KEY (gondozo_id) REFERENCES gondozo(gondozo_id)
);

CREATE TABLE oltas                             -- gyenge egyed: az állat nélkül nem létezik
(
  allat_id     INT          NOT NULL,
  sorszam      INT          NOT NULL CHECK (sorszam > 0),              -- részleges kulcs
  oltas_tipus  VARCHAR2(40) NOT NULL,
  datum        DATE         NOT NULL,
  PRIMARY KEY (allat_id, sorszam),
  FOREIGN KEY (allat_id) REFERENCES allat(allat_id) ON DELETE CASCADE
);

CREATE TABLE orokbefogadas                     -- N:M kapcsolótábla saját attribútumokkal
(
  allat_id  INT  NOT NULL,
  gazdi_id  INT  NOT NULL,
  datum     DATE NOT NULL,
  dij       INT  DEFAULT 0 NOT NULL CHECK (dij >= 0),                  -- Ft
  PRIMARY KEY (allat_id, gazdi_id),
  FOREIGN KEY (allat_id) REFERENCES allat(allat_id),
  FOREIGN KEY (gazdi_id) REFERENCES gazdi(gazdi_id)
);
