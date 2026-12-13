#!/usr/bin/env bash
# GPT: przykład destrukcji nagłówka pierwotnego i odzyskiwania z kopii.
# Operujemy TYLKO na zwykłym pliku, nigdy na /dev/*.
set -euo pipefail
[[ $# -eq 0 || "${1:-}" == sandbox ]] || { echo 'Tryb real wyłączony; użycie: 07_dd_wipe.sh [sandbox]' >&2; exit 2; }
command -v sgdisk >/dev/null 2>&1 || { echo 'Potrzebny sgdisk (pakiet gptfdisk).' >&2; exit 3; }
SB="$(mktemp -d "${TMPDIR:-/tmp}/sec-lab-gpt.XXXXXXXX")"
trap 'rm -rf -- "$SB"' EXIT
IMG="$SB/dysk.img"; BACKUP="$SB/gpt.backup"
truncate -s 64M "$IMG"
echo '[PRZED] Tworzę GPT na obrazie 64 MiB (bez losetup i urządzeń blokowych).'
sgdisk --clear "$IMG" >/dev/null
sgdisk -n 1:2048:0 -t 1:8300 "$IMG" >/dev/null
sgdisk -b "$BACKUP" "$IMG" >/dev/null
sgdisk -p "$IMG"
echo '[MODEL] LBA0 = protective MBR, LBA1 = nagłówek główny GPT, LBA2.. = wpisy.'
echo '[DESTRUKCJA] Zeruję pierwsze 34 sektory WYŁĄCZNIE pliku-dysku.'
dd if=/dev/zero of="$IMG" bs=512 count=34 conv=notrunc status=none
echo '[PO] Weryfikacja; kopia zapasowa GPT pozostała na końcu obrazu.'
sgdisk -v "$IMG" || true
echo '[ODZYSKIWANIE] Przywracam tablicę z wcześniej zapisanej kopii GPT.'
sgdisk -l "$BACKUP" "$IMG" >/dev/null
sgdisk -v "$IMG"
sgdisk -p "$IMG"
echo '[OK] Operowano tylko na pliku, bez dostępu do prawdziwych dysków.'