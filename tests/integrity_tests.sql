-- Projekt: Administracja Systemami Baz Danych
-- Plik: integrity_tests.sql
-- Cel: Testowanie logiki i integralnosci bazy

BEGIN;

SET ROLE magazynier;

DO $$
DECLARE
    stan INT;
BEGIN
    -- T01: Przyjecie towaru

    INSERT INTO operacje_magazynowe
        (id_produktu, id_pracownika, typ_operacji, ilosc)
    VALUES (1, 1, 'PRZYJECIE', 10);

    SELECT stan_magazynowy INTO stan
    FROM produkty
    WHERE id_produktu = 1;

    IF stan <> 120 THEN
        RAISE EXCEPTION 'T01 FAIL';
    END IF;

    RAISE NOTICE 'T01 PASS: Stan magazynowy = %', stan;

    -- T02: Wydanie towaru

    INSERT INTO operacje_magazynowe
        (id_produktu, id_pracownika, typ_operacji, ilosc)
    VALUES (1, 1, 'WYDANIE', 20);

    SELECT stan_magazynowy INTO stan
    FROM produkty
    WHERE id_produktu = 1;

    IF stan <> 100 THEN
        RAISE EXCEPTION 'T02 FAIL';
    END IF;

    RAISE NOTICE 'T02 PASS: Stan magazynowy = %', stan;

    -- T03: Proba wydania nadmiernej ilosci

    BEGIN
        INSERT INTO operacje_magazynowe
            (id_produktu, id_pracownika, typ_operacji, ilosc)
        VALUES (1, 1, 'WYDANIE', 1000);

        RAISE EXCEPTION USING
            ERRCODE = 'P0002',
            MESSAGE = 'T03 FAIL: Operacja zostala zaakceptowana';

    EXCEPTION
        WHEN SQLSTATE 'P0001' THEN
            IF SQLERRM <>
                'Niewystarczajacy stan magazynowy produktu o ID 1'
            THEN
                RAISE;
            END IF;

            RAISE NOTICE 'T03 PASS: Nadmierne wydanie zablokowane';
    END;

    -- T07: Naruszenie klucza obcego

    BEGIN
        INSERT INTO operacje_magazynowe
            (id_produktu, id_pracownika, typ_operacji, ilosc)
        VALUES (1, 999999, 'PRZYJECIE', 10);

        RAISE EXCEPTION 'T07 FAIL';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'T07 PASS: Naruszenie klucza obcego zablokowane';
    END;

    -- T08: Ujemna ilosc

    BEGIN
        INSERT INTO operacje_magazynowe
            (id_produktu, id_pracownika, typ_operacji, ilosc)
        VALUES (1, 1, 'PRZYJECIE', -10);

        RAISE EXCEPTION 'T08 FAIL';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'T08 PASS: Ujemna ilosc zablokowana';
    END;

END;
$$;

RESET ROLE;

ROLLBACK;