namespace business_tax;

import std;
import .internal.business_tax_core;

struct TaxTable {
    count:     i64     = 0,
    regions:   i64[16] = [0; 16],
    eff_days:  i64[16] = [0; 16],
    rates_bps: i64[16] = [0; 16],
}

struct TaxRateMatch {
    ok:            bool = false,
    rc:            i64  = 0,
    rate_bps:      i64  = 0,
    effective_day: i64  = 0,
}

inline fn tax_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_region_or_day"; }
    return "no_effective_tax_rate_version";
}

inline fn add_rate(tbl: TaxTable&, region: i64, eff_day: i64, rate_bps: i64) -> bool {
    if region <= 0 || eff_day < 0 || !business_tax_core::valid_bps(rate_bps) || tbl.count >= 16 { return false; }
    let i = tbl.count;
    let ii = i & 15;
    tbl.regions[ii] = region; tbl.eff_days[ii] = eff_day; tbl.rates_bps[ii] = rate_bps;
    tbl.count = i + 1;
    return true;
}

inline fn map_rate(tbl: TaxTable&, region: i64, day: i64) -> TaxRateMatch {
    if region <= 0 || day < 0 {
        return TaxRateMatch { ok: false, rc: 1, .. };
    }
    var best_day:  i64 = -1;
    var best_rate: i64 = 0;
    for i in 0..16 {
        if i >= tbl.count { break; }
        if tbl.regions[i] == region && tbl.eff_days[i] <= day && tbl.eff_days[i] >= best_day {
            best_day = tbl.eff_days[i];
            best_rate = tbl.rates_bps[i];
        }
    }
    if best_day < 0 {
        return TaxRateMatch { ok: false, rc: 2, .. };
    }
    return TaxRateMatch { ok: true, rc: 0, rate_bps: best_rate, effective_day: best_day };
}
