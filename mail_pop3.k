namespace mail_pop3;
import std;
import .internal.mail_pop3_core;

struct Pop3List {
    ok:           bool = false,
    rc:           i64  = 0,
    msg_count:    i64  = 0,
    total_octets: i64  = 0,
}

inline fn pop3_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "pop3_err_or_missing_ok_banner"; }
    if rc == 2 { return "malformed_or_unterminated_list"; }
    if rc == 3 { return "mailbox_octet_quota_exceeded"; }
    return "unknown_pop3_error";
}

// Multi-line POP3 LIST response separated by '\n', ending with "."
inline fn list_mailbox(resp: const u8[:], max_octets: i64) -> Pop3List {
    if max_octets < 0 || resp.len < 3 || resp[..3] != "+OK" {
        return Pop3List { ok: false, rc: 1, .. };
    }
    var line_idx:     i64 = 0;
    var count:        i64 = 0;
    var total_octets: i64 = 0;
    var terminated = false;
    var start: i64 = 0;

    for i in 0..resp.len + 1 {
        if i == resp.len || resp[i] == 10 {
            var end = i;
            if end > start && resp[end - 1] == 13 { end -= 1; }
            let line = mail_pop3_core::_k_sub(resp[..], start, end);
            if line_idx == 0 {
                // banner already checked
            } else if line == "." {
                terminated = true;
                break;
            } else {
                var mid: i64 = 0;
                var oct: i64 = 0;
                if !mail_pop3_core::parse_pair(line, mid, oct) {
                    return Pop3List { ok: false, rc: 2, .. };
                }
                count += 1;
                total_octets += oct;
            }
            line_idx += 1;
            start = i + 1;
        }
    }
    if !terminated {
        return Pop3List { ok: false, rc: 2, .. };
    }
    if total_octets > max_octets {
        return Pop3List { ok: false, rc: 3, msg_count: count, total_octets: total_octets };
    }
    return Pop3List { ok: true, rc: 0, msg_count: count, total_octets: total_octets };
}
