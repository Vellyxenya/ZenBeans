# ZenBean System Architecture

## Data Schema (Rust-Side)
```rust
pub struct DayEntry {
    pub id: String,           // UUID
    pub date: i64,            // Timestamp
    pub mood_type: u8,        // 1-5
    pub activities: Vec<u16>, // IDs of activity stickers
    pub note: String,
    pub photo_path: Option<String>,
}
```

## UI Layer (Flutter-Side)
- **State Management**: Riverpod (for clean, testable state).
- **Visuals**: Use `CustomPainter` for the grid to ensure it handles thousands of "beans" without lag.
- **Animations**: Use the `flutter_animate` package for the "pop" effect when selecting a bean.

## FFI Interface Layer
Communication between Flutter and Rust will be designed using `flutter_rust_bridge`.
Key functions required:
- `save_entry(entry: DayEntry)`
- `get_entries_for_month(month: u8, year: u32) -> Vec<DayEntry>`
- `sync_with_cloud()`
