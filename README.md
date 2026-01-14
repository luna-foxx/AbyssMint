# AbyssMint

Deep ocean exploration protocol providing synthetic exposure to marine research technology, subsea infrastructure, and ocean development.

## Overview

AbyssMint is a decentralized protocol built on the Stacks blockchain that enables users to participate in ocean exploration initiatives through tokenized funding mechanisms. The protocol introduces synthetic exposure to marine research projects by allowing users to mint ABYSS tokens, fund research expeditions, and earn expedition certificates as NFTs.

## Features

### Token System
- **ABYSS Token (Fungible)**: The primary utility token used for funding expeditions and protocol participation
- **Expedition Certificate (NFT)**: Non-fungible tokens awarded to contributors as proof of participation in research expeditions

### Expedition Management
- Create and manage research expeditions with customizable parameters
- Set target depths (up to 11,000 meters - Mariana Trench depth)
- Define funding goals and duration periods
- Categorize expeditions by research type

### User Participation
- Mint ABYSS tokens by contributing STX at a fixed exchange rate
- Fund active expeditions using ABYSS tokens
- Claim NFT certificates for expedition contributions
- Track personal contribution statistics

### Protocol Administration
- Owner-controlled expedition creation and management
- Emergency protocol pause functionality
- Treasury management for collected funds

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Clarity Version | 3 |
| Token Standard | SIP-010 (Fungible), SIP-009 (NFT) |
| Exchange Rate | 1,000 ABYSS per 1 STX |
| Minimum Contribution | 1 STX (1,000,000 micro-STX) |
| Maximum Depth | 11,000 meters |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance |
| u102 | ERR-INVALID-AMOUNT | Invalid amount specified |
| u103 | ERR-EXPEDITION-NOT-FOUND | Expedition does not exist |
| u104 | ERR-EXPEDITION-ALREADY-EXISTS | Expedition already exists |
| u105 | ERR-EXPEDITION-CLOSED | Expedition is no longer active |
| u106 | ERR-MINT-FAILED | Token minting failed |
| u107 | ERR-TRANSFER-FAILED | Token transfer failed |
| u108 | ERR-INVALID-DEPTH | Depth exceeds maximum limit |
| u109 | ERR-CERTIFICATE-NOT-FOUND | Certificate does not exist |

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0 or higher)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/AbyssMint.git
cd AbyssMint
```

2. Install dependencies and verify setup:
```bash
cd AbyssMint_contract
clarinet check
```

3. Run tests:
```bash
clarinet test
```

4. Launch local development console:
```bash
clarinet console
```

## Usage Examples

### Minting ABYSS Tokens

Mint ABYSS tokens by contributing STX to the protocol:

```clarity
;; Mint tokens with 10 STX (10,000,000 micro-STX)
(contract-call? .AbyssMint mint-abyss u10000000)
;; Returns: (ok u10000000000) - 10 billion ABYSS tokens
```

### Creating an Expedition (Owner Only)

```clarity
;; Create a new deep-sea research expedition
(contract-call? .AbyssMint create-expedition
    "Mariana Trench Survey 2024"  ;; name
    u10000                         ;; target depth (meters)
    u500000000000                  ;; funding goal (ABYSS tokens)
    u4320                          ;; duration (~30 days in blocks)
    "Marine Biology"               ;; research type
)
;; Returns: (ok u1) - expedition ID
```

### Funding an Expedition

```clarity
;; Fund expedition #1 with 1,000,000 ABYSS tokens
(contract-call? .AbyssMint fund-expedition u1 u1000000)
;; Returns: (ok true)
```

### Claiming an Expedition Certificate

```clarity
;; Claim NFT certificate for expedition #1 contribution
(contract-call? .AbyssMint claim-certificate u1)
;; Returns: (ok u1) - certificate ID
```

### Transferring ABYSS Tokens

```clarity
;; Transfer 50,000 ABYSS tokens to another address
(contract-call? .AbyssMint transfer-abyss
    u50000
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
;; Returns: (ok true)
```

### Querying Data

```clarity
;; Get token balance
(contract-call? .AbyssMint get-balance tx-sender)

;; Get expedition details
(contract-call? .AbyssMint get-expedition u1)

;; Get user statistics
(contract-call? .AbyssMint get-user-stats tx-sender)

;; Get protocol statistics
(contract-call? .AbyssMint get-protocol-stats)

;; Check if expedition is fundable
(contract-call? .AbyssMint is-expedition-fundable u1)

;; Calculate tokens for STX amount
(contract-call? .AbyssMint calculate-tokens u5000000)
```

## Contract Functions

### Public Functions

| Function | Parameters | Description | Access |
|----------|------------|-------------|--------|
| `mint-abyss` | `stx-amount: uint` | Mint ABYSS tokens by contributing STX | Public |
| `create-expedition` | `name, target-depth, funding-goal, duration-blocks, research-type` | Create a new research expedition | Owner |
| `fund-expedition` | `expedition-id: uint, amount: uint` | Fund an expedition with ABYSS tokens | Public |
| `claim-certificate` | `expedition-id: uint` | Claim NFT certificate for contribution | Public |
| `transfer-abyss` | `amount: uint, recipient: principal` | Transfer ABYSS tokens | Public |
| `close-expedition` | `expedition-id: uint` | Close an active expedition | Owner |
| `toggle-protocol-status` | None | Toggle protocol active status | Owner |
| `withdraw-treasury` | `amount: uint, recipient: principal` | Withdraw funds from treasury | Owner |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-balance` | `account: principal` | Token balance |
| `get-total-supply` | None | Total ABYSS supply |
| `get-expedition` | `expedition-id: uint` | Expedition details |
| `get-user-contribution` | `user: principal, expedition-id: uint` | User's contribution amount |
| `get-certificate` | `cert-id: uint` | Certificate metadata |
| `get-user-stats` | `user: principal` | User statistics |
| `get-protocol-stats` | None | Protocol-wide statistics |
| `get-certificate-owner` | `cert-id: uint` | Certificate NFT owner |
| `is-expedition-fundable` | `expedition-id: uint` | Funding availability status |
| `calculate-tokens` | `stx-amount: uint` | Token calculation preview |

## Deployment Guide

### Devnet Deployment

```bash
cd AbyssMint_contract
clarinet deployments apply -p deployments/default.devnet-plan.yaml
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Ensure you have testnet STX for deployment fees
3. Deploy:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure adequate STX balance for deployment
3. Generate and review deployment plan:
```bash
clarinet deployments generate --mainnet
```
4. Apply deployment after thorough review:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

## Project Structure

```
AbyssMint/
├── README.md
└── AbyssMint_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── AbyssMint.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    └── tests/
```

## Security Notes

### Access Control
- Critical functions (`create-expedition`, `close-expedition`, `toggle-protocol-status`, `withdraw-treasury`) are restricted to the contract owner
- Owner is set at deployment time and cannot be changed

### Protocol Safety
- Emergency stop mechanism via `toggle-protocol-status` allows halting all minting and funding operations
- Minimum contribution requirement (1 STX) prevents dust attacks
- Maximum depth validation (11,000m) ensures data integrity

### Token Security
- ABYSS tokens are burned when funding expeditions, preventing double-spending
- STX contributions are held in the contract treasury
- Treasury withdrawals require owner authorization

### Best Practices
- Always verify expedition details before funding
- Check `is-expedition-fundable` before contributing
- Monitor protocol status via `get-protocol-stats`
- Keep private keys secure when interacting with the contract

### Audit Recommendations
- This contract should undergo a professional security audit before mainnet deployment
- Review all owner-only functions for appropriate access control
- Validate token economics and exchange rates for your use case

## License

MIT License

## Contributing

Contributions are welcome. Please submit pull requests with clear descriptions of changes and ensure all tests pass before submission.
