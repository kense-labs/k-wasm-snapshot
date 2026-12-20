import std;
import wasm_snapshot from "..";

fn main() {
    let st = wasm_snapshot::InstanceState { trapped: false, pages: 2, globals: 4, fuel_left: 50 };
    let r = wasm_snapshot::snapshot_instance(st, 176); // 16 + 128 + 32 = 176
    assert(r.ok && r.bytes == 176 && r.checksum == 180);

    let small = wasm_snapshot::snapshot_instance(st, 100);
    assert(!small.ok && small.rc == 2);
    assert(wasm_snapshot::snapshot_diagnostic(small.rc) == "snapshot exceeds byte budget");

    let tr = wasm_snapshot::InstanceState { trapped: true, .. };
    assert(!wasm_snapshot::snapshot_instance(tr, 512).ok);
    print("E2E OK");
}
