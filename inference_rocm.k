namespace inference_rocm;

import std;
import .internal.inference_rocm_core;

struct RocmReceipt {
    ok:         bool = false,
    rc:         i64  = 0,
    wavefronts: i64  = 0,
    sum_out:    f64  = 0.0,
}

inline fn rocm_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "workgroup size must be multiple of 64 in 64..1024"; }
    if rc == 2 { return "LDS size exceeds 65536 bytes"; }
    return "empty input tensor";
}

inline fn submit_kernel(x: const f64[:], gain: f64, wg_size: i64, lds_bytes: i64) -> RocmReceipt {
    if wg_size < 64 || wg_size > 1024 || (wg_size % 64) != 0 {
        return RocmReceipt { ok: false, rc: 1, .. };
    }
    if lds_bytes < 0 || lds_bytes > 65536 {
        return RocmReceipt { ok: false, rc: 2, .. };
    }
    if x.len < 1 {
        return RocmReceipt { ok: false, rc: 3, .. };
    }
    var s = 0.0;
    for i in 0..x.len { s += x[i] * gain; }
    return RocmReceipt { ok: true, rc: 0, wavefronts: inference_rocm_core::wavefronts(wg_size), sum_out: s };
}
