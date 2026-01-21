module sui_pass::scalping_rule {
    use sui::transfer_policy::{
        Self,
        TransferPolicy,
        TransferPolicyCap,
        TransferRequest
    };
    use sui_pass::ticket::Ticket;

    // --- Error ---
    const EPriceTooHigh: u64 = 0;

    // -- Witness --- 
    public struct Rule has drop {}

    // --- Configuration ---
    public struct Config has store, drop {
        max_price: u64
    }

    // --- Admin Function ---
    public fun add(
        policy: &mut TransferPolicy<Ticket>,
        cap: &TransferPolicyCap<Ticket>,
        max_price: u64
    ){
        transfer_policy::add_rule(
            Rule {}, // The Witness identifying this rule
            policy,
            cap,
            Config {max_price}
        );
    }

    // --- Buyer Function ---
    public fun prove(
        policy: &TransferPolicy<Ticket>,
        request: &mut TransferRequest<Ticket>,

    ) {
        // Read the config stored in the policy for this specific Rule
        let config:&Config = transfer_policy::get_rule(Rule {}, policy);

        // Check the actual price paid in the trade
        let paid = transfer_policy::paid(request);

        // Enforce Logic
        assert!(paid <= config.max_price, EPriceTooHigh);

        // Stamp the request as valid
        transfer_policy::add_receipt(Rule {}, request);
    }
}