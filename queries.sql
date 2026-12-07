-- 1. A 2020-nál később született állatok névsorban
SELECT nev, szuletesi_ev
FROM allat
WHERE szuletesi_ev > 2020
ORDER BY nev;

-- 2. 3 tábla: állat, faj, felelős gondozó
SELECT a.nev AS allat, f.faj_nev AS faj, g.nev AS gondozo
FROM allat a
INNER JOIN faj f     ON a.faj_id = f.faj_id
INNER JOIN gondozo g ON a.gondozo_id = g.gondozo_id
ORDER BY a.nev;

-- 3. Fajonként az állatok száma (a 0 is látszik)
SELECT f.faj_nev, COUNT(a.allat_id) AS db
FROM faj f
LEFT JOIN allat a ON f.faj_id = a.faj_id
GROUP BY f.faj_id, f.faj_nev
ORDER BY db DESC, f.faj_nev;

-- 4. Azok a gondozók, akikhez legalább 3 állat tartozik
SELECT g.nev, COUNT(*) AS allatok_szama
FROM gondozo g
INNER JOIN allat a ON g.gondozo_id = a.gondozo_id
GROUP BY g.gondozo_id, g.nev
HAVING COUNT(*) >= 3;

-- 5. Gazdára váró állatok
SELECT a.nev, a.befogadas_datuma
FROM allat a
LEFT JOIN orokbefogadas o ON a.allat_id = o.allat_id
WHERE o.allat_id IS NULL;

-- 6. Az átlagnál drágább örökbefogadások
SELECT a.nev AS allat, g.nev AS gazdi, o.dij
FROM orokbefogadas o
INNER JOIN allat a ON o.allat_id = a.allat_id
INNER JOIN gazdi g ON o.gazdi_id = g.gazdi_id
WHERE o.dij > (SELECT AVG(dij) FROM orokbefogadas)
ORDER BY o.dij DESC, a.nev;

