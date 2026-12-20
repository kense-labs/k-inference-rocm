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
    print("E2E OK");
}
