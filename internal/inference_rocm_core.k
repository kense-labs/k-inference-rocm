namespace inference_rocm_core;

import std;

inline fn wavefronts(wg_size: i64) -> i64 { return wg_size / 64; }
