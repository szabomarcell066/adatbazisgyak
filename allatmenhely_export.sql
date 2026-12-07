-- =====================================================================
-- Adatbázis: Állatmenhely nyilvántartó rendszer (allatmenhely)
-- Tárgy: Adatbáziskezelés 1 - beadandó
-- Cél DBMS: Oracle (Oracle APEX - SQL Workshop / SQL Scripts)
-- Tartalom: törlés (opcionális), táblák létrehozása, adatfeltöltés
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0. Takarítás (újrafuttatáshoz; a hivatkozó táblákat kell előbb törölni)
--    Első futtatáskor ezek hibát adnak, ez nem gond - vagy kommentezd ki.
-- ---------------------------------------------------------------------
-- DROP TABLE orokbefogadas;
-- DROP TABLE gazdi_telefon;
-- DROP TABLE oltas;
-- DROP TABLE allat;
-- DROP TABLE gazdi;
-- DROP TABLE gondozo;
-- DROP TABLE faj;

-- ---------------------------------------------------------------------
-- 1. Táblák létrehozása (a hivatkozott táblák előbb készülnek el)
-- ---------------------------------------------------------------------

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

-- ---------------------------------------------------------------------
-- 2. Adatfeltöltés (a szülő táblák előbb, a hivatkozók később)
-- ---------------------------------------------------------------------

-- faj
INSERT INTO faj (faj_id, faj_nev) VALUES (1, 'Kutya');
INSERT INTO faj (faj_id, faj_nev) VALUES (2, 'Macska');
INSERT INTO faj (faj_id, faj_nev) VALUES (3, 'Nyúl');
INSERT INTO faj (faj_id, faj_nev) VALUES (4, 'Papagáj');
INSERT INTO faj (faj_id, faj_nev) VALUES (5, 'Hörcsög');

-- gondozo
INSERT INTO gondozo (gondozo_id, nev, belepes_datuma) VALUES (1, 'Kiss Réka',   DATE '2019-03-01');
INSERT INTO gondozo (gondozo_id, nev, belepes_datuma) VALUES (2, 'Tóth Gergő',  DATE '2021-06-15');
INSERT INTO gondozo (gondozo_id, nev, belepes_datuma) VALUES (3, 'Szabó Nóra',  DATE '2022-09-01');
INSERT INTO gondozo (gondozo_id, nev, belepes_datuma) VALUES (4, 'Varga Ádám',  DATE '2023-02-10');

-- gazdi
INSERT INTO gazdi (gazdi_id, nev, email, varos, utca_hazszam) VALUES (1, 'Nagy Péter',    'nagy.peter@example.com',    'Miskolc',  'Széchenyi út 45.');
INSERT INTO gazdi (gazdi_id, nev, email, varos, utca_hazszam) VALUES (2, 'Kovács Anna',   NULL,                        'Budapest', 'Fő utca 12.');
INSERT INTO gazdi (gazdi_id, nev, email, varos, utca_hazszam) VALUES (3, 'Szabó Eszter',  'szabo.eszter@example.com',  'Debrecen', 'Piac utca 8.');
INSERT INTO gazdi (gazdi_id, nev, email, varos, utca_hazszam) VALUES (4, 'Tóth Bence',    'toth.bence@example.com',    'Miskolc',  'Kossuth utca 3.');
INSERT INTO gazdi (gazdi_id, nev, email, varos, utca_hazszam) VALUES (5, 'Horváth Lili',  'horvath.lili@example.com',  'Eger',     'Dobó tér 7.');

-- gazdi_telefon
INSERT INTO gazdi_telefon (gazdi_id, telefonszam) VALUES (1, '+36301112233');
INSERT INTO gazdi_telefon (gazdi_id, telefonszam) VALUES (1, '+36209998877');
INSERT INTO gazdi_telefon (gazdi_id, telefonszam) VALUES (2, '+36704445566');
INSERT INTO gazdi_telefon (gazdi_id, telefonszam) VALUES (3, '+36305554433');
INSERT INTO gazdi_telefon (gazdi_id, telefonszam) VALUES (4, '+36201234567');
INSERT INTO gazdi_telefon (gazdi_id, telefonszam) VALUES (5, '+36307778899');
INSERT INTO gazdi_telefon (gazdi_id, telefonszam) VALUES (5, '+36703332211');

