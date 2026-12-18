-- Projekt: Administracja Systemami Baz Danych
-- Plik: permissions_tests.sql
-- Cel: Testowanie uprawnien uzytkownikow

BEGIN;

-- T04: Magazynier nie moze zmieniac stanu bezposrednio

SET ROLE magazynier;

DO $$
BEGIN
    BEGIN
        UPDATE produkty
        SET stan_magazynowy = 9999
        WHERE id_produktu = 1;

        RAISE EXCEPTION 'T04 FAIL';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'T04 PASS: Bezposrednia zmiana stanu zablokowana';
    END;
END;
$$;

RESET ROLE;

-- T05 i T06: Uprawnienia analityka

SET ROLE analityk;

DO $$
DECLARE
    liczba INT;
BEGIN
    SELECT COUNT(*) INTO liczba
    FROM produkty;

    IF liczba <> 1000 THEN
        RAISE EXCEPTION 'T05 FAIL';
    END IF;

    RAISE NOTICE 'T05 PASS: Analityk odczytal % produktow', liczba;

    BEGIN
        DELETE FROM produkty
        WHERE id_produktu = 1;

        RAISE EXCEPTION 'T06 FAIL';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'T06 PASS: Usuwanie danych zablokowane';
    END;
END;
$$;

RESET ROLE;

-- T09 i T10: Uprawnienia operatora backupu

SET ROLE operator_backup;

DO $$
DECLARE
    liczba INT;
    wartosc_sekwencji BIGINT;
BEGIN
    SELECT COUNT(*) INTO liczba
    FROM operacje_magazynowe;

    SELECT last_value INTO wartosc_sekwencji
    FROM operacje_magazynowe_id_operacji_seq;

    IF liczba <> 5000 THEN
        RAISE EXCEPTION 'T09 FAIL';
    END IF;

    RAISE NOTICE 'T09 PASS: Odczyt tabeli i sekwencji poprawny';

    BEGIN
        UPDATE produkty
        SET cena = 0
        WHERE id_produktu = 1;

        RAISE EXCEPTION 'T10 FAIL';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'T10 PASS: Modyfikowanie danych zablokowane';
    END;
END;
$$;

RESET ROLE;

ROLLBACK;