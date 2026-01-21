# AutomationIndex

Mechanized labor protocol minting derivatives tracking autonomous machine proliferation, algorithmic workforce integration, and human-robot collaboration infrastructure maturity.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

AutomationIndex is a Clarity smart contract deployed on the Stacks blockchain that provides a comprehensive framework for tracking and managing autonomous machine proliferation. The protocol enables users to register machines, mint derivative tokens representing machine value, and establish human-robot collaboration records with maturity scoring.

The contract serves as infrastructure for the algorithmic workforce economy, providing on-chain tracking of:

- Autonomous machine registration and lifecycle management
- Derivative token minting tied to machine proliferation indices
- Human-robot collaboration tracking with efficiency and maturity metrics
- Workforce integration scoring for participants

## Features

### Machine Registry
- Register autonomous machines with customizable automation levels (1-100)
- Track machine status (Inactive, Active, Deprecated)
- Record machine types and names with ownership tracking
- Automatic timestamp tracking for creation and updates

### Derivative Minting
- Mint derivative tokens linked to registered machines
- Automatic proliferation index calculation based on automation level and machine age
- Transfer derivatives between users
- Track total derivative holdings per user

### Human-Robot Collaboration
- Establish collaboration records between humans and machines
- Three-tier collaboration system (Basic, Advanced, Expert)
- Efficiency scoring (0-100) and maturity level tracking
- Maturity thresholds for tier progression:
  - Basic: 0-99 points
  - Advanced: 100-499 points
  - Expert: 500+ points

### Workforce Integration
- Track integration scores per participant
- Count collaborations per user
- Global protocol statistics

### Protocol Administration
- Owner-controlled pause/unpause functionality
- Protected admin functions

## Technical Specifications

| Specification | Value |
|--------------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Clarity Version | 3 |
| Epoch | Latest |
| Contract Version | 1.0.0 |

### Constants

| Constant | Value | Description |
|----------|-------|-------------|
| STATUS-INACTIVE | u0 | Machine is inactive |
| STATUS-ACTIVE | u1 | Machine is active |
| STATUS-DEPRECATED | u2 | Machine is deprecated |
| TIER-BASIC | u1 | Basic collaboration tier |
| TIER-ADVANCED | u2 | Advanced collaboration tier |
| TIER-EXPERT | u3 | Expert collaboration tier |
| MATURITY-THRESHOLD-BASIC | u100 | Minimum for advanced tier |
| MATURITY-THRESHOLD-ADVANCED | u500 | Minimum for expert tier |
| MATURITY-THRESHOLD-EXPERT | u1000 | Expert tier threshold |

### Error Codes

