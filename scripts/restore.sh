#!/usr/bin/env bash

# Projekt: Administracja Systemami Baz Danych
# Plik: restore.sh
# Cel: Odtworzenie bazy PostgreSQL z kopii zapasowej

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CONTAINER="${2:-magazyn-restore-test}"
DATABASE="magazyn"
ADMIN="postgres"

# Sprawdzenie argumentow

if [[ $# -lt 1 ]]; then
    echo "Uzycie: bash scripts/restore.sh KATALOG_BACKUPU [KONTENER]"
    exit 1
fi

BACKUP_DIR="$(realpath "$1")"

# Zabezpieczenie przed odtworzeniem w przypadkowym kontenerze

case "$CONTAINER" in
    magazyn-db|magazyn-restore-test)
        ;;
    *)
        echo "BLAD: Niedozwolony kontener docelowy"
        exit 1
        ;;
esac

SECONDS=0

echo "========================================"
echo " ODTWARZANIE BAZY POSTGRESQL"
echo "========================================"
echo "Data: $(date -Iseconds)"
echo "Kopia: $BACKUP_DIR"
echo "Kontener: $CONTAINER"

# 1. Weryfikacja kopii

echo "[1/5] Sprawdzanie sum kontrolnych..."

(
    cd "$BACKUP_DIR"
    sha256sum -c checksums.sha256
)

# 2. Sprawdzenie instancji docelowej

echo "[2/5] Sprawdzanie instancji docelowej..."

docker exec "$CONTAINER" \
    pg_isready -U "$ADMIN" -d postgres

EXISTS=$(docker exec "$CONTAINER" \
    psql -X -qAt -U "$ADMIN" -d postgres \
    -v ON_ERROR_STOP=1 \
    -c "SELECT COUNT(*) FROM pg_database
        WHERE datname = 'magazyn';")

if [[ "$EXISTS" != "0" ]]; then
    echo "BLAD: Baza magazyn juz istnieje."
    echo "Odtwarzanie zostalo przerwane."
    exit 1
fi

# 3. Odtworzenie rol globalnych

echo "[3/5] Odtwarzanie rol globalnych..."

sed '/^CREATE ROLE postgres;$/d' \
    "$BACKUP_DIR/globals.sql" |
docker exec -i "$CONTAINER" \
    psql -X -U "$ADMIN" -d postgres \
    -v ON_ERROR_STOP=1

# 4. Odtworzenie bazy danych

echo "[4/5] Odtwarzanie struktury i danych..."

docker exec -i "$CONTAINER" \
    pg_restore \
    -U "$ADMIN" \
    -d postgres \
    --create \
    --exit-on-error \
    --verbose \
    < "$BACKUP_DIR/magazyn.dump"

# 5. Aktualizacja statystyk

echo "[5/5] Aktualizacja statystyk..."

docker exec "$CONTAINER" \
    psql -X -U "$ADMIN" -d "$DATABASE" \
    -v ON_ERROR_STOP=1 \
    -c "ANALYZE;"


echo "========================================"
echo " ODTWARZANIE ZAKONCZONE POMYSLNIE"
echo "========================================"
echo "Czas odtwarzania: ${SECONDS} s"