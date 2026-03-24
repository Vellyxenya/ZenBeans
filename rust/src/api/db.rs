use rusqlite::{params, Connection, Result as SqlResult};
use serde::{Deserialize, Serialize};
use std::sync::RwLock;

static DB_PATH: RwLock<String> = RwLock::new(String::new());

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DayEntry {
    pub id: String,           // UUID
    pub date: i64,            // Timestamp (milliseconds since epoch)
    pub mood_type: u8,        // 1-5
    pub activities: Vec<u16>, // IDs of activity stickers
    pub note: String,
    pub photo_path: Option<String>,
}

#[flutter_rust_bridge::frb(sync)]
pub fn init_db(path: String) -> Result<(), String> {
    *DB_PATH.write().unwrap() = path.clone();
    let conn = Connection::open(&path).map_err(|e| e.to_string())?;
    
    conn.execute(
        "CREATE TABLE IF NOT EXISTS entries (
            id TEXT PRIMARY KEY,
            date INTEGER NOT NULL,
            mood_type INTEGER NOT NULL,
            activities TEXT NOT NULL,
            note TEXT NOT NULL,
            photo_path TEXT
        )",
        [],
    ).map_err(|e| e.to_string())?;
    
    Ok(())
}

fn get_conn() -> Result<Connection, String> {
    let path = DB_PATH.read().unwrap();
    if path.is_empty() {
        return Err("Database path not initialized. Call init_db first.".to_string());
    }
    Connection::open(&*path).map_err(|e| e.to_string())
}

pub fn save_entry(entry: DayEntry) -> Result<(), String> {
    let conn = get_conn()?;
    let activities_json = serde_json::to_string(&entry.activities).map_err(|e| e.to_string())?;
    
    conn.execute(
        "INSERT INTO entries (id, date, mood_type, activities, note, photo_path)
         VALUES (?1, ?2, ?3, ?4, ?5, ?6)
         ON CONFLICT(id) DO UPDATE SET
         date=excluded.date,
         mood_type=excluded.mood_type,
         activities=excluded.activities,
         note=excluded.note,
         photo_path=excluded.photo_path",
        params![
            entry.id,
            entry.date,
            entry.mood_type,
            &activities_json,
            entry.note,
            entry.photo_path
        ],
    ).map_err(|e| e.to_string())?;
    
    Ok(())
}

pub fn get_entries_for_month(month: u8, year: u32) -> Result<Vec<DayEntry>, String> {
    let conn = get_conn()?;
    
    let is_leap = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    let days_in_month = match month {
        2 => if is_leap { 29 } else { 28 },
        4 | 6 | 9 | 11 => 30,
        _ => 31,
    };
    
    let mut days_since_epoch: i64 = 0;
    for y in 1970..year {
        days_since_epoch += if (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0) { 366 } else { 365 };
    }
    
    let month_days = [0, 31, if is_leap {29} else {28}, 31, 30, 31, 30, 31, 31, 30, 31, 30];
    for m in 1..month {
        days_since_epoch += month_days[m as i64 as usize];
    }
    
    let start_ts = days_since_epoch * 24 * 60 * 60 * 1000;
    let end_ts = start_ts + (days_in_month as i64 * 24 * 60 * 60 * 1000) - 1;
    
    let mut stmt = conn.prepare(
        "SELECT id, date, mood_type, activities, note, photo_path 
         FROM entries WHERE date >= ?1 AND date <= ?2"
    ).map_err(|e| e.to_string())?;
    
    let entry_iter = stmt.query_map(params![start_ts, end_ts], |row| {
        let activities_str: String = row.get(3)?;
        let activities: Vec<u16> = serde_json::from_str(&activities_str).unwrap_or_default();
        
        Ok(DayEntry {
            id: row.get(0)?,
            date: row.get(1)?,
            mood_type: row.get(2)?,
            activities,
            note: row.get(4)?,
            photo_path: row.get(5)?,
        })
    }).map_err(|e| e.to_string())?;
    
    let mut entries = Vec::new();
    for entry in entry_iter {
        entries.push(entry.map_err(|e| e.to_string())?);
    }
    
    Ok(entries)
}

pub fn sync_with_cloud() -> Result<(), String> {
    Ok(())
}
