/// DEX Math Module - AMM calculations
/// Contains mathematical functions for constant product AMM
module dex::math;

// ===== Constants =====
/// Fee denominator (basis points: 10000 = 100%)
const FEE_DENOMINATOR: u64 = 10000;

// ===== Error Codes =====
const E_ZERO_AMOUNT: u64 = 0;
const E_RESERVES_EMPTY: u64 = 5;

// ===== Square Root Functions =====

/// Calculate square root using Newton's method (Babylonian method)
/// Used for initial LP token calculation: LP = sqrt(x * y)
public fun sqrt(x: u64): u64 {
    if (x == 0) {
        return 0;
    };
    let mut z = x;
    let mut y = (x + 1) / 2;
    while (y < z) {
        z = y;
        y = (x / y + y) / 2;
    };
    z
}

/// Calculate square root for u128 (for large intermediate values)
public fun sqrt_u128(x: u128): u128 { 
    if (x == 0) {
        return 0;
    };
    let mut z = x;
    let mut y = (x + 1) / 2;
    while (y < z) {
        z = y;
        y = (x / y + y) / 2;
    };
    z
 }

// ===== Utility Functions =====

/// Return the minimum of two values
public fun min(a: u64, b: u64): u64 {
    if (a < b) { a } else { b }
}

/// Return the maximum of two values
public fun max(a: u64, b: u64): u64 {
    if (a > b) { a } else { b }
}

// ===== AMM Calculation Functions =====

/// Calculate output amount for a swap using constant product formula with fees
///
/// Formula: dy = (dx * (FEE_DENOMINATOR - fee_bps) * y) / (x * FEE_DENOMINATOR + dx * (FEE_DENOMINATOR - fee_bps))
/// For 0.3% fee: dy = (dx * 997 * y) / (x * 1000 + dx * 997)
public fun calculate_swap_output(
    amount_in: u64,
    reserve_in: u64,
    reserve_out: u64,
    fee_bps: u64,
): u64 {
    if (amount_in == 0) {
        abort E_ZERO_AMOUNT;
    };
    if (reserve_in == 0 || reserve_out == 0) {
        abort E_RESERVES_EMPTY;
    };
    let fee_numerator = FEE_DENOMINATOR - fee_bps;
    let amount_in_with_fee = amount_in * fee_numerator;
    let numerator = amount_in_with_fee * reserve_out;
    let denominator = reserve_in * FEE_DENOMINATOR + amount_in_with_fee;
    numerator / denominator
}
/// Calculate initial LP tokens using geometric mean
/// LP = sqrt(amount_x * amount_y)
public fun calculate_initial_lp(amount_x: u64, amount_y: u64): u64 {
    sqrt(amount_x * amount_y)
}   

/// Calculate LP tokens for subsequent deposits
/// LP = min(dx/x, dy/y) * total_lp
public fun calculate_subsequent_lp(
    amount_x: u64,
    amount_y: u64,
    reserve_x: u64,
    reserve_y: u64,
    lp_supply: u64,
): u64 {
    let lp_from_x = (amount_x * lp_supply) / reserve_x;
    let lp_from_y = (amount_y * lp_supply) / reserve_y;
    min(lp_from_x, lp_from_y)
}

/// Calculate token amounts to return when removing liquidity
/// amount_out = (lp_burned / total_lp) * reserve
public fun calculate_remove_liquidity(
    lp_amount: u64,
    lp_supply: u64,
    reserve_x: u64,
    reserve_y: u64,
): (u64, u64) {
    let amount_x = (lp_amount * reserve_x) / lp_supply;
    let amount_y = (lp_amount * reserve_y) / lp_supply;
    (amount_x, amount_y)
}

/// Get the fee denominator constant
public fun fee_denominator(): u64 {
    FEE_DENOMINATOR
}
