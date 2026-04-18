
/* -----------------
   ZADANIE 1
   ------------ */
CREATE DATABASE LINK dblinkFilia
    CONNECT TO RBDk_ST9 
    IDENTIFIED BY start123 
    USING 'baza11b';


/* --------------------------------
   ZADANIE 2
-------------------------------- */
SELECT * FROM kursanci@dblinkFilia;


/* ------------------
   ZADANIE 3
-------------------- */

CREATE OR REPLACE SYNONYM wykladowcySiedziba FOR wykladowcy;
CREATE OR REPLACE SYNONYM kursanciSiedziba   FOR kursanci;
CREATE OR REPLACE SYNONYM rodzajeSiedziba    FOR rodzaje;
CREATE OR REPLACE SYNONYM kursySiedziba      FOR kursy;

CREATE OR REPLACE SYNONYM wykladowcyFilia    FOR wykladowcy@dblinkFilia;
CREATE OR REPLACE SYNONYM kursanciFilia      FOR kursanci@dblinkFilia;
CREATE OR REPLACE SYNONYM rodzajeFilia       FOR rodzaje@dblinkFilia;
CREATE OR REPLACE SYNONYM kursyFilia         FOR kursy@dblinkFilia;


/* --------------------
   ZADANIE 4
-------- */

CREATE OR REPLACE VIEW kursanciAll AS
    SELECT imie, nazwisko 
    FROM kursanciSiedziba
    UNION
    SELECT imie, nazwisko 
    FROM kursanciFilia;

CREATE OR REPLACE VIEW wykladowcyAll AS
    SELECT imie, nazwisko 
    FROM wykladowcySiedziba
    UNION
    SELECT imie, nazwisko 
    FROM wykladowcyFilia;


/* -----------
   ZADANIE 5
------------- */

CREATE OR REPLACE VIEW kursyAll AS

    SELECT 
        r.nazwa                             AS nazwa_kursu,
        w.imie || ' ' || w.nazwisko         AS prowadzacy,
        COUNT(u.kursant_id)                 AS liczba_uczestnikow
    FROM kursySiedziba k
    INNER JOIN rodzajeSiedziba r    ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN wykladowcySiedziba w ON k.wykladowca_id = w.wykladowca_id
    LEFT JOIN umowy u               ON k.kurs_id = u.kurs_id
    GROUP BY r.nazwa, w.imie, w.nazwisko
    
    UNION
    

    SELECT 
        r.nazwa                             AS nazwa_kursu,
        w.imie || ' ' || w.nazwisko         AS prowadzacy,
        COUNT(u.kursant_id)                 AS liczba_uczestnikow
    FROM kursyFilia k
    INNER JOIN rodzajeFilia r       ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN wykladowcyFilia w    ON k.wykladowca_id = w.wykladowca_id
    LEFT JOIN umowy u               ON k.kurs_id = u.kurs_id
    GROUP BY r.nazwa, w.imie, w.nazwisko;


/* ---------
   ZADANIE 6
------------ */

SELECT SUM(przychod) AS laczny_przychod
FROM (
    SELECT r.cena * COUNT(u.kursant_id) AS przychod
    FROM kursySiedziba k
    INNER JOIN rodzajeSiedziba r ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN umowy u           ON k.kurs_id = u.kurs_id
    GROUP BY k.kurs_id, r.cena

    UNION ALL

    SELECT r.cena * COUNT(u.kursant_id) AS przychod
    FROM kursyFilia k
    INNER JOIN rodzajeFilia r    ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN umowy u           ON k.kurs_id = u.kurs_id
    GROUP BY k.kurs_id, r.cena
);


/* ------------------------------
   ZADANIE 7
----------------------------------------- */

SELECT SUM(koszt) AS laczne_koszty
FROM (
    SELECT (r.godz * w.stawka) AS koszt
    FROM kursySiedziba k
    INNER JOIN rodzajeSiedziba r    ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN wykladowcySiedziba w ON k.wykladowca_id = w.wykladowca_id

    UNION ALL

    SELECT (r.godz * w.stawka) AS koszt
    FROM kursyFilia k
    INNER JOIN rodzajeFilia r       ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN wykladowcyFilia w    ON k.wykladowca_id = w.wykladowca_id
);


/* --------------------------------
   ZADANIE 8
-------------------------------- */

SELECT 
    nazwa_kursu,
    prowadzacy,
    przychod,
    koszt,
    (przychod - koszt) AS zysk_strata
FROM (
    SELECT 
        r.nazwa                             AS nazwa_kursu,
        w.imie || ' ' || w.nazwisko         AS prowadzacy,
        (COUNT(u.kursant_id) * r.cena)      AS przychod,
        (r.godz * w.stawka)                 AS koszt
    FROM kursySiedziba k
    INNER JOIN rodzajeSiedziba r    ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN wykladowcySiedziba w ON k.wykladowca_id = w.wykladowca_id
    INNER JOIN umowy u              ON k.kurs_id = u.kurs_id
    GROUP BY r.nazwa, w.imie, w.nazwisko, r.cena, r.godz, w.stawka

    UNION ALL

    SELECT 
        r.nazwa                             AS nazwa_kursu,
        w.imie || ' ' || w.nazwisko         AS prowadzacy,
        (COUNT(u.kursant_id) * r.cena)      AS przychod,
        (r.godz * w.stawka)                 AS koszt
    FROM kursyFilia k
    INNER JOIN rodzajeFilia r       ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN wykladowcyFilia w    ON k.wykladowca_id = w.wykladowca_id
    INNER JOIN umowy u              ON k.kurs_id = u.kurs_id
    GROUP BY r.nazwa, w.imie, w.nazwisko, r.cena, r.godz, w.stawka
)
ORDER BY nazwa_kursu ASC;


/* ----------------------
   ZADANIE 9
--------------------------- */

SELECT SUM(przychod - koszt) AS laczny_zysk_strata
FROM (
    SELECT 
        (COUNT(u.kursant_id) * r.cena)  AS przychod,
        (r.godz * w.stawka)             AS koszt
    FROM kursySiedziba k
    INNER JOIN rodzajeSiedziba r    ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN wykladowcySiedziba w ON k.wykladowca_id = w.wykladowca_id
    INNER JOIN umowy u              ON k.kurs_id = u.kurs_id
    GROUP BY k.kurs_id, r.cena, r.godz, w.stawka

    UNION ALL

    SELECT 
        (COUNT(u.kursant_id) * r.cena)  AS przychod,
        (r.godz * w.stawka)             AS koszt
    FROM kursyFilia k
    INNER JOIN rodzajeFilia r       ON k.rodzaj_id = r.rodzaj_id
    INNER JOIN wykladowcyFilia w    ON k.wykladowca_id = w.wykladowca_id
    INNER JOIN umowy u              ON k.kurs_id = u.kurs_id
    GROUP BY k.kurs_id, r.cena, r.godz, w.stawka
);