import std;
import math;
import inference_rocm from "..";

fn main() {
    let x = [1.0, 2.0, 3.0];
    let r = inference_rocm::submit_kernel(x[..], 2.5, 256, 4096);
    assert(r.ok && r.wavefronts == 4 && abs(r.sum_out - 15.0) < 1.0e-12);

    let bad = inference_rocm::submit_kernel(x[..], 1.0, 96, 0);
    assert(!bad.ok && bad.rc == 1);
    assert(inference_rocm::rocm_diagnostic(bad.rc) == "workgroup size must be multiple of 64 in 64..1024");

    let b2 = inference_rocm::submit_kernel(x[..], 1.0, 64, 70000);
    assert(!b2.ok && b2.rc == 2);
    var empty_x: f64[>..] = [];
    let b3 = inference_rocm::submit_kernel(empty_x[..], 1.0, 64, 0);
    assert(!b3.ok && b3.rc == 3);
    assert(inference_rocm::rocm_diagnostic(0) == "ok");
    assert(inference_rocm::rocm_diagnostic(2) == "LDS size exceeds 65536 bytes");
    assert(inference_rocm::rocm_diagnostic(3) == "empty input tensor");
    print("E2E OK");
}
