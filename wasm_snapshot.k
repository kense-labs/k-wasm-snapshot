namespace wasm_snapshot;

import std;
import .internal.wasm_snapshot_core;

struct InstanceState {
    trapped:   bool = false,
    pages:     i64  = 1,
    globals:   i64  = 2,
    fuel_left: i64  = 100,
}

struct SnapshotMeta {
    ok:       bool = false,
    rc:       i64  = 0,
    bytes:    i64  = 0,
    checksum: i64  = 0,
}

inline fn snapshot_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "cannot snapshot trapped or invalid instance"; }
    return "snapshot exceeds byte budget";
}

inline fn snapshot_instance(st: const InstanceState&, max_snapshot_bytes: i64) -> SnapshotMeta {
    if st.trapped || st.pages < 0 || st.globals < 0 || st.fuel_left < 0 || max_snapshot_bytes <= 0 {
        return SnapshotMeta { ok: false, rc: 1, .. };
    }
    let total_bytes = wasm_snapshot_core::snapshot_size(st.pages, st.globals);
    if total_bytes > max_snapshot_bytes {
        return SnapshotMeta { ok: false, rc: 2, .. };
    }
    let csum = st.pages * 31 + st.globals * 17 + st.fuel_left;
    return SnapshotMeta { ok: true, rc: 0, bytes: total_bytes, checksum: csum };
}
