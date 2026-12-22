#!/usr/bin/env bash
# Одноразовый кластер, доступный только владельцу через локальный сокет.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$(pg_config --bindir):$PATH"
temp=$(mktemp -d)
export PGHOST=$temp PGUSER=observer PGPORT=55432 PGDATABASE=birds
initdb -U "$PGUSER" -D "$temp/data" --no-locale -E UTF8 --auth-local=trust --auth-host=reject >/dev/null
pg_ctl -D "$temp/data" -o "-c listen_addresses='' -k $temp -p $PGPORT" -l "$temp/server.log" -w start
trap 'pg_ctl -D "$temp/data" -m fast -w stop' EXIT
createdb birds
psql -X -v ON_ERROR_STOP=1 -f sql/schema.sql
g++ -std=c++20 -Wall -Wextra C++/main.cpp -lpq -o "$temp/birds"
"$temp/birds" > result-cpp.txt
cargo build --manifest-path Rust/Cargo.toml --target-dir "$temp/target" --release --quiet
rust="$temp/target/release/lab6"
"$rust" > result-rust.txt
diff -u result-cpp.txt result-rust.txt
cat result-cpp.txt
"$temp/birds" 9
"$rust" 4
# Сверяем каждый запрос отдельно и сопоставляем с полным выводом.
: > "$temp/combined"
for i in {1..10}; do
  "$temp/birds" "$i" > "$temp/cpp"
  "$rust" "$i" > "$temp/rust"
  diff -u "$temp/cpp" "$temp/rust"
  grep -qx "Q$i" "$temp/cpp"
  cat "$temp/cpp" >> "$temp/combined"
done
diff -u result-cpp.txt "$temp/combined"
echo "OK: all ten queries match"
# Дополнительная площадка без выходов в одноразовой базе.
psql -X -v ON_ERROR_STOP=1 -c "INSERT INTO sites VALUES (99, 'Пробный участок', 'лес')"
"$temp/birds" 2 > "$temp/new-cpp"
"$rust" 2 > "$temp/new-rust"
diff -u "$temp/new-cpp" "$temp/new-rust"
grep -Fx 'Пробный участок | 0' "$temp/new-cpp"
