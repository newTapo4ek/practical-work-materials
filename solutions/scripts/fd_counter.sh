#!/usr/bin/env bash
# ЛК-9: счётчик; значение берётся из аргумента или одной строки stdin.
set -euo pipefail
if (( $# > 0 )); then a=$1; else
  IFS= read -r a || { echo 'Не удалось прочитать начальное значение из stdin' >&2; exit 1; }
fi
[[ "$a" =~ ^-?[0-9]+$ ]] || { echo 'Начальное значение должно быть целым числом' >&2; exit 2; }
while true; do echo "$a"; a=$((a + 1)); sleep 1; done
