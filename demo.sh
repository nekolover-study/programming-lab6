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
cargo run --manifest-path Rust/Cargo.toml --release --quiet > result-rust.txt
diff -u result-cpp.txt result-rust.txt
cat result-cpp.txt
"$temp/birds" 9
cargo run --manifest-path Rust/Cargo.toml --release --quiet -- 4
