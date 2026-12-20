import std;
import mail_pop3 from "..";

fn main() {
    // 01: valid POP3 LIST with 2 messages and empty mailbox
    let r1 = mail_pop3::list_mailbox("+OK 2 messages\r\n1 120\r\n2 380\r\n.\r\n", 500);
    assert(r1.ok && r1.msg_count == 2 && r1.total_octets == 500);
    let r0 = mail_pop3::list_mailbox("+OK 0\n.\n", 0);
    assert(r0.ok && r0.msg_count == 0 && r0.total_octets == 0);

    // 02: diagnostics for -ERR, missing terminator, quota exceeded
    let e1 = mail_pop3::list_mailbox("-ERR auth failed\n", 1000);
    assert(!e1.ok && e1.rc == 1 && mail_pop3::pop3_diagnostic(e1.rc) == "pop3_err_or_missing_ok_banner");
    let e2 = mail_pop3::list_mailbox("+OK\n1 100\n", 1000);
    assert(!e2.ok && e2.rc == 2 && mail_pop3::pop3_diagnostic(e2.rc) == "malformed_or_unterminated_list");
    let e3 = mail_pop3::list_mailbox("+OK\n1 200\n.\n", 199);
    assert(!e3.ok && e3.rc == 3 && mail_pop3::pop3_diagnostic(e3.rc) == "mailbox_octet_quota_exceeded");

    // 03: isolated replay
    let r2 = mail_pop3::list_mailbox("+OK\n1 50\n.\n", 50);
    assert(r2.ok && r2.msg_count == 1 && r2.total_octets == 50);
    // diagnostic coverage
    assert(mail_pop3::pop3_diagnostic(0) == "ok");
    assert(mail_pop3::pop3_diagnostic(1) == "pop3_err_or_missing_ok_banner");
    assert(mail_pop3::pop3_diagnostic(2) == "malformed_or_unterminated_list");
    assert(mail_pop3::pop3_diagnostic(3) == "mailbox_octet_quota_exceeded");
    assert(mail_pop3::pop3_diagnostic(99) == "unknown_pop3_error");
    assert(mail_pop3::pop3_diagnostic(-1) == "unknown_pop3_error");
    // edge coverage
    let e4 = mail_pop3::list_mailbox("+OK\n1 100", 1000);
    assert(!e4.ok && e4.rc == 2);
    print("E2E OK");
}
