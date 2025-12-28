# Authorization Governed Vault System

A secure, authorization-based vault system implemented using smart contracts.
The system enforces explicit, one-time withdrawal permissions validated on-chain,
with strict separation between fund custody and authorization logic.

This project is designed to demonstrate secure multi-contract architecture,
replay protection, and deterministic deployment in adversarial environments.

---

## System Overview

The system consists of **two on-chain smart contracts**:

### 1. SecureVault
- Holds native blockchain currency (ETH)
- Accepts deposits from any address
- Executes withdrawals **only after authorization validation**
- Does NOT perform cryptographic signature verification

### 2. AuthorizationManager
- Validates off-chain generated withdrawal authorizations
- Enforces **exactly-once authorization usage**
- Tracks consumed authorizations to prevent replay attacks
- Does NOT hold or transfer funds

This separation of responsibilities reduces risk by isolating
fund custody from permission validation logic.

---

## Architecture Rationale

In real-world decentralized systems, trust boundaries are intentionally split
to minimize blast radius and enforce clear security invariants.

- The **vault** is intentionally simple and restrictive
- The **authorization manager** is the sole authority for permission validation
- Cross-contract interaction ensures withdrawals occur only after explicit approval

---

## Authorization Design

Withdrawal permissions are generated **off-chain** and validated **on-chain**.

Each authorization is cryptographically bound to:
- Vault contract address
- Recipient address
- Withdrawal amount
- Blockchain network (chain ID)
- Unique nonce (authorization identifier)

Authorizations are signed by a trusted signer and verified on-chain
by the AuthorizationManager contract.

---

## Replay Protection

Each authorization is deterministically hashed and tracked on-chain.

- Once an authorization is successfully used, it is permanently marked as consumed
- Any attempt to reuse the same authorization will revert deterministically
- Each authorization can result in **exactly one state transition**

---

## Security Guarantees

- Vault never performs signature verification
- AuthorizationManager never holds funds
- State updates occur before value transfer
- Unauthorized or replayed withdrawals are rejected
- Initialization logic executes only once

---

## Local Deployment

Run the full system using Docker:

```bash
docker-compose up --build
```

This starts a local blockchain, deploys both contracts automatically,
and exposes an RPC endpoint at `http://localhost:8545`.

---

## Assumptions & Limitations

- Single trusted authorization signer
- ETH-only vault
- No frontend included
- Local Dockerized evaluation only
