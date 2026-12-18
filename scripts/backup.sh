#!/usr/bin/env bash

# Projekt: Administracja Systemami Baz Danych
# Plik: backup.sh
# Cel: Automatyczna archiwizacja bazy PostgreSQL

set -euo pipefail

# Konfiguracja

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$PROJECT_DIR/backups"

CONTAINER="magazyn-db"
DATABASE="magazyn"
ADMIN="postgres"
BACKUP_USER="operator_backup"

TIMESTAMP=$(date -u +"%Y%m%d_%H%M%S")
DEST="$BACKUP_DIR/backup_$TIMESTAMP"

mkdir -p "$BACKUP_DIR"

# Katalog tymczasowy - niepelna kopia nie jest
# oznaczana jako poprawnie zakonczony backup.

TEMP_DIR=$(mktemp -d "$BACKUP_DIR/.partial_XXXXXX")

trap 'rm -rf -- "$TEMP_DIR"' EXIT

START_TIME=$(date +%s)

echo "========================================"
echo " ARCHIWIZACJA BAZY POSTGRESQL"
echo "========================================"
echo "Data: $(date -Iseconds)"
echo "Baza: $DATABASE"
echo "Kontener: $CONTAINER"

# 1. Sprawdzenie dostepnosci bazy

echo "[1/7] Sprawdzanie dostepnosci bazy..."

docker exec "$CONTAINER" \
    pg_isready -U "$ADMIN" -d "$DATABASE"

# 2. Zapis stanu przed wykonaniem backupu

echo "[2/7] Zapisywanie stanu poczatkowego..."

docker exec -i "$CONTAINER" \
    psql -X -qAt -U "$ADMIN" -d "$DATABASE" \
    -v ON_ERROR_STOP=1 \
    < "$PROJECT_DIR/tests/snapshot.sql" \
    > "$TEMP_DIR/snapshot_before.txt"

# 3. Pelna kopia logiczna

echo "[3/7] Wykonywanie kopii bazy danych..."

docker exec "$CONTAINER" \
    pg_dump \
    -U "$BACKUP_USER" \
    -d "$DATABASE" \
    --no-password \
    --format=custom \
    --verbose \
    > "$TEMP_DIR/magazyn.dump"

# 4. Archiwizacja rol globalnych

echo "[4/7] Archiwizacja rol..."

docker exec "$CONTAINER" \
    pg_dumpall \
    -U "$ADMIN" \
    --globals-only \
    --no-role-passwords \
    > "$TEMP_DIR/globals.sql"

# 5. Sprawdzenie zawartosci archiwum

echo "[5/7] Sprawdzanie struktury archiwum..."

docker exec -i "$CONTAINER" \
    pg_restore --list \
    < "$TEMP_DIR/magazyn.dump" \
    > "$TEMP_DIR/archive_contents.txt"

# 6. Ponowne sprawdzenie stanu bazy

echo "[6/7] Porownywanie stanu danych..."

docker exec -i "$CONTAINER" \
    psql -X -qAt -U "$ADMIN" -d "$DATABASE" \
    -v ON_ERROR_STOP=1 \
    < "$PROJECT_DIR/tests/snapshot.sql" \
    > "$TEMP_DIR/snapshot_check.txt"

diff -u \
    "$TEMP_DIR/snapshot_before.txt" \
    "$TEMP_DIR/snapshot_check.txt"

# 7. Generowanie i weryfikacja sum kontrolnych

echo "[7/7] Generowanie sum SHA-256..."

(
    cd "$TEMP_DIR"

    sha256sum \
        magazyn.dump \
        globals.sql \
        snapshot_before.txt \
        snapshot_check.txt \
        archive_contents.txt \
        > checksums.sha256

    sha256sum -c checksums.sha256
)

# Zatwierdzenie poprawnie utworzonej kopii

mv -T "$TEMP_DIR" "$DEST"

trap - EXIT

END_TIME=$(date +%s)

echo "========================================"
echo " BACKUP ZAKONCZONY POMYSLNIE"
echo "========================================"
echo "Lokalizacja: $DEST"
echo "Rozmiar kopii: $(du -sh "$DEST" | cut -f1)"
echo "Czas wykonania: $((END_TIME - START_TIME)) s"

ls -lh "$DEST"