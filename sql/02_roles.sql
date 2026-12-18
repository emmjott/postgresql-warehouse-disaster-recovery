-- Projekt: Administracja Systemami Baz Danych
-- System magazynowy
-- Plik: 02_roles.sql
-- Cel: Konfiguracja rol i uprawnien

BEGIN;

-- 1. Utworzenie uzytkownikow

CREATE ROLE magazynier WITH LOGIN;
CREATE ROLE analityk WITH LOGIN;
CREATE ROLE operator_backup WITH LOGIN;

-- 2. Ograniczenie domyslnych uprawnien

REVOKE ALL ON DATABASE magazyn FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC;

-- 3. Uprawnienia do polaczenia z baza

GRANT CONNECT ON DATABASE magazyn
TO magazynier, analityk, operator_backup;

GRANT USAGE ON SCHEMA public
TO magazynier, analityk, operator_backup;

-- 4. Uprawnienia magazyniera

GRANT SELECT ON ALL TABLES IN SCHEMA public
TO magazynier;

GRANT INSERT ON operacje_magazynowe
TO magazynier;

GRANT USAGE ON SEQUENCE
operacje_magazynowe_id_operacji_seq
TO magazynier;

-- 5. Uprawnienia analityka

GRANT SELECT ON ALL TABLES IN SCHEMA public
TO analityk;

-- 6. Uprawnienia operatora kopii zapasowych

GRANT SELECT ON ALL TABLES IN SCHEMA public
TO operator_backup;

GRANT SELECT ON ALL SEQUENCES IN SCHEMA public
TO operator_backup;

-- 7. Domyslne uprawnienia dla przyszlych obiektow
-- tworzonych przez administratora postgres

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES
TO magazynier, analityk, operator_backup;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON SEQUENCES
TO operator_backup;

ALTER DEFAULT PRIVILEGES
REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

COMMIT;