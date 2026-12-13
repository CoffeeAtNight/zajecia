#!/usr/bin/env bash
# Demonstracja uprawnień wyłącznie w odizolowanym drzewie plików.
set -euo pipefail
[[ $# -eq 0 || "${1:-}" == sandbox ]] || { echo 'Tryb real wyłączony; użycie: 06_chmod_perms.sh [sandbox]' >&2; exit 2; }
SB="$(mktemp -d "${TMPDIR:-/tmp}/sec-lab-chmod.XXXXXXXX")"
trap 'rm -rf -- "$SB"' EXIT
cp /bin/true "$SB/fake-sudo"
chmod 4755 "$SB/fake-sudo"
printf '%s\n' 'przykladowy-klucz-nie-prawdziwy' > "$SB/id_rsa"
chmod 600 "$SB/id_rsa"
printf 'root:x:0:0\n' > "$SB/passwd"
chmod 644 "$SB/passwd"
echo '[PRZED]'; stat -c '%a %n' "$SB"/*
echo '[DZIAŁANIE] chmod -R 777 TYLKO na katalogu demonstracyjnym.'
chmod -R 777 "$SB"
echo '[PO]'; stat -c '%a %n' "$SB"/*
echo '[WNIOSKI] Zbyt szerokie prawa niszczą poufność i integralność; chmod 777 usuwa też bit SUID.'
echo '[UWAGA] Zachowanie SSH/sudo zależy od konkretnych uprawnień i właścicieli — samo 777 nie jest kompletną diagnostyką.'