import std;
import fs_acl from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for allow in 0..8 {
        for deny in 0..8 {
            if (allow + deny) % 2 != 0 && deny != 2 { continue; }
            var acl = fs_acl::AclTable { .. };
            let _ = fs_acl::add_entry(acl, 5, allow, false);
            let _ = fs_acl::add_entry(acl, 5, deny, true);
            var eff: i64 = -1;
            let rc = fs_acl::read_acl(acl, 5, eff);
            let exp_mask = allow & (~deny) & 7;
            // Expect whether write bit (2) is granted
            let want_write = (exp_mask & 2) != 0;
            let got_write = (eff & 2) != 0;
            let ok = rc == 0 && eff == exp_mask;
            law(k, want_write, got_write, ok);
            k += 1;
        }
    }
}
