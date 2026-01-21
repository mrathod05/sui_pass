# SuiPass: Enforceable Anti-Scalping Tickets (RWA)

SuiPass is a compliance-focused ticketing protocol built on the Sui Network. It leverages the Sui Kiosk standard and custom Transfer Policy Rules to enforce strict logic on secondary market sales.

Unlike standard NFT marketplaces where royalties or price caps are optional (or enforced only at the frontend level), SuiPass enforces these rules at the protocol level. It is mathematically impossible to complete a trade on the secondary market if the price exceeds the Organizer's set limit.

## 🚀 The Core Problem & Solution

**The Problem:** In traditional blockchain systems (EVM/Aptos), once an NFT is minted to a user, the creator loses control. Users can sell tickets OTC (Over-the-Counter) or on wrapper marketplaces to bypass price caps or royalties.

**The SuiPass Solution:** We utilize the "Hot Potato" Pattern (`TransferRequest`) inherent in the Sui Kiosk standard.

1. When a ticket is sold, the Kiosk generates a `TransferRequest` (a struct with no abilities).
2. To finalize the trade and get the asset, this request must be consumed.
3. The only function capable of consuming it (`confirm_request`) checks for a specific "Stamp" from our `scalping_rule` module.
4. The `scalping_rule` module only stamps the request if `paid_amount <= max_price`.

## 🏗 Architecture

The project consists of three modular components:

### 1. `ticket.move` (The Asset)

Defines the `Ticket` object and the `OrganizerCap`. It utilizes `sui::package` and `sui::display` to ensure the tickets render correctly in wallets and explorers.

### 2. `scalping_rule.move` (The Logic)

A custom implementation of a `sui::transfer_policy::Rule`.

- **Configuration:** Stores a `max_price` (e.g., 100 SUI) inside the policy.
- **Verification:** The `prove` function inspects the `TransferRequest`. If the sale price is 101 SUI, the transaction aborts immediately.

### 3. `suipass_tests.move` (The Simulation)

A comprehensive integration test suite that simulates:

- Organizer setup and Rule configuration.
- Seller listing a ticket in a Kiosk.
- **Scenario A:** Buyer attempts to "Scalp" (Buy > Max Price) → Fail.
- **Scenario B:** Buyer attempts fair trade (Buy ≤ Max Price) → Success.

## 🎯 Key Features

- **Protocol-Level Enforcement:** Price caps cannot be bypassed
- **Sui Kiosk Integration:** Leverages native Sui infrastructure
- **Hot Potato Pattern:** Guarantees rule compliance through type safety
- **Transparent Rules:** All restrictions are on-chain and verifiable
