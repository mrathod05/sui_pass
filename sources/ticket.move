/// Module: tickets
module sui_pass::ticket {

    use std::string::{String, utf8};
    use sui::package;
    use sui::display;
    
    // --- OTW ---
    public struct TICKET has drop {} 

    // --- Objects ---

    /// The NFT 
    public struct Ticket has key, store {
        id: UID,
        name: String,
        description: String,
        event_id: String
    }

    /// Capability for the Event Organizer
    public struct OrganizerCap has key, store {
        id:UID
    }

    // --- Init ---
    fun init(otw: TICKET, ctx: &mut TxContext) {
        let keys = vector[
            utf8(b"name"),
            utf8(b"description"),
            utf8(b"image_url"),
        ];

        let values = vector[
            utf8(b"{name}"),
            utf8(b"{description}"),
            utf8(b"{https://example.com/ticket.png}"),
        ];

        // Claim Publisher rights
        let publisher = package::claim(otw, ctx);

        // Setup Display
        let display  = display::new_with_fields<Ticket>(
            &publisher, keys, values, ctx
        );

        transfer::public_transfer(publisher, tx_context::sender(ctx));
        transfer::public_transfer(display, tx_context::sender(ctx));

        // Create the Organizer Cap
        transfer::public_transfer(OrganizerCap {id: object::new(ctx)}, tx_context::sender(ctx));
    }

    // --- Organizer Functions ---
    public fun mint(
        _cap: &OrganizerCap,
        name: String,
        description: String,
        event_id: String,
        recipient: address,
        ctx: &mut TxContext
    ){
        let ticket = Ticket {
            id: object::new(ctx),
            name,
            description,
            event_id
        };

        transfer::public_transfer(ticket, recipient);
    }

    #[test_only]
    public fun test_init(ctx: &mut TxContext){
        let otw = TICKET {};
        init(otw, ctx);
    }
}

