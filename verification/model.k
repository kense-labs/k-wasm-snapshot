import std;
import wasm_snapshot from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let budgets = [64, 96, 160];
    for trapped in 0..2 {
        for pages in 0..3 {
            for gl in 0..3 {
                for bi in 0..3 {
                    let bud = budgets[bi];
                    let st = wasm_snapshot::InstanceState { trapped: trapped == 1, pages: pages, globals: gl, fuel_left: 10 };
                    let sz = 16 + pages * 64 + gl * 8;
                    let exp = trapped == 0 && sz <= bud;
                    let r = wasm_snapshot::snapshot_instance(st, bud);
                    let post = if exp { r.rc == 0 && r.bytes == sz && r.checksum == pages * 31 + gl * 17 + 10 } else { r.rc > 0 };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
