#!/usr/bin/env bash
# Ćwiczenie: pusta zmienna + ukośnik + glob. Nie uruchamiamy niebezpiecznego wzorca.
set -euo pipefail
SB="$(mktemp -d "${TMPDIR:-/tmp}/sec-lab-rm.XXXXXXXX")"
trap 'rm -rf -- "$SB"' EXIT
mkdir -p "$SB"/{bin,etc,home/student/projekt,var/log}
printf 'praca semestralna\n' > "$SB/home/student/projekt/praca.txt"
printf 'konfiguracja\n' > "$SB/etc/wazny.conf"
printf 'log\n' > "$SB/var/log/system.log"
echo '[PRZED] Drzewo testowe:'
find "$SB" -mindepth 1 | sed "s|$SB|[SANDBOX]|"
APP_DIR=''
printf '\n[BŁĄD] Kod źródłowy: rm -rf "$APP_DIR/"*\n'
printf 'APP_DIR jest pusty: wzorzec staje się /*, a NIE katalogiem względnym.\n'
printf 'cd do piaskownicy niczego nie zmienia dla ścieżki bezwzględnej!\n'
printf 'Symulowane cele względne do pozornego / (tylko w %s):\n' "$SB"
for p in "$SB"/*; do printf '  /%s\n' "${p##*/}"; done
echo '[SYMULACJA] Usuwam wyłącznie elementy utworzonego katalogu testowego.'
# Faktyczny argument rm jest zakotwiczony w sprawdzonym prefiksie SB.
rm -rf -- "$SB"/*
[[ -z "$(find "$SB" -mindepth 1 -print -quit)" ]]
echo '[PO] Testowy katalog pusty. Na rzeczywistym / niczego nie wykonywano.'
echo '[NAPRAWA] Nie używaj $dir/* bez walidacji. Przykład: ${APP_DIR:?APP_DIR musi być niepusty}.'
if ( : "${APP_DIR:?APP_DIR musi być niepusty}" ) >/dev/null 2>&1; then
    echo '[BŁĄD TESTU] Pusta zmienna przeszła walidację.' >&2; exit 1
else
    echo '[OK] Walidacja odrzuciła pustą zmienną.'
fi
echo '[UWAGA] set -u chroni przed NIEUSTAWIONĄ zmienną, nie przed pustym ciągiem.'