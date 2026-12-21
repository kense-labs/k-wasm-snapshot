namespace wasm_snapshot_core;

import std;

inline fn snapshot_size(pages: i64, globals: i64) -> i64 {
    return 16 + pages * 64 + globals * 8;
}
