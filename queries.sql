-- =====================================================================
-- SQL lekérdezések - Állatmenhely adatbázis (Oracle APEX)
-- =====================================================================

-- 1. Szelekció + rendezés: a 2020-nál később született állatok névsorban
SELECT nev, szuletesi_ev
FROM allat
WHERE szuletesi_ev > 2020
ORDER BY nev;

-- 2. Összekapcsolás (INNER JOIN, 3 tábla): állat, faj, felelős gondozó
SELECT a.nev AS allat, f.faj_nev AS faj, g.nev AS gondozo
FROM allat a
INNER JOIN faj f     ON a.faj_id = f.faj_id
INNER JOIN gondozo g ON a.gondozo_id = g.gondozo_id
ORDER BY a.nev;

-- 3. LEFT JOIN + GROUP BY: fajonként az állatok száma (a 0 is látszik)
SELECT f.faj_nev, COUNT(a.allat_id) AS db
FROM faj f
LEFT JOIN allat a ON f.faj_id = a.faj_id
GROUP BY f.faj_id, f.faj_nev
ORDER BY db DESC, f.faj_nev;

-- 4. HAVING: azok a gondozók, akikhez legalább 3 állat tartozik
SELECT g.nev, COUNT(*) AS allatok_szama
FROM gondozo g
INNER JOIN allat a ON g.gondozo_id = a.gondozo_id
GROUP BY g.gondozo_id, g.nev
HAVING COUNT(*) >= 3;

-- 5. Anti-join (LEFT JOIN ... IS NULL): gazdára váró állatok
SELECT a.nev, a.befogadas_datuma
FROM allat a
LEFT JOIN orokbefogadas o ON a.allat_id = o.allat_id
WHERE o.allat_id IS NULL;

-- 6. Beágyazott lekérdezés (skalár): az átlagnál drágább örökbefogadások
SELECT a.nev AS allat, g.nev AS gazdi, o.dij
FROM orokbefogadas o
INNER JOIN allat a ON o.allat_id = a.allat_id
INNER JOIN gazdi g ON o.gazdi_id = g.gazdi_id
WHERE o.dij > (SELECT AVG(dij) FROM orokbefogadas)
ORDER BY o.dij DESC, a.nev;

-- 7. EXISTS: azok az állatok, amelyek kaptak veszettség elleni oltást
SELECT a.nev
FROM allat a
WHERE EXISTS (SELECT 1
              FROM oltas o
              WHERE o.allat_id = a.allat_id
                AND o.oltas_tipus = 'Veszettség')
ORDER BY a.nev;

-- 8. Többértékű attribútum: azok a gazdik, akiknek több telefonszáma van
SELECT g.nev, COUNT(t.telefonszam) AS telefonszamok
FROM gazdi g
INNER JOIN gazdi_telefon t ON g.gazdi_id = t.gazdi_id
GROUP BY g.gazdi_id, g.nev
HAVING COUNT(*) > 1;

-- 9. Legtöbb oltással rendelkező állat (csak a legelső sor)
SELECT a.nev, COUNT(*) AS oltasok_szama
FROM allat a
INNER JOIN oltas o ON a.allat_id = o.allat_id
GROUP BY a.allat_id, a.nev
ORDER BY oltasok_szama DESC
FETCH FIRST 1 ROWS ONLY;

-- 10. Mintakeresés + összetett feltétel: miskolci gazdik, akiknek van e-mail címük
SELECT nev, email, varos
FROM gazdi
WHERE varos = 'Miskolc' AND email IS NOT NULL;

-- 11. Nézet (VIEW): gondozónként az állatok száma és a legutóbbi befogadás dátuma
CREATE OR REPLACE VIEW v_gondozo_osszegzo AS
SELECT g.gondozo_id,
       g.nev,
       COUNT(a.allat_id)          AS allatok_szama,
       MAX(a.befogadas_datuma)    AS utolso_befogadas
FROM gondozo g
LEFT JOIN allat a ON g.gondozo_id = a.gondozo_id
GROUP BY g.gondozo_id, g.nev;

SELECT * FROM v_gondozo_osszegzo ORDER BY allatok_szama DESC;

-- 12. DML / DDL példák
INSERT INTO faj (faj_id, faj_nev) VALUES (6, 'Teknős');

UPDATE orokbefogadas SET dij = dij * 1.1 WHERE dij > 0;           -- 10% díjemelés

DELETE FROM faj WHERE faj_id NOT IN (SELECT DISTINCT faj_id FROM allat);  -- használaton kívüli fajok

ALTER TABLE allat ADD szin VARCHAR2(30);