| Error | Code | Description |
|-------|------|-------------|
| ERR-NOT-AUTHORIZED | u100 | Caller not authorized |
| ERR-INVALID-PARAMS | u101 | Invalid parameters provided |
| ERR-MACHINE-EXISTS | u102 | Machine already exists |
| ERR-MACHINE-NOT-FOUND | u103 | Machine not found |
| ERR-DERIVATIVE-EXISTS | u104 | Derivative already exists |
| ERR-DERIVATIVE-NOT-FOUND | u105 | Derivative not found |
| ERR-COLLABORATION-EXISTS | u106 | Collaboration already exists |
| ERR-COLLABORATION-NOT-FOUND | u107 | Collaboration not found |
| ERR-INVALID-STATUS | u108 | Invalid status provided |
| ERR-INSUFFICIENT-MATURITY | u109 | Insufficient maturity level |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed (v2.0+)
- [Stacks CLI](https://docs.stacks.co/understand-stacks/command-line-interface) (for deployment)
- Node.js 16+ (optional, for testing utilities)

### Setup

1. Clone the repository:

```bash
git clone https://github.com/your-org/AutomationIndex.git
cd AutomationIndex
```

2. Navigate to the contract directory:

```bash
cd AutomationIndex_contract
```

3. Verify the installation:

```bash
clarinet check
```

4. Run the test suite:

```bash
clarinet test
```

### Project Structure

```
AutomationIndex/
├── README.md
└── AutomationIndex_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── AutomationIndex.clar
    └── tests/
        └── AutomationIndex_test.clar
```

## Usage Examples

### Register a Machine

```clarity
;; Register a new autonomous machine with 75% automation level
(contract-call? .AutomationIndex register-machine
    "Assembly-Bot-001"
    "industrial-robot"
    u75)
;; Returns: (ok u1) - the new machine ID
```

### Mint a Derivative

```clarity
;; Mint a derivative token for machine ID 1 with value 1000
(contract-call? .AutomationIndex mint-derivative u1 u1000)
;; Returns: (ok u1) - the new derivative ID
```

### Transfer a Derivative

```clarity
;; Transfer derivative ID 1 to another address
(contract-call? .AutomationIndex transfer-derivative
    u1
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
;; Returns: (ok true)
```

### Start a Collaboration

```clarity
;; Start an advanced tier collaboration with machine ID 1
(contract-call? .AutomationIndex start-collaboration u1 u2)
;; Returns: (ok u1) - the new collaboration ID
```

### Update Collaboration Metrics

```clarity
;; Update collaboration ID 1 with efficiency score 85 and 50 maturity points
(contract-call? .AutomationIndex update-collaboration-metrics u1 u85 u50)
;; Returns: (ok true)
```

### Query Protocol Statistics

```clarity
;; Get overall protocol statistics
(contract-call? .AutomationIndex get-protocol-stats)
;; Returns:
;; {
;;     total-machines: uint,
;;     total-derivatives: uint,
;;     total-collaborations: uint,
;;     total-workforce-integration: uint,
;;     total-maturity-score: uint,
;;     is-paused: bool
;; }
```

## Contract Functions

### Public Functions

#### Machine Management

| Function | Parameters | Description |
|----------|------------|-------------|
| `register-machine` | `name: string-ascii 64`, `machine-type: string-ascii 32`, `automation-level: uint` | Register a new autonomous machine. Automation level must be 1-100. |
| `update-machine-status` | `machine-id: uint`, `new-status: uint` | Update machine status. Only owner can update. |

#### Derivative Operations

| Function | Parameters | Description |
|----------|------------|-------------|
| `mint-derivative` | `machine-id: uint`, `value: uint` | Mint a derivative token for an active machine. |
| `transfer-derivative` | `derivative-id: uint`, `recipient: principal` | Transfer derivative ownership to another user. |

#### Collaboration Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `start-collaboration` | `machine-id: uint`, `collaboration-tier: uint` | Start a human-robot collaboration. Tier must be 1-3. |
| `update-collaboration-metrics` | `collaboration-id: uint`, `efficiency-score: uint`, `maturity-points: uint` | Update efficiency (0-100) and add maturity points. |
| `end-collaboration` | `collaboration-id: uint` | End an active collaboration. |

#### Admin Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `pause-protocol` | None | Pause the protocol (owner only). |
| `unpause-protocol` | None | Unpause the protocol (owner only). |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-machine` | `machine-id: uint` | Machine details or none |
| `get-derivative` | `derivative-id: uint` | Derivative details or none |
| `get-collaboration` | `collaboration-id: uint` | Collaboration details or none |
| `get-owner-machine-count` | `owner: principal` | Count of machines owned |
| `get-holder-derivatives` | `holder: principal` | Total value and count of derivatives |
| `get-workforce-integration-stats` | `participant: principal` | Integration score and collaboration count |
| `get-protocol-stats` | None | Global protocol statistics |
| `calculate-proliferation-index` | `machine-id: uint` | Calculated proliferation index |
| `get-collaboration-maturity-tier` | `collaboration-id: uint` | Maturity tier (1-3) |
| `is-protocol-paused` | None | Protocol pause state |
| `get-contract-owner` | None | Contract owner principal |

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet console:

```bash
clarinet console
```

2. The contract is automatically deployed. Test functions interactively:

```clarity
(contract-call? .AutomationIndex get-protocol-stats)
```

### Testnet Deployment

1. Configure your deployment in `Clarinet.toml` or create a deployment plan:

```bash
clarinet deployments generate --testnet
```

2. Deploy to testnet:

```bash
clarinet deployments apply --testnet
```

3. Verify deployment on the Stacks Explorer.

### Mainnet Deployment

1. Ensure thorough testing on testnet first.

2. Generate mainnet deployment plan:

```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully.

4. Deploy to mainnet:

```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Verification

After deployment, verify the contract:

1. Check contract deployment on Stacks Explorer
2. Verify `get-contract-owner` returns the expected principal
3. Confirm `is-protocol-paused` returns `false`
4. Test basic operations with small values

## Security Notes

### Access Control

- **Owner Functions**: `pause-protocol` and `unpause-protocol` are restricted to the contract owner (deployer).
- **Machine Ownership**: Only machine owners can update their machine status.
- **Derivative Transfers**: Only derivative holders can transfer their derivatives.
- **Collaboration Updates**: Only collaboration participants can update metrics or end collaborations.

### Input Validation

- Automation levels are validated to be within 1-100 range.
- Machine status updates are validated against allowed status constants.
- Collaboration tiers must be valid (1-3).
- Efficiency scores are capped at 100.
- Derivative values must be greater than 0.

### Protocol Pause Mechanism

The contract includes a pause mechanism that prevents:
- New machine registrations
- New derivative minting
- New collaboration starts

This allows the owner to halt protocol operations in case of emergency.

### Best Practices

1. **Test Thoroughly**: Always test on devnet and testnet before mainnet deployment.
2. **Verify Transactions**: Double-check all transaction parameters before signing.
3. **Monitor Activity**: Regularly monitor contract activity and protocol statistics.
4. **Secure Keys**: Protect the contract owner's private keys as they control pause functionality.
5. **Audit**: Consider a professional security audit before mainnet deployment with significant value.

### Known Considerations

- The contract owner is set at deployment time and cannot be changed.
- Machine IDs, derivative IDs, and collaboration IDs are sequential and start from 1.
- The proliferation index calculation uses block height, which may vary in timing.
- Derivative holdings tracking assumes accurate counter management.

## License

This project is licensed under the MIT License. See the LICENSE file for details.

---

For questions or support, please open an issue in the repository.
