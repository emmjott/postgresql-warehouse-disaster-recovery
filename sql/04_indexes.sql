-- Projekt: Administracja Systemami Baz Danych
-- System magazynowy
-- Plik: 04_indexes.sql
-- Cel: Optymalizacja dostepu do danych

BEGIN;

CREATE INDEX idx_produkty_nazwa
ON produkty(nazwa);

CREATE INDEX idx_produkty_kategoria
ON produkty(id_kategorii);

CREATE INDEX idx_produkty_dostawca
ON produkty(id_dostawcy);

CREATE INDEX idx_operacje_produkt
ON operacje_magazynowe(id_produktu);

CREATE INDEX idx_operacje_pracownik
ON operacje_magazynowe(id_pracownika);

CREATE INDEX idx_operacje_data
ON operacje_magazynowe(data_operacji);

COMMIT;