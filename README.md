# Vulnerable DeFi Example

**⚠️ DO NOT USE IN PRODUCTION** — This project contains intentionally vulnerable smart contracts for testing security analysis tools.

## Purpose

Validate the Trace Security pipeline (Solhint + Slither + Aderyn) against known vulnerability patterns.

## Contracts

| Contract | Vulnerabilities |
|---|---|
| `VulnerableVault.sol` | Reentrancy, arbitrary-send-eth, unchecked low-level call, missing zero-check, timestamp dependence |
| `InsecureToken.sol` | Unchecked ERC20 transfers, missing access control, dead code, no events |
| `WeakLottery.sol` | Weak PRNG, calls-loop (DoS), locked ether, tautology, write-after-write |
| `UnsafeProxy.sol` | Controlled delegatecall, unprotected upgrade, suicidal (selfdestruct) |





## Setup

```bash
npm install
npx hardhat compile
```
