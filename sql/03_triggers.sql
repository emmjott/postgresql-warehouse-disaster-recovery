-- Projekt: Administracja Systemami Baz Danych
-- System magazynowy
-- Plik: 03_triggers.sql
-- Cel: Automatyczna aktualizacja stanow magazynowych

BEGIN;

CREATE OR REPLACE FUNCTION public.aktualizuj_stan_magazynowy()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF NEW.typ_operacji = 'PRZYJECIE' THEN

        UPDATE public.produkty
        SET stan_magazynowy = stan_magazynowy + NEW.ilosc
        WHERE id_produktu = NEW.id_produktu;

    ELSIF NEW.typ_operacji = 'WYDANIE' THEN

        UPDATE public.produkty
        SET stan_magazynowy = stan_magazynowy - NEW.ilosc
        WHERE id_produktu = NEW.id_produktu
          AND stan_magazynowy >= NEW.ilosc;

        IF NOT FOUND THEN
            RAISE EXCEPTION
                'Niewystarczajacy stan magazynowy produktu o ID %',
                NEW.id_produktu;
        END IF;

    END IF;

    RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION
    public.aktualizuj_stan_magazynowy()
FROM PUBLIC;

CREATE TRIGGER trg_aktualizacja_stanu
AFTER INSERT ON public.operacje_magazynowe
FOR EACH ROW
EXECUTE FUNCTION public.aktualizuj_stan_magazynowy();

COMMIT;