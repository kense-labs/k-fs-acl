import std;
import fs_acl from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    var acl = fs_acl::AclTable { .. };
    for allow in 0..8 {
        for deny in 0..8 {
            if (allow + deny) % 2 != 0 && deny != 2 { continue; }
            fs_acl::reset_acl(acl);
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
    fs_acl::reset_acl(acl);
    let _ = fs_acl::add_entry(acl, 0, 6, false);
    let _ = fs_acl::add_entry(acl, 10, 2, true);
    let has_r = fs_acl::check_access(acl, 10, 4);
    let has_w = fs_acl::check_access(acl, 10, 2);
    let rem = fs_acl::remove_principal(acl, 10);
    var m: u8[>..] = [];
    fs_acl::format_mode(5, m);
    law(k, true, has_r && !has_w, rem == 1 && m[..] == "r-x");
}
