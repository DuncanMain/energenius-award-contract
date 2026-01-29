# ENERGENIUS Award Contract (Reference Implementation)

This repository contains a **reference smart contract** for an award-token used by the ENERGENIUS Award System backend.

Design intent:

- The contract is **execution-only**
- Award eligibility, limits, and audit rules are enforced **off-chain** (in the backend)
- The contract exposes a minimal interface for:
  - awarding tokens
  - spending (debiting) tokens
  - reading balances
  - owner/admin control

This contract is intended to be reusable for other projects by changing token metadata and deployment configuration.

---

## Contract Interface (Backend Expectations)

A compatible deployment must expose:

- `award(address to, uint256 amount)`  
- `spend(address from, uint256 amount)`  
- `balanceOf(address account) -> uint256`  
- `owner() -> address`

Operational assumption:

- Only the **owner** (treasury signer used by backend) can call `award()` and `spend()`

---

## Token Parameters (Agnostic Usage)

The following are the parameters you typically configure when adapting this contract:

### Token name and symbol
Examples:
- Name: `ENcoin`
- Symbol: `ENC`

Where to set:
- In the token constructor arguments, or
- In contract constants, depending on how the contract is written.

### Decimals
Most ERC-20 implementations use **18 decimals**.

Where to set:
- If using OpenZeppelin ERC20 default: decimals are **18** unless overridden.
- If your contract overrides `decimals()`, set it there.

Backend note:
- The backend may assume **18 decimals** for unit conversion. If you change decimals, you must change the backend conversion logic accordingly.

---

## Supported Networks (Agnostic)

This contract can be deployed to any EVM-compatible chain supported by your deployment tooling.

Example network (testnet):
- Polygon Amoy
- Chain ID: `80002`

Network selection is handled by your deployment config (Hardhat network settings + RPC URL + deployer key).

---

## Ownership and Treasury Model

The award backend uses a **single treasury signer**.

Requirements:
- The treasury address must be the **contract owner**
- Only the owner should be able to call:
  - `award()`
  - `spend()`

If your deployment flow uses a deployer wallet and then transfers ownership:
- Deploy with deployer
- Transfer ownership to the treasury address
- Use the treasury private key in the backend

---

## Local Development (Hardhat)

### Prerequisites
- Node.js (LTS recommended)
- npm

### Install dependencies
```bash
npm install
Compile
npx hardhat compile
Run tests (if present)
npx hardhat test
```

## Deployment
1) Create .env (never commit)
Create a local .env file:

RPC_URL=
PRIVATE_KEY=
RPC_URL: RPC endpoint for the target network

PRIVATE_KEY: deployer wallet private key (or treasury key if deploying directly as treasury)

Recommended: commit an .env.example with empty values.

2) Configure networks (Hardhat)
In hardhat.config.*, define networks using environment variables. Typical pattern:

RPC_URL for the network endpoint

PRIVATE_KEY for the deployer signer

3) Deploy
Your repo may include a deploy script under scripts/. Typical Hardhat usage:

npx hardhat run scripts/deploy.ts --network <networkName>
Record the output:

## Contract address
Deployer / owner address
Network name and chain ID

## Post-Deployment Checklist
After deployment, confirm:

Contract is deployed
Contract address exists on the network explorer

Owner is correct
owner() matches the intended treasury address

Award/spend access control
Non-owner calls to award() / spend() revert

Owner calls succeed

Token metadata
Name and symbol are correct

Decimals are correct (expected: 18 unless intentionally changed)

Integration With Backend (Award Core)

# The backend (“award core”) needs:

Contract address

RPC URL

Treasury private key (owner)

# The backend loads the ABI and calls:

award(to, amountWei)

spend(from, amountWei)

balanceOf(address)

# Important:

The backend enforces award limits and audit logic in Postgres.

The contract should remain execution-only.

## What to Change for a New Use Case
For a different project/use case, you typically change:

Token name / symbol

Deployment network (RPC + chain config)

Owner/treasury address

Any optional constraints (if your contract includes them)

If you keep the interface stable (award, spend, balanceOf, owner), the backend can remain unchanged.

## Security Notes
Never commit private keys or real .env files

Treat any key used to own the contract as high-value

Use separate deployer and treasury keys if your process requires it

Prefer hardware wallets / secure key storage for production ownership
