-- zadanie 1
set SERVEROUTPUT on;

declare
v_kursanci number;
  v_kursy  NUMBER;
 v_wykladowcy NUMBER;
begin
select count(*) into v_kursanci from kursanci;
 select count(*) into v_kursy from kursy;
select count(*) into v_wykladowcy from wykladowcy;

dbms_output.put_line('Liczba kursantów: '||v_kursanci);
 dbms_output.put_line('Liczba kursów: '||v_kursy);
dbms_output.put_line('Liczba wykładowców: '||v_wykladowcy);
end;
/

-- zad 2 liczenie sumy
set serveroutput on;

DECLARE
v_suma number;
BEGIN
select sum(r.cena) into v_suma from umowy u join kursy k on u.kurs_id=k.kurs_id
join rodzaje r on k.rodzaj_id=r.rodzaj_id where u.miasto='BYDGOSZCZ';

DBMS_OUTPUT.PUT_LINE('Łączna wartość umów dla BYDGOSZCZY: '||v_suma||' zł');
END;
/

/* 3 zad - ile umow ma miasto */
set serveroutput on;

declare
v_miasto varchar2(30);
 v_liczba NUMBER;
begin
v_miasto:='BYDGOSZCZ';

select count(*) into v_liczba from umowy where miasto=v_miasto;

if v_liczba=0 then
dbms_output.put_line('Brak umów dla miasta'||v_liczba);
ELSIF v_liczba<50 then
 dbms_output.put_line('Mała liczba umów'||v_liczba);
elsif v_liczba<=100 THEN
dbms_output.put_line('Średnia liczba umów'||v_liczba);
else
dbms_output.put_line('Duża liczba umów'||v_liczba);
end if;
end;
/

-- 4 wypisanie petla
set serveroutput on;

begin
for r in (select k.kurs_id, ro.nazwa as nazwa_rodzaju, ro.godz, ro.cena,
w.imie||' '||w.nazwisko as prowadzacy from kursy k join rodzaje ro on k.rodzaj_id=ro.rodzaj_id
join wykladowcy w on k.wykladowca_id=w.wykladowca_id) loop
dbms_output.put_line('Kurs '||r.kurs_id||': '||r.nazwa_rodzaju||', '||r.godz||'h, '||r.cena||' zł, prowadzący: '||r.prowadzacy);
end loop;
end;
/

-- zadanie 5 procedurka
set serveroutput on;

create or replace procedure raport_umow_miasto(p_miasto IN VARCHAR2) as
v_liczba number; v_suma number;
 v_srednia number;
begin
select count(*),sum(r.cena),avg(r.cena) into v_liczba,v_suma,v_srednia
from umowy u join kursy k on u.kurs_id=k.kurs_id join rodzaje r on k.rodzaj_id=r.rodzaj_id
where u.miasto=p_miasto;

dbms_output.put_line('Raport dla miasta: '||p_miasto);
dbms_output.put_line('Liczba umów: '||v_liczba);
 dbms_output.put_line('Łączna wartość umów: '||v_suma||' zł');
dbms_output.put_line('Średnia wartość umowy: '||round(v_srednia,2)||' zł');
end;
/

begin
raport_umow_miasto('BYDGOSZCZ');
end;
/

-- zad 6 - funkcja zwraca cene
set serveroutput on;

CREATE OR REPLACE FUNCTION wartosc_kursu(p_kurs_id IN NUMBER) RETURN NUMBER AS
v_cena NUMBER;
BEGIN
select r.cena into v_cena from kursy k join rodzaje r on k.rodzaj_id=r.rodzaj_id where k.kurs_id=p_kurs_id;
return v_cena;
exception when no_data_found then return 0;
END;
/

declare v_cena NUMBER;
begin
v_cena:=wartosc_kursu(7);
dbms_output.put_line('Cena kursu: '||v_cena);
end;
/

-- 7 zadanie - lapanie bledow pierwsza czesc
set serveroutput on;

create or replace procedure pokaz_kursanta(p_kursant_id in number) as
v_imie kursanci.imie%type; v_nazwisko kursanci.nazwisko%type;
begin
select imie,nazwisko into v_imie,v_nazwisko from kursanci where kursant_id=p_kursant_id;
dbms_output.put_line(v_imie||' '||v_nazwisko);
exception when no_data_found then
dbms_output.put_line('Nie znaleziono kursanta o ID: '||p_kursant_id);
end;
/

-- 7 drugie z nazwiskiem
set serveroutput on;

create or replace procedure pokaz_kursanta_nazwisko(p_nazwisko in varchar2) as
v_imie kursanci.imie%type;
 v_nazwisko kursanci.nazwisko%type;
begin
select imie,nazwisko into v_imie,v_nazwisko from kursanci where nazwisko=p_nazwisko;
dbms_output.put_line(v_imie||' '||v_nazwisko);
exception
when NO_DATA_FOUND then dbms_output.put_line('Nie znaleziono kursanta o nazwisku: '||p_nazwisko);
when TOO_MANY_ROWS then dbms_output.put_line('Znaleziono więcej niż jednego kursanta o nazwisku: '||p_nazwisko);
end;
/

