import std;
import math;
import inference_rocm from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let wgs = [32, 64, 96, 1024, 1088];
    let x = [2.0, 4.0];
    for wi in 0..5 {
        let wg = wgs[wi];
        for lds_ok in 0..2 {
            let lds = if lds_ok == 1 { 16384 } else { 70000 };
            let res = inference_rocm::submit_kernel(x[..], 2.0, wg, lds);
            let expected = wg >= 64 && wg <= 1024 && (wg % 64) == 0 && lds_ok == 1;
            let post = if expected {
                res.rc == 0 && res.wavefronts == wg / 64 && abs(res.sum_out - 12.0) < 1.0e-12
            } else {
                res.rc > 0
            };
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
