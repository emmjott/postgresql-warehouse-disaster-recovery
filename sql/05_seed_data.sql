-- Projekt: Administracja Systemami Baz Danych
-- System magazynowy
-- Plik: 05_seed_data.sql
-- Cel: Wygenerowanie danych testowych

BEGIN;

-- 1. Kategorie produktow (10 rekordow)

INSERT INTO kategorie (nazwa, opis)
VALUES
    ('Elektronika', 'Urzadzenia elektroniczne'),
    ('Komputery', 'Sprzet komputerowy'),
    ('Akcesoria', 'Akcesoria komputerowe'),
    ('AGD', 'Sprzet gospodarstwa domowego'),
    ('RTV', 'Sprzet audio i wideo'),
    ('Narzedzia', 'Narzedzia warsztatowe'),
    ('Biuro', 'Artykuly biurowe'),
    ('Oswietlenie', 'Lampy i oswietlenie'),
    ('Sieci', 'Urzadzenia sieciowe'),
    ('Inne', 'Pozostale produkty');

-- 2. Dostawcy (20 rekordow)

INSERT INTO dostawcy (nazwa, email, telefon)
SELECT
    'Dostawca ' || i,
    'dostawca' || i || '@example.com',
    '+48600' || LPAD(i::TEXT, 6, '0')
FROM generate_series(1, 20) AS g(i);

-- 3. Pracownicy (10 rekordow)

INSERT INTO pracownicy (imie, nazwisko, email)
SELECT
    'Pracownik ' || i,
    'Testowy ' || i,
    'pracownik' || i || '@example.com'
FROM generate_series(1, 10) AS g(i);

-- 4. Produkty (1000 rekordow)

INSERT INTO produkty (
    id_kategorii,
    id_dostawcy,
    nazwa,
    cena
)
SELECT
    ((i - 1) % 10) + 1,
    ((i - 1) % 20) + 1,
    'Produkt ' || LPAD(i::TEXT, 4, '0'),
    ROUND((10 + i * 1.25)::NUMERIC, 2)
FROM generate_series(1, 1000) AS g(i);

-- 5. Przyjecia magazynowe (3000 rekordow)

INSERT INTO operacje_magazynowe (
    id_produktu,
    id_pracownika,
    typ_operacji,
    ilosc,
    data_operacji
)
SELECT
    p.id_produktu,
    ((p.id_produktu - 1) % 10) + 1,
    'PRZYJECIE',
    v.ilosc,
    NOW() - v.dni * INTERVAL '1 day'
FROM produkty p
CROSS JOIN (
    VALUES (100, 5), (20, 4), (10, 3)
) AS v(ilosc, dni);

-- 6. Wydania magazynowe (2000 rekordow)

INSERT INTO operacje_magazynowe (
    id_produktu,
    id_pracownika,
    typ_operacji,
    ilosc,
    data_operacji
)
SELECT
    p.id_produktu,
    ((p.id_produktu - 1) % 10) + 1,
    'WYDANIE',
    v.ilosc,
    NOW() - v.dni * INTERVAL '1 day'
FROM produkty p
CROSS JOIN (
    VALUES (15, 2), (5, 1)
) AS v(ilosc, dni);

COMMIT;

-- Aktualizacja statystyk optymalizatora

ANALYZE;