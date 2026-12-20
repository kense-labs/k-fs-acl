import std;
import fs_acl from "..";

fn main() {
    var acl = fs_acl::AclTable { .. };
    // 01: allow everyone R+W (6), allow uid 10 X (1), deny uid 10 W (2) -> uid 10 gets R+X (5)
    assert(fs_acl::add_entry(acl, 0, 6, false) == 0);
    assert(fs_acl::add_entry(acl, 10, 1, false) == 0);
    assert(fs_acl::add_entry(acl, 10, 2, true) == 0);
    var eff: i64 = 0;
    assert(fs_acl::read_acl(acl, 10, eff) == 0 && eff == 5);
    assert(fs_acl::read_acl(acl, 20, eff) == 0 && eff == 6);

    // 02: invalid principal & mask diagnostics
    let rc_p = fs_acl::read_acl(acl, -1, eff);
    assert(rc_p == 1 && fs_acl::acl_diagnostic(rc_p) == "invalid principal or permission mask");
    assert(fs_acl::add_entry(acl, 1, 8, false) == 1);

    // 03: empty ACL grants 0
    var empty = fs_acl::AclTable { .. };
    assert(fs_acl::read_acl(empty, 1, eff) == 0 && eff == 0);
    print("E2E OK");
}
