import std;
import business_tax from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var tbl = business_tax::TaxTable { .. };
    business_tax::add_rate(tbl, 1, 100, 600);
    business_tax::add_rate(tbl, 1, 200, 1300);
    var idx: i64 = 0;
    let regs: const i64[2] = [1, 2];
    let days: const i64[8] = [-1, 0, 50, 100, 150, 200, 250, 300];
    for ri in 0..2 {
        for di in 0..8 {
            let exp = regs[ri] == 1 && days[di] >= 100;
            let r = business_tax::map_rate(tbl, regs[ri], days[di]);
            let wr = if days[di] >= 200 { 1300 } else { 600 };
            let post = if exp { r.rc == 0 && r.rate_bps == wr } else { r.rc > 0 };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
