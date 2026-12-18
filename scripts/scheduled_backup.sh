#!/usr/bin/env bash

# Projekt: Administracja Systemami Baz Danych
# Plik: scheduled_backup.sh
# Cel: Automatyzacja backupu i retencji

set -euo pipefail

export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

BACKUP_DIR="$PROJECT_DIR/backups"
LOG_DIR="$PROJECT_DIR/logs"

mkdir -p "$LOG_DIR"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
LOG_FILE="$LOG_DIR/scheduled_backup_$TIMESTAMP.log"

exec > >(tee -a "$LOG_FILE") 2>&1

# Blokada przed rownoczesnym uruchomieniem

exec 9>/tmp/magazyn_backup.lock

if ! flock -n 9; then
    echo "Backup jest juz wykonywany."
    exit 1
fi

echo "========================================"
echo " AUTOMATYCZNA ARCHIWIZACJA"
echo "========================================"
echo "Rozpoczecie: $(date -Iseconds)"

# 1. Wykonanie kopii zapasowej

bash "$PROJECT_DIR/scripts/backup.sh"

# 2. Retencja kopii zapasowych

echo "Sprawdzanie kopii starszych niz 7 dni..."

find "$BACKUP_DIR" \
    -mindepth 1 \
    -maxdepth 1 \
    -type d \
    -name 'backup_????????_??????' \
    -mmin +10080 \
    -print \
    -exec rm -rf -- {} +

echo "Retencja zakonczona."

echo "========================================"
echo " AUTOMATYCZNY BACKUP ZAKONCZONY"
echo "========================================"
echo "Zakonczenie: $(date -Iseconds)"