namespace business_tax_core;

import std;

inline fn valid_bps(bps: i64) -> bool {
    return bps >= 0 && bps <= 5000;
}
