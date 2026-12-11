#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
failed=0
check() {
  if ! grep -q "$2" "build/jaspr/$1"; then
    echo "$1: missing $2"
    failed=1
  fi
}
for page in index.html meni/index.html termini/index.html privatnost/index.html brisanje-naloga/index.html; do
  check "$page" '<html lang="sr-Latn"'
  check "$page" '<title>'
  check "$page" '<meta name="description"'
done
check index.html 'Radno vreme'
check meni/index.html 'din.</span>'
check termini/index.html '<!--@slot_picker'
check privatnost/index.html 'Koje podatke čuvamo'
check brisanje-naloga/index.html 'Obriši nalog'
check index.html 'href="/brisanje-naloga"'
[ "$failed" -eq 0 ] && echo "All pages have their text, title and description."
exit "$failed"
