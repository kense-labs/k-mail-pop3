namespace mail_pop3_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn parse_u(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var v: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 100000000 { return -1; }
    }
    return v;
}

inline fn parse_pair(line: const u8[:], msg_id: i64&, octets: i64&) -> bool {
    var sp: i64 = -1;
    for i in line.len { if line[i] == 32 { sp = i; break; } }
    if sp <= 0 || sp + 1 >= line.len { return false; }
    let a = parse_u(line[..sp]);
    let b = parse_u(line[sp + 1..]);
    if a <= 0 || b < 0 { return false; }
    msg_id = a;
    octets = b;
    return true;
}
