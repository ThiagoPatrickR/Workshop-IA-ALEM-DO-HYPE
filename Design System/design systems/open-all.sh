#!/bin/bash
# Abre todos os index.html no navegador padrão

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

find "$DIR" -name "index.html" -type f | while read -r file; do
    echo "Abrindo: $file"
    xdg-open "$file" >/dev/null 2>&1
    sleep 0.3
done
