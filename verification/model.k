import std;
import mail_pop3 from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let resps = [
        "+OK\n.\n",
        "+OK\n1 100\n.\n",
        "+OK\n1 100\n2 150\n.\n",
        "-ERR nope\n",
        "+OK\n1 100\n",
    ];
    let tots = [0, 100, 250, -1, -1];
    let cnts = [0, 1, 2, 0, 0];
    let quotas = [0, 100, 250, 300];
    for ri in 5 {
        for qi in 4 {
            let r = mail_pop3::list_mailbox(resps[ri], quotas[qi]);
            let exp = tots[ri] >= 0 && tots[ri] <= quotas[qi];
            let post = if exp {
                r.rc == 0 && r.msg_count == cnts[ri] && r.total_octets == tots[ri]
            } else {
                r.rc != 0
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
