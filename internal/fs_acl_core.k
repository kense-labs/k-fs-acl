namespace fs_acl_core;
import std;

inline fn collect_bits(principals: const i64[32]&, masks: const i64[32]&, denies: const bool[32]&, n: i64, target: i64, allow_out: i64&, deny_out: i64&) {
    allow_out = 0;
    deny_out = 0;
    for i in n {
        if principals[(i) & 31] == target || principals[(i) & 31] == 0 {
            if denies[(i) & 31] {
                deny_out |= masks[(i) & 31];
            } else {
                allow_out |= masks[(i) & 31];
            }
        }
    }
}