-- 8 uzycie kursora jawnego
set serveroutput on;

declare
cursor c_umowy is select u.umowa_id, k.imie||' '||k.nazwisko as kursant, r.nazwa as kurs, r.cena from umowy u
join kursanci k on u.kursant_id=k.kursant_id join kursy ks on u.kurs_id=ks.kurs_id join rodzaje r on ks.rodzaj_id=r.rodzaj_id
where u.miasto='BYDGOSZCZ';
v_wiersz c_umowy%rowtype;
begin
open c_umowy;
loop
fetch c_umowy into v_wiersz;
exit when c_umowy%notfound;
dbms_output.put_line('Umowa '||v_wiersz.umowa_id||' | '||v_wiersz.kursant||' | '||v_wiersz.kurs||' | '||v_wiersz.cena||' zł');
end loop;
close c_umowy;
end;
/

-- 9 link db do szczecina
set serveroutput on;

CREATE OR REPLACE PROCEDURE raport_umow_szczecin as
begin
for r in (select u.umowa_id, k.imie||' '||k.nazwisko as kursant, ro.nazwa as kurs, ro.cena, u.miasto
from umowy u join kursanci@filia k on u.kursant_id=k.kursant_id join kursy@filia ks on u.kurs_id=ks.kurs_id join rodzaje@filia ro on ks.rodzaj_id=ro.rodzaj_id
where u.miasto='SZCZECIN') loop
dbms_output.put_line('Umowa '||r.umowa_id||' | '||r.kursant||' | '||r.kurs||' | '||r.cena||' zł | '||r.miasto);
end loop;
end;
/

begin raport_umow_szczecin; end;
/

/* zad 10 raport glowny calosci */
set serveroutput on;

create or replace procedure raport_uczelni as
v_b_liczba NUMBER; v_b_suma NUMBER;
v_b_max_kurs rodzaje.nazwa%type;
 v_b_pop_kurs rodzaje.nazwa%type;

v_s_liczba number; v_s_suma number;
v_s_max_kurs varchar2(30); v_s_pop_kurs varchar2(30);

v_total_liczba NUMBER; v_total_suma NUMBER;
begin
-- bydgoszcz najpierw 
select count(*),sum(r.cena) into v_b_liczba,v_b_suma from umowy u join kursy k on u.kurs_id=k.kurs_id join rodzaje r on k.rodzaj_id=r.rodzaj_id where u.miasto='BYDGOSZCZ';

-- najdrozszy kurs
select nazwa into v_b_max_kurs from rodzaje where cena=(select max(cena) from rodzaje) and rownum=1;

-- najczesciej wybierany
select nazwa into v_b_pop_kurs from (select r.nazwa,count(*) as ile from umowy u join kursy k on u.kurs_id=k.kurs_id join rodzaje r on k.rodzaj_id=r.rodzaj_id where u.miasto='BYDGOSZCZ' group by r.nazwa order by count(*) desc) where rownum=1;

-- szczecin dla odmiany
select count(*),sum(r.cena) into v_s_liczba,v_s_suma from umowy u join kursy@filia k on u.kurs_id=k.kurs_id join rodzaje@filia r on k.rodzaj_id=r.rodzaj_id where u.miasto='SZCZECIN';

-- filia najdrozszy
select nazwa into v_s_max_kurs from rodzaje@filia where cena=(select max(cena) from rodzaje@filia) and rownum=1;

-- filia popularny
select nazwa into v_s_pop_kurs from (select r.nazwa,count(*) as ile from umowy u join kursy@filia k on u.kurs_id=k.kurs_id join rodzaje@filia r on k.rodzaj_id=r.rodzaj_id where u.miasto='SZCZECIN' group by r.nazwa order by count(*) desc) where rownum=1;

v_total_liczba:=v_b_liczba+v_s_liczba;
v_total_suma:=v_b_suma+v_s_suma;

dbms_output.put_line('RAPORT UCZELNI'); dbms_output.put_line('');
dbms_output.put_line('Miasto: BYDGOSZCZ');
dbms_output.put_line('Liczba umów: '||v_b_liczba); dbms_output.put_line('Łączna wartość umów: '||v_b_suma||' zł');
dbms_output.put_line('Najdroższy kurs: '||v_b_max_kurs); dbms_output.put_line('Najpopularniejszy kurs: '||v_b_pop_kurs); dbms_output.put_line('');
dbms_output.put_line('Miasto: SZCZECIN'); dbms_output.put_line('Liczba umów: '||v_s_liczba);
dbms_output.put_line('Łączna wartość umów: '||v_s_suma||' zł'); dbms_output.put_line('Najdroższy kurs: '||v_s_max_kurs);
dbms_output.put_line('Najpopularniejszy kurs: '||v_s_pop_kurs); dbms_output.put_line('');
dbms_output.put_line('PODSUMOWANIE'); dbms_output.put_line('Liczba wszystkich umów: '||v_total_liczba);
dbms_output.put_line('Łączna wartość wszystkich umów: '||v_total_suma||' zł');
end;
/

begin raport_uczelni; end;
/