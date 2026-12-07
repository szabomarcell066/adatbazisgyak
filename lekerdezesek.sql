-- 1. A 2020-nál később született állatok névsorban
SELECT nev, szuletesi_ev
FROM allat
WHERE szuletesi_ev > 2020
ORDER BY nev;

-- 2. 3 tábla: állat, faj, felelős gondozó
SELECT allat.nev, faj.faj_nev, gondozo.nev
FROM allat
INNER JOIN faj     ON allat.faj_id = faj.faj_id
INNER JOIN gondozo ON allat.gondozo_id = gondozo.gondozo_id
ORDER BY allat.nev;

-- 3. Fajonként az állatok száma (a 0 is látszik)
SELECT faj.faj_nev, COUNT(allat.allat_id)
FROM faj
LEFT JOIN allat ON faj.faj_id = allat.faj_id
GROUP BY faj.faj_id, faj.faj_nev
ORDER BY COUNT(allat.allat_id) DESC, faj.faj_nev;

-- 4. Azok a gondozók, akikhez legalább 3 állat tartozik
SELECT gondozo.nev, COUNT(*)
FROM gondozo
INNER JOIN allat ON gondozo.gondozo_id = allat.gondozo_id
GROUP BY gondozo.gondozo_id, gondozo.nev
HAVING COUNT(*) >= 3;

-- 5. Gazdára váró állatok
SELECT allat.nev, allat.befogadas_datuma
FROM allat
LEFT JOIN orokbefogadas ON allat.allat_id = orokbefogadas.allat_id
WHERE orokbefogadas.allat_id IS NULL;

-- 6. Az átlagnál drágább örökbefogadások
SELECT allat.nev, gazdi.nev, orokbefogadas.dij
FROM orokbefogadas
INNER JOIN allat ON orokbefogadas.allat_id = allat.allat_id
INNER JOIN gazdi ON orokbefogadas.gazdi_id = gazdi.gazdi_id
WHERE orokbefogadas.dij > (SELECT AVG(dij) FROM orokbefogadas)
ORDER BY orokbefogadas.dij DESC, allat.nev;
