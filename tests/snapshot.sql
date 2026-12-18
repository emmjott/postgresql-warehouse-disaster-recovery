-- Projekt: Administracja Systemami Baz Danych
-- Plik: snapshot.sql
-- Cel: Zapis stanu i sum kontrolnych bazy danych

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY;

SET TIME ZONE 'UTC';

-- 1. Kategorie

SELECT
    'kategorie',
    COUNT(*),
    encode(sha256(convert_to(
        COALESCE(jsonb_agg(to_jsonb(t)
        ORDER BY id_kategorii)::TEXT, '[]'),
        'UTF8'
    )), 'hex')
FROM public.kategorie t;

-- 2. Dostawcy

SELECT
    'dostawcy',
    COUNT(*),
    encode(sha256(convert_to(
        COALESCE(jsonb_agg(to_jsonb(t)
        ORDER BY id_dostawcy)::TEXT, '[]'),
        'UTF8'
    )), 'hex')
FROM public.dostawcy t;

-- 3. Pracownicy

SELECT
    'pracownicy',
    COUNT(*),
    encode(sha256(convert_to(
        COALESCE(jsonb_agg(to_jsonb(t)
        ORDER BY id_pracownika)::TEXT, '[]'),
        'UTF8'
    )), 'hex')
FROM public.pracownicy t;

-- 4. Produkty

SELECT
    'produkty',
    COUNT(*),
    encode(sha256(convert_to(
        COALESCE(jsonb_agg(to_jsonb(t)
        ORDER BY id_produktu)::TEXT, '[]'),
        'UTF8'
    )), 'hex')
FROM public.produkty t;

-- 5. Operacje magazynowe

SELECT
    'operacje_magazynowe',
    COUNT(*),
    encode(sha256(convert_to(
        COALESCE(jsonb_agg(to_jsonb(t)
        ORDER BY id_operacji)::TEXT, '[]'),
        'UTF8'
    )), 'hex')
FROM public.operacje_magazynowe t;

-- 6. Weryfikacja sekwencji

SELECT 'seq_kategorie', last_value, is_called
FROM public.kategorie_id_kategorii_seq;

SELECT 'seq_dostawcy', last_value, is_called
FROM public.dostawcy_id_dostawcy_seq;

SELECT 'seq_pracownicy', last_value, is_called
FROM public.pracownicy_id_pracownika_seq;

SELECT 'seq_produkty', last_value, is_called
FROM public.produkty_id_produktu_seq;

SELECT 'seq_operacje', last_value, is_called
FROM public.operacje_magazynowe_id_operacji_seq;

-- 7. Laczny stan magazynu

SELECT 'laczny_stan_magazynu', SUM(stan_magazynowy)
FROM public.produkty;

-- 8. Liczba niespojnych stanow magazynowych

SELECT 'niespojne_stany', COUNT(*)
FROM (
    SELECT p.id_produktu
    FROM public.produkty p
    LEFT JOIN public.operacje_magazynowe o
        ON p.id_produktu = o.id_produktu
    GROUP BY p.id_produktu, p.stan_magazynowy
    HAVING p.stan_magazynowy <> COALESCE(SUM(
        CASE
            WHEN o.typ_operacji = 'PRZYJECIE'
                THEN o.ilosc
            WHEN o.typ_operacji = 'WYDANIE'
                THEN -o.ilosc
        END
    ), 0)
) AS niespojne;

COMMIT;