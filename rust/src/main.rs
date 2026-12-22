use postgres::{Config, NoTls, SimpleQueryMessage};
use std::env;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let selected = env::args()
        .nth(1)
        .unwrap_or_else(|| "0".into())
        .parse::<usize>()?;
    if selected > 10 {
        return Err("query 1..10".into());
    }
    let mut config = Config::new();
    config
        .host(&env::var("PGHOST")?)
        .port(env::var("PGPORT")?.parse()?)
        .user(&env::var("PGUSER")?)
        .dbname(&env::var("PGDATABASE")?);
    if let Ok(p) = env::var("PGPASSWORD") {
        config.password(p);
    }
    let mut db = config.connect(NoTls)?;
    let sql = include_str!("../../sql/queries.sql");
    for (n, stmt) in sql.split(';').filter(|s| !s.trim().is_empty()).enumerate() {
        if selected != 0 && selected != n + 1 {
            continue;
        }
        println!("Q{}", n + 1);
        for msg in db.simple_query(stmt)? {
            if let SimpleQueryMessage::Row(row) = msg {
                let cells: Vec<_> = (0..row.len())
                    .map(|i| row.get(i).unwrap_or("NULL"))
                    .collect();
                println!("{}", cells.join(" | "));
            }
        }
    }
    Ok(())
}
