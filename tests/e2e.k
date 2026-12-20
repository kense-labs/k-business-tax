import std;
import business_tax from "..";

fn main() {
    var tbl = business_tax::TaxTable { .. };
    assert(business_tax::add_rate(tbl, 1, 100, 800));
    assert(business_tax::add_rate(tbl, 1, 200, 1000));
    let r1 = business_tax::map_rate(tbl, 1, 150);
    assert(r1.ok && r1.rate_bps == 800);
    let r2 = business_tax::map_rate(tbl, 1, 250);
    assert(r2.ok && r2.rate_bps == 1000);

    let miss = business_tax::map_rate(tbl, 1, 50);
    assert(!miss.ok && miss.rc == 2);
    assert(business_tax::tax_diagnostic(miss.rc) == "no_effective_tax_rate_version");

    let b1 = business_tax::map_rate(tbl, 0, 100);
    assert(!b1.ok && b1.rc == 1);
    assert(business_tax::tax_diagnostic(0) == "ok");
    assert(business_tax::tax_diagnostic(1) == "invalid_region_or_day");
    print("E2E OK");
}