-- allat
INSERT INTO allat (allat_id, nev, nem, szuletesi_ev, chip_szam, befogadas_datuma, faj_id, gondozo_id) VALUES (1, 'Bodri',  'H', 2019, '900000000000001', DATE '2023-03-12', 1, 1);
INSERT INTO allat (allat_id, nev, nem, szuletesi_ev, chip_szam, befogadas_datuma, faj_id, gondozo_id) VALUES (2, 'Cirmi',  'N', 2021, '900000000000002', DATE '2023-05-20', 2, 1);
INSERT INTO allat (allat_id, nev, nem, szuletesi_ev, chip_szam, befogadas_datuma, faj_id, gondozo_id) VALUES (3, 'Rex',    'H', 2018, '900000000000003', DATE '2022-11-02', 1, 2);
INSERT INTO allat (allat_id, nev, nem, szuletesi_ev, chip_szam, befogadas_datuma, faj_id, gondozo_id) VALUES (4, 'Luna',   'N', 2022, NULL,              DATE '2024-01-15', 2, 2);
INSERT INTO allat (allat_id, nev, nem, szuletesi_ev, chip_szam, befogadas_datuma, faj_id, gondozo_id) VALUES (5, 'Nyuszi', 'H', 2023, NULL,              DATE '2024-04-08', 3, 3);
INSERT INTO allat (allat_id, nev, nem, szuletesi_ev, chip_szam, befogadas_datuma, faj_id, gondozo_id) VALUES (6, 'Kokó',   'H', 2019, NULL,              DATE '2024-06-30', 4, 3);
INSERT INTO allat (allat_id, nev, nem, szuletesi_ev, chip_szam, befogadas_datuma, faj_id, gondozo_id) VALUES (7, 'Buksi',  'H', 2020, '900000000000007', DATE '2024-09-10', 1, 1);
INSERT INTO allat (allat_id, nev, nem, szuletesi_ev, chip_szam, befogadas_datuma, faj_id, gondozo_id) VALUES (8, 'Mici',   'N', 2024, NULL,              DATE '2025-02-18', 2, 2);

-- oltas
INSERT INTO oltas (allat_id, sorszam, oltas_tipus, datum) VALUES (1, 1, 'Veszettség',  DATE '2023-03-20');
INSERT INTO oltas (allat_id, sorszam, oltas_tipus, datum) VALUES (1, 2, 'Parvo',       DATE '2023-04-10');
INSERT INTO oltas (allat_id, sorszam, oltas_tipus, datum) VALUES (2, 1, 'Veszettség',  DATE '2023-06-01');
INSERT INTO oltas (allat_id, sorszam, oltas_tipus, datum) VALUES (3, 1, 'Veszettség',  DATE '2022-11-10');
INSERT INTO oltas (allat_id, sorszam, oltas_tipus, datum) VALUES (3, 2, 'Parvo',       DATE '2022-12-01');
INSERT INTO oltas (allat_id, sorszam, oltas_tipus, datum) VALUES (3, 3, 'Szopornyica', DATE '2023-01-05');
INSERT INTO oltas (allat_id, sorszam, oltas_tipus, datum) VALUES (4, 1, 'Macskanátha', DATE '2024-02-01');
INSERT INTO oltas (allat_id, sorszam, oltas_tipus, datum) VALUES (7, 1, 'Veszettség',  DATE '2024-09-20');

-- orokbefogadas
INSERT INTO orokbefogadas (allat_id, gazdi_id, datum, dij) VALUES (1, 1, DATE '2023-04-15', 5000);
INSERT INTO orokbefogadas (allat_id, gazdi_id, datum, dij) VALUES (2, 2, DATE '2023-07-01', 3000);
INSERT INTO orokbefogadas (allat_id, gazdi_id, datum, dij) VALUES (3, 3, DATE '2023-02-20', 4000);
INSERT INTO orokbefogadas (allat_id, gazdi_id, datum, dij) VALUES (4, 5, DATE '2024-03-01', 3000);
INSERT INTO orokbefogadas (allat_id, gazdi_id, datum, dij) VALUES (5, 1, DATE '2024-05-10', 2500);
INSERT INTO orokbefogadas (allat_id, gazdi_id, datum, dij) VALUES (7, 4, DATE '2024-10-05', 5000);

COMMIT;
