#!/usr/bin/env bash
# ЛК-4-Д: создание каталогов и токенов только для новых проектов.
set -euo pipefail
INPUT=${1:-projects.txt}
TOKEN_FILE=${2:-tokens.txt}
[[ -f "$INPUT" ]] || { echo "Нет входного файла: $INPUT" >&2; exit 1; }
created=0
skipped=0
while IFS= read -r project || [[ -n "$project" ]]; do
  project=${project%$'\r'}
  [[ -z "$project" || "$project" == \\#* ]] && continue
  if [[ "$project" == */* || "$project" == . || "$project" == .. ]]; then
    echo "Недопустимое имя проекта: $project" >&2
    exit 2
  fi
  if [[ -d "$project" ]]; then
    ((skipped+=1))
    continue
  fi
  if [[ -e "$project" ]]; then
    echo "Путь уже существует: $project" >&2
    exit 3
  fi
  mkdir -- "$project"
  token=$(openssl rand -hex 8)
  printf '%s:%s\n' "$project" "$token" >> "$TOKEN_FILE"
  ((created+=1))
done < "$INPUT"
printf 'Создано: %d; пропущено: %d\n' "$created" "$skipped"
