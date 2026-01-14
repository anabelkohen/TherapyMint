# TherapyMint

Digital therapeutics protocol tokenizing software medicine adoption, AI-driven treatment protocols, and digital health innovation.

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

TherapyMint is a comprehensive smart contract built on the Stacks blockchain that enables the tokenization of digital therapeutic treatments. The protocol connects healthcare providers with patients through AI-verified treatment milestones, rewarding adherence and completion with fungible therapy tokens.

The system creates a transparent, incentivized ecosystem for software medicine adoption where:
- Healthcare providers can create and manage treatment protocols
- Patients earn rewards for enrolling in and completing treatment milestones
- Authorized verifiers (including AI systems) validate milestone completions
- Treatment protocols are represented as transferable NFTs

## Features

### Token System
- **Fungible Token (therapy-token)**: Reward currency for treatment participation and completion
- **Non-Fungible Token (treatment-protocol)**: Unique NFT representing ownership of each treatment protocol

### Participant Management
- **Healthcare Provider Registration**: Providers can register, create protocols, and track patient outcomes
- **Patient Registration**: Patients can register, enroll in protocols, and earn rewards
- **Provider Verification**: Contract owner can verify trusted healthcare providers

### Treatment Protocol System
- **Protocol Creation**: Healthcare providers create AI-driven treatment programs with customizable milestones
- **Protocol Status Management**: Support for active, paused, completed, and archived states
- **Milestone Tracking**: Granular progress tracking through treatment milestones

### Reward Mechanism
- **Enrollment Reward**: 100 tokens upon joining a protocol
- **Milestone Reward**: 50 tokens per milestone (configurable per protocol)
- **Completion Reward**: 200 tokens bonus for completing all milestones
- **Adherence Bonus**: 25 tokens for maintaining 90%+ adherence score

### Verification System
- **Authorized Verifiers**: Designated addresses (AI systems or healthcare providers) can verify milestone completions
- **Owner Controls**: Contract owner manages verifier permissions

### Platform Controls
- **Contract Pause**: Emergency pause functionality for all operations
- **Platform Fee**: Configurable fee percentage (default 5%)

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Version | 1.0.0 |
| Fungible Token | therapy-token |
| NFT | treatment-protocol |
| Default Platform Fee | 5% |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-NOT-FOUND | Requested resource does not exist |
| u102 | ERR-ALREADY-EXISTS | Resource already exists (duplicate) |
| u103 | ERR-INVALID-AMOUNT | Invalid amount parameter |
| u104 | ERR-PROTOCOL-INACTIVE | Protocol is not active |
| u105 | ERR-PATIENT-NOT-ENROLLED | Patient not enrolled in protocol |
| u106 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance |
| u107 | ERR-MILESTONE-NOT-MET | Milestone requirements not met |
| u108 | ERR-INVALID-PROTOCOL | Invalid protocol configuration |

### Protocol Status Codes

| Code | Status |
|------|--------|
| u1 | Active |
| u2 | Paused |
| u3 | Completed |
| u4 | Archived |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) - For deployment
- Node.js 16+ (for testing tools)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/TherapyMint.git
cd TherapyMint
```

2. Install Clarinet (if not already installed):
```bash
# macOS
brew install clarinet

# Windows (using winget)
winget install clarinet

