#!/bin/sh
# აწყობს index.html-ს: src/template.html-ში შრიფტებს ჩადებს, რომ ხელსაწყომ ინტერნეტის გარეშეც იმუშაოს.
# გაშვება: sh build.sh
set -e
cd "$(dirname "$0")"
TMP=$(mktemp -d)
b64() { base64 -i "$1" | tr -d '\n' > "$TMP/$2"; }
b64 fonts/DachiTheLynx-Regular.otf dachi
b64 fonts/BluebirdSans-Regular.ttf r
b64 fonts/BluebirdSans-Medium.ttf m
b64 fonts/BluebirdSans-SemiBold.ttf s
b64 fonts/BluebirdSans-Bold.ttf b
awk -v d="$TMP" '
BEGIN { getline v[1] < (d "/dachi"); getline v[2] < (d "/r"); getline v[3] < (d "/m"); getline v[4] < (d "/s"); getline v[5] < (d "/b");
  k[1]="__FONT_DACHI__"; k[2]="__BB_Regular__"; k[3]="__BB_Medium__"; k[4]="__BB_SemiBold__"; k[5]="__BB_Bold__" }
{ for (j=1;j<=5;j++) { i=index($0,k[j]); if (i) $0=substr($0,1,i-1) v[j] substr($0,i+length(k[j])) } print }' src/template.html > index.html
rm -rf "$TMP"
if grep -q -E "__FONT_DACHI__|__BB_" index.html; then echo "შეცდომა: შრიფტი ვერ ჩაიდო"; exit 1; fi
echo "მზადაა: index.html ($(wc -c < index.html | tr -d ' ') bytes)"
