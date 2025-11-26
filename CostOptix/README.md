# CostOptix 📊

**Advanced Transaction Fee Intelligence Platform for Stacks**

CostOptix is a decentralized fee analytics and optimization network designed to provide Stacks users with intelligent, data-driven fee recommendations. By leveraging a distributed network of fee contributors and real-time network load metrics, CostOptix ensures optimal transaction pricing for every use case.

## 🌟 Key Features

- **Real-Time Fee Intelligence**: Access live transaction fees across three performance tiers (low-tier, mid-tier, high-tier)
- **Network Load Analytics**: Monitor blockchain load metrics for strategic transaction timing
- **Custom Account Settings**: Configure fee limits and tier preferences tailored to your needs
- **Transaction Recording**: Track transactions with automated fee recommendations
- **Decentralized Contributor Network**: Multiple independent contributors ensure data reliability
- **Fee Calculator**: Compute total transaction fees with precision before execution

## 🏗️ Platform Architecture

CostOptix runs as a Clarity smart contract on Stacks with the following components:

### Core Components

1. **Fee Snapshot System**: Captures and retrieves transaction fees across performance tiers
2. **Contributor Network**: Decentralized network of fee data contributors
3. **Account Settings**: Personalized configurations for individual users
4. **Transaction Records**: Comprehensive ledger of transactions with fee recommendations

### Performance Tiers

- **Low-Tier**: Ideal for non-urgent transactions (~1x minimum fee)
- **Mid-Tier**: Balanced performance and cost (~2x minimum fee)
- **High-Tier**: Premium speed for time-critical transactions (~3x minimum fee)

## 🚀 Quick Start Guide

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for contract development
- Stacks wallet for blockchain interaction
- Foundational knowledge of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/OzyyVI/costoptix.git
cd costoptix

# Validate contract syntax
clarinet check

# Run test suite
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## 📖 Usage Guide

### For End Users

#### View Current Fees

```clarity
(contract-call? .costoptix get-current-fees)
```

#### Get Fee for Specific Tier

```clarity
(contract-call? .costoptix get-tier-fee "mid-tier")
```

#### Configure Account Settings

```clarity
(contract-call? .costoptix configure-account 
  u5000000    ;; maximum fee limit
  true        ;; enable auto-adjust
  "mid-tier"  ;; tier preference
)
```

#### Record a Transaction

```clarity
(contract-call? .costoptix record-transaction 
  0x1a2b3c...  ;; record identifier
  "low-tier"   ;; chosen tier
)
```

### For Fee Contributors

#### Become a Contributor

```clarity
(contract-call? .costoptix become-contributor)
```

#### Submit Fee Snapshot

```clarity
(contract-call? .costoptix submit-fee-snapshot
  u1000   ;; low-tier fee
  u2000   ;; mid-tier fee
  u3000   ;; high-tier fee
  u85     ;; load metric (0-100)
)
```

### For System Administrator

#### Update Minimum Fee

```clarity
(contract-call? .costoptix update-minimum-fee u1200)
```

#### Disable Contributor

```clarity
(contract-call? .costoptix disable-contributor 'SP1234...)
```

## 🔧 API Documentation

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-current-fees` | None | Fee structure | Current fees across all tiers |
| `get-tier-fee` | chosen-tier: string | uint | Fee for specified tier |
| `get-account-settings` | account: principal | Settings object | Account configuration |
| `calculate-total-fee` | chosen-tier: string, multiplier: uint | uint | Total fee calculation |
| `get-load-metric` | None | uint | Current network load (0-100) |
| `is-contributor` | address: principal | bool | Check contributor status |

### Public Functions

| Function | Parameters | Access | Description |
|----------|------------|--------|-------------|
| `become-contributor` | None | Anyone | Register as fee contributor |
| `submit-fee-snapshot` | low-fee, mid-fee, high-fee, load | Contributors | Submit fee data |
| `configure-account` | limit, adjust, chosen-tier | Users | Update account settings |
| `record-transaction` | record-id, chosen-tier | Users | Record transaction with fee |
| `confirm-execution` | record-id | Users | Confirm transaction execution |
| `update-minimum-fee` | new-fee | Admin | Update minimum fee |
| `disable-contributor` | contributor | Admin | Disable a contributor |