# Linux
curl -L https://github.com/hirosystems/clarinet/releases/download/v2.0.0/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin/
```

3. Verify installation:
```bash
clarinet --version
```

4. Check the contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering as a Healthcare Provider

```clarity
;; Call from provider's wallet
(contract-call? .TherapyMint register-provider)
```

### Registering as a Patient

```clarity
;; Call from patient's wallet
(contract-call? .TherapyMint register-patient)
```

### Creating a Treatment Protocol

```clarity
;; Provider creates a 5-milestone protocol with 75 tokens per milestone
(contract-call? .TherapyMint create-protocol
    "Cognitive Behavioral Therapy"
    "12-week CBT program for anxiety management with AI-guided exercises"
    u5    ;; total milestones
    u75   ;; reward per milestone
)
```

### Enrolling in a Protocol

```clarity
;; Patient enrolls in protocol ID 1
(contract-call? .TherapyMint enroll-in-protocol u1)
```

### Completing a Milestone (Verifier)

```clarity
;; Authorized verifier marks milestone 1 complete for patient
(contract-call? .TherapyMint complete-milestone
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; patient address
    u1   ;; protocol ID
    u1   ;; milestone ID
)
```

### Transferring Tokens

```clarity
;; Transfer 50 therapy tokens to another user
(contract-call? .TherapyMint transfer-tokens
    u50
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
```

### Querying Protocol Information

```clarity
;; Get protocol details
(contract-call? .TherapyMint get-protocol u1)

;; Get patient enrollment status
(contract-call? .TherapyMint get-enrollment
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u1
)

;; Check token balance
(contract-call? .TherapyMint get-token-balance
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
```

## Contract Functions

### Public Functions

#### Registration Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `register-provider` | none | Register caller as a healthcare provider |
| `register-patient` | none | Register caller as a patient |

#### Protocol Management

| Function | Parameters | Description |
|----------|------------|-------------|
| `create-protocol` | name, description, total-milestones, reward-per-milestone | Create a new treatment protocol (providers only) |
| `update-protocol-status` | protocol-id, new-status | Update protocol status (creator only) |
| `enroll-in-protocol` | protocol-id | Enroll patient in a protocol |
| `complete-milestone` | patient, protocol-id, milestone-id | Mark milestone complete (verifiers only) |

#### Token Operations

| Function | Parameters | Description |
|----------|------------|-------------|
| `transfer-tokens` | amount, recipient | Transfer therapy tokens to another address |

#### Administrative Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `add-verifier` | verifier | Add authorized verifier (owner only) |
| `remove-verifier` | verifier | Remove authorized verifier (owner only) |
| `verify-provider` | provider | Verify a healthcare provider (owner only) |
| `set-contract-paused` | paused | Pause/unpause contract (owner only) |
| `set-platform-fee` | new-fee | Update platform fee percentage (owner only) |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-protocol` | protocol-id | Protocol details or none |
| `get-patient-profile` | patient | Patient profile or none |
| `get-provider-profile` | provider | Provider profile or none |
| `get-enrollment` | patient, protocol-id | Enrollment details or none |
| `get-milestone-completion` | patient, protocol-id, milestone-id | Milestone completion record |
| `is-authorized-verifier` | address | Boolean verifier status |
| `get-total-protocols` | none | Total protocols created |
| `get-total-patients-enrolled` | none | Total patient enrollments |
| `get-total-treatments-completed` | none | Total completed treatments |
| `get-token-balance` | user | User's therapy token balance |
| `get-total-token-supply` | none | Total therapy tokens in circulation |
| `is-contract-paused` | none | Contract pause status |
| `get-platform-fee` | none | Current platform fee percentage |
| `get-protocol-owner` | protocol-id | NFT owner of protocol |

## Deployment Guide

### Local Development (Devnet)

1. Start the local Stacks node:
```bash
clarinet integrate
```

2. Deploy contract to devnet:
```bash
clarinet deployments apply --devnet
```

### Testnet Deployment

1. Configure your deployment in `Clarinet.toml`:
```toml
[project]
name = "TherapyMint"

[[project.requirements]]
contract_id = "SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard"

[contracts.TherapyMint]
path = "contracts/TherapyMint.clar"
```

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Apply deployment:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Generate mainnet deployment:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully
4. Apply with proper wallet configuration:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

After deployment, the contract owner should:

1. Add authorized verifiers:
```clarity
(contract-call? .TherapyMint add-verifier 'SP_VERIFIER_ADDRESS)
```

2. Verify trusted healthcare providers:
```clarity
(contract-call? .TherapyMint verify-provider 'SP_PROVIDER_ADDRESS)
```

3. Configure platform fee if different from default:
```clarity
(contract-call? .TherapyMint set-platform-fee u3) ;; Set to 3%
```

## Security Notes

### Access Control
- **Contract Owner**: The deploying address (`tx-sender` at deployment) has exclusive access to administrative functions including verifier management, provider verification, contract pausing, and fee configuration.
- **Healthcare Providers**: Only registered and active providers can create treatment protocols.
- **Authorized Verifiers**: Only addresses added by the contract owner can verify milestone completions.
- **Protocol Creators**: Only the creator of a protocol can update its status.

### Important Considerations

1. **Immutable Owner**: The contract owner is set at deployment time and cannot be changed. Ensure deployment is done from the intended administrative address.

2. **Verifier Trust**: Milestone verification relies on trusted verifiers. Carefully vet all addresses before granting verifier status.

3. **Token Minting**: Therapy tokens are minted automatically upon enrollment and milestone completion. There is no supply cap, so token economics should be considered.

4. **Contract Pause**: The pause functionality halts most operations. Use judiciously and only in emergency situations.

5. **No Upgrade Path**: Clarity contracts are immutable once deployed. Thoroughly test before mainnet deployment.

6. **Milestone Sequence**: Milestones must be completed in sequential order (1, 2, 3...). Skipping milestones is not permitted.

7. **Single Enrollment**: Patients can only enroll once per protocol. Re-enrollment after completion is not supported.

### Audit Recommendations

Before mainnet deployment, consider:
- Professional smart contract audit
- Extensive testnet testing with real-world scenarios
- Community review of contract logic
- Penetration testing of verifier system

## License

This project is open source. See the LICENSE file for details.

---

For questions, issues, or contributions, please open an issue on the project repository.
