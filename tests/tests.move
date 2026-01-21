#[test_only]
module sui_pass::tests{
    use std::string::utf8;
    use sui::test_scenario::{Self as scenario, Scenario};
    use sui::package::Publisher;
    use sui::transfer_policy::{Self};
    use sui_pass::ticket::{Self, Ticket, OrganizerCap};
    use sui_pass::scalping_rule;

    const ADMIN: address = @0xA;
    const USER1: address = @0xB;

    fun setup(): Scenario {
        scenario::begin(ADMIN)
    }

    // Organizer can mint a ticket
    #[test]
    fun test_ticket_mint(){
        let mut sc = setup();
        {
            let ctx = scenario::ctx(&mut sc);
            ticket::test_init(ctx);
        };

        scenario::next_tx(&mut sc, ADMIN);
        {

            // Create Organizer
            let cap =  scenario::take_from_address<OrganizerCap>(&sc, ADMIN);
            let ctx = scenario::ctx(&mut sc);

            // Mint ticket
            ticket::mint(
                &cap,
                utf8(b"Concert"),
                utf8(b"VIP Entry"),
                utf8(b"EVENT_001"),
                USER1,
                ctx
            );

            scenario::return_to_address<OrganizerCap>(ADMIN, cap);
        };
        scenario::end(sc);
    }

    // Transfer policy rule can be added
    #[test]
    fun test_add_scalping_rule() {

        let mut sc = setup();

        {
            let ctx = scenario::ctx(&mut sc);
            ticket::test_init(ctx);
        };

        scenario::next_tx(&mut sc, ADMIN);
        {
            let publisher = scenario::take_from_address<Publisher>(&sc, ADMIN);
            let ctx = scenario::ctx(&mut sc);
            
            // 1. Create NEW objects
            let (mut policy, cap) = transfer_policy::new<Ticket>(&publisher, ctx);

            scalping_rule::add(
                &mut policy,
                &cap,
                100 
            );

            transfer::public_share_object(policy);
            transfer::public_transfer(cap, ADMIN);

            scenario::return_to_address(ADMIN, publisher);
        };

        scenario::end(sc);
    }

    // Transfer allowed when price <= max_price
    #[test]
    fun test_transfer_allowed(){
        let mut sc = setup();

        {

            let ctx = scenario::ctx(&mut sc);
            ticket::test_init(ctx);
        };

        // Mint Ticket
        scenario::next_tx(&mut sc, ADMIN);
        {
            let cap = scenario::take_from_address<OrganizerCap>(&sc, ADMIN);
            let ctx = scenario::ctx(&mut sc);

            ticket::mint(
                &cap,
                utf8(b"Concert"),
                utf8(b"VIP"),
                utf8(b"E1"),
                ADMIN,
                ctx
            );

            scenario::return_to_address(ADMIN, cap);
        };

        // Policy + Transfer
        scenario::next_tx(&mut sc, ADMIN);
        {
            let publisher = scenario::take_from_address<Publisher>(&sc, ADMIN);
            let ctx = scenario::ctx(&mut sc);

            let (mut policy, cap) = transfer_policy::new<Ticket>(&publisher, ctx);
            scalping_rule::add(&mut policy, &cap, 100);

            let ticket_obj = scenario::take_from_address<Ticket>(&sc, ADMIN);

            let ticket_id = object::id(&ticket_obj);
            let mut req = transfer_policy::new_request<Ticket>(
                ticket_id,
                80,
                 ticket_id
            );
            scalping_rule::prove(&policy, &mut req);
            transfer_policy::confirm_request(&policy,   req);

             transfer::public_share_object(policy); // Share the policy
             transfer::public_transfer(cap, ADMIN); // Give Admin the cap

            scenario::return_to_address(ADMIN, publisher);
            scenario::return_to_address(ADMIN, ticket_obj);
        };

        scenario::end(sc);
    }



    #[test]
    #[expected_failure(abort_code = scalping_rule::EPriceTooHigh)]
    fun test_transfer_reject_high_price(){
        let mut sc = setup();

        {
            let ctx = scenario::ctx(&mut sc);
            ticket::test_init(ctx);
        };

        // Mint Ticket
        scenario::next_tx(&mut sc, ADMIN);
        {
            let cap = scenario::take_from_address<OrganizerCap>(&sc, ADMIN);
            let ctx = scenario::ctx(&mut sc);

            ticket::mint(
                &cap,
                utf8(b"Concert"),
                utf8(b"VIP"),
                utf8(b"E1"),
                ADMIN,
                ctx
            );

            scenario::return_to_address(ADMIN, cap);
        };

        // Apply policy + fail transfer
        scenario::next_tx(&mut sc, ADMIN);
        {
            let publisher = scenario::take_from_address<Publisher>(&sc, ADMIN);
            let ctx = scenario::ctx(&mut sc);
            let (mut policy, cap) = transfer_policy::new<Ticket>(&publisher, ctx);
            scalping_rule::add(&mut policy, &cap, 100);

            let ticket_obj = scenario::take_from_address<Ticket>(&sc, ADMIN);

            // Price above max_price -> must abort
            let ticket_id = object::id(&ticket_obj);
            let mut req = transfer_policy::new_request<Ticket>(
                ticket_id,
                200,
                 ticket_id
            );
            scalping_rule::prove(&policy, &mut req);
            transfer_policy::confirm_request(&policy, req);

            scenario::return_to_address(ADMIN, policy);
            scenario::return_to_address(ADMIN, cap);
            scenario::return_to_address(ADMIN, publisher);
            scenario::return_to_address(ADMIN, ticket_obj);
        };

        scenario::end(sc);
    }


}

