namespace fs_acl;
import std;
import .internal.fs_acl_core;

struct AclTable {
    count: i64 = 0,
    // principal 0 = everyone wildcard, >0 = specific uid/gid
    principals: i64[32]  = [0; 32],
    masks:      i64[32]  = [0; 32],
    denies:     bool[32] = [false; 32],
}

inline fn acl_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid principal or permission mask"; }
    return "acl table full";
}

inline fn reset_acl(acl: AclTable&) {
    acl.count = 0;
}

inline fn add_entry(acl: AclTable&, principal: i64, mask: i64, is_deny: bool) -> i64 {
    if principal < 0 || mask < 0 || mask > 7 { return 1; }
    if acl.count >= 32 { return 2; }
    acl.principals[(acl.count) & 31] = principal;
    acl.masks[(acl.count) & 31] = mask;
    acl.denies[(acl.count) & 31] = is_deny;
    acl.count += 1;
    return 0;
}

inline fn read_acl(acl: AclTable&, principal: i64, effective_mask: i64&) -> i64 {
    effective_mask = 0;
    if principal < 0 { return 1; }
    var allow_bits: i64 = 0;
    var deny_bits:  i64 = 0;
    fs_acl_core::collect_bits(acl.principals, acl.masks, acl.denies, acl.count, principal, allow_bits, deny_bits);
    effective_mask = allow_bits & (~deny_bits) & 7;
    return 0;
}

inline fn check_access(acl: AclTable&, principal: i64, required_mask: i64) -> bool {
    if principal < 0 || required_mask < 0 || required_mask > 7 { return false; }
    var eff: i64 = 0;
    if read_acl(acl, principal, eff) != 0 { return false; }
    return (eff & required_mask) == required_mask;
}

inline fn remove_principal(acl: AclTable&, principal: i64) -> i64 {
    if principal < 0 { return 0; }
    var write_idx: i64 = 0;
    var removed: i64 = 0;
    for i in acl.count {
        if acl.principals[i & 31] == principal {
            removed += 1;
        } else {
            if write_idx != i {
                acl.principals[write_idx & 31] = acl.principals[i & 31];
                acl.masks[write_idx & 31] = acl.masks[i & 31];
                acl.denies[write_idx & 31] = acl.denies[i & 31];
            }
            write_idx += 1;
        }
    }
    acl.count = write_idx;
    return removed;
}

inline fn format_mode(mask: i64, out: u8[>..]&) {
    out.clear();
    out.push(if (mask & 4) != 0 { 114 } else { 45 });
    out.push(if (mask & 2) != 0 { 119 } else { 45 });
    out.push(if (mask & 1) != 0 { 120 } else { 45 });
}
