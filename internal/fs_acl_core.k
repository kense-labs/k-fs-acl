namespace fs_acl_core;
import std;

fn collect_bits(principals: i64[32], masks: i64[32], denies: bool[32], n: i64, target: i64, allow_out: i64&, deny_out: i64&) {
    allow_out = 0;
    deny_out = 0;
    for i in n {
        if principals[i] == target || principals[i] == 0 {
            if denies[i] {
                deny_out |= masks[i];
            } else {
                allow_out |= masks[i];
            }
        }
    }
}
