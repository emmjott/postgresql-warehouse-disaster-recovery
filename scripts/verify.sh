#!/usr/bin/env bash

# Projekt: Administracja Systemami Baz Danych
# Plik: verify.sh
# Cel: Weryfikacja danych po odtworzeniu

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ $# -lt 1 ]]; then
    echo "Uzycie: bash scripts/verify.sh KATALOG_BACKUPU [KONTENER]"
    exit 1
fi

BACKUP_DIR="$(realpath "$1")"
CONTAINER="${2:-magazyn-restore-test}"

TIMESTAMP=$(date -u +"%Y%m%d_%H%M%S")

mkdir -p "$PROJECT_DIR/logs"

OUTPUT="$PROJECT_DIR/logs/snapshot_after_${CONTAINER}_${TIMESTAMP}.txt"

echo "========================================"
echo " WERYFIKACJA ODZYSKANYCH DANYCH"
echo "========================================"

(
    cd "$BACKUP_DIR"
    sha256sum -c checksums.sha256
)

# Zapis stanu odzyskanej bazy

docker exec -i "$CONTAINER" \
    psql -X -qAt -U postgres -d magazyn \
    -v ON_ERROR_STOP=1 \
    < "$PROJECT_DIR/tests/snapshot.sql" \
    > "$OUTPUT"

echo
echo "Stan przed awaria:"
cat "$BACKUP_DIR/snapshot_before.txt"

echo
echo "Stan po odtworzeniu:"
cat "$OUTPUT"

echo
echo "Porownanie wynikow:"

if diff -u "$BACKUP_DIR/snapshot_before.txt" "$OUTPUT"; then

    echo "========================================"
    echo " PASS: DANE ZGODNE W 100%"
    echo " PASS: SUMY SHA-256 IDENTYCZNE"
    echo " PASS: SEKWENCJE IDENTYCZNE"
    echo "========================================"

else

    echo "========================================"
    echo " FAIL: WYKRYTO ROZBIEZNOSCI"
    echo "========================================"
    exit 1

fi

echo "Raport: $OUTPUT"