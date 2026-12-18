-- Projekt: Administracja Systemami Baz Danych
-- System magazynowy
-- Plik: 01_schema.sql
-- Cel: Utworzenie struktury bazy danych

BEGIN;

-- 1. Tabela kategorii produktow

CREATE TABLE kategorie (
    id_kategorii SERIAL PRIMARY KEY,
    nazwa VARCHAR(100) NOT NULL UNIQUE,
    opis TEXT
);

-- 2. Tabela dostawcow

CREATE TABLE dostawcy (
    id_dostawcy SERIAL PRIMARY KEY,
    nazwa VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefon VARCHAR(20)
);

-- 3. Tabela pracownikow

CREATE TABLE pracownicy (
    id_pracownika SERIAL PRIMARY KEY,
    imie VARCHAR(50) NOT NULL,
    nazwisko VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE
);

-- 4. Tabela produktow

CREATE TABLE produkty (
    id_produktu SERIAL PRIMARY KEY,
    id_kategorii INT NOT NULL,
    id_dostawcy INT NOT NULL,
    nazwa VARCHAR(150) NOT NULL,
    cena NUMERIC(10,2) NOT NULL,
    stan_magazynowy INT NOT NULL DEFAULT 0,

    CONSTRAINT fk_produkt_kategoria
        FOREIGN KEY (id_kategorii)
        REFERENCES kategorie(id_kategorii)
        ON DELETE RESTRICT,

    CONSTRAINT fk_produkt_dostawca
        FOREIGN KEY (id_dostawcy)
        REFERENCES dostawcy(id_dostawcy)
        ON DELETE RESTRICT,

    CONSTRAINT chk_cena
        CHECK (cena >= 0),

    CONSTRAINT chk_stan_magazynowy
        CHECK (stan_magazynowy >= 0)
);

-- 5. Tabela operacji magazynowych

CREATE TABLE operacje_magazynowe (
    id_operacji SERIAL PRIMARY KEY,
    id_produktu INT NOT NULL,
    id_pracownika INT NOT NULL,
    typ_operacji VARCHAR(10) NOT NULL,
    ilosc INT NOT NULL,
    data_operacji TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_operacja_produkt
        FOREIGN KEY (id_produktu)
        REFERENCES produkty(id_produktu)
        ON DELETE RESTRICT,

    CONSTRAINT fk_operacja_pracownik
        FOREIGN KEY (id_pracownika)
        REFERENCES pracownicy(id_pracownika)
        ON DELETE RESTRICT,

    CONSTRAINT chk_typ_operacji
        CHECK (typ_operacji IN ('PRZYJECIE', 'WYDANIE')),

    CONSTRAINT chk_ilosc
        CHECK (ilosc > 0)
);

COMMIT;