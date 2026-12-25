#!/usr/bin/env bash
# Проверка меток времени. Архивы и пароль не нужны.
set -e
cd "$(dirname "$0")"
CA=freetsa-cacert.pem
if [ ! -f "$CA" ]; then
  curl -fsS -o "$CA" https://freetsa.org/files/cacert.pem
fi
for F in full-system.7z phone-publisher.7z; do
  echo "== $F =="
  SUM=$(cut -d' ' -f1 "$F.sha256")
  echo "SHA-256: $SUM"
  if [ -f "$F" ]; then
    sha256sum -c "$F.sha256"
  fi
  openssl ts -verify -digest "$SUM" -in "$F.tsr" -CAfile "$CA" -untrusted freetsa-tsa.crt 2>/dev/null
  openssl ts -reply -in "$F.tsr" -text 2>/dev/null | grep "Time stamp"
  if command -v ots >/dev/null 2>&1; then
    ots verify -d "$SUM" "$F.ots" 2>/dev/null || echo "Bitcoin: метка ещё не подтверждена или нет локального узла Bitcoin"
  fi
done
