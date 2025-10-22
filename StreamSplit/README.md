# StreamSplit - Content Creator Revenue Sharing Platform

## Overview

StreamSplit is a decentralized smart contract built on the Stacks blockchain that automates revenue distribution for content creators and their collaborators. Whether you're running a YouTube channel, podcast network, or collaborative media project, StreamSplit ensures fair and transparent payment splits.

## Problem Statement

Content creators often work with multiple collaborators (editors, producers, musicians, graphic designers) and manually distributing revenue is:
- Time-consuming and error-prone
- Lacks transparency
- Creates trust issues between team members
- Requires constant manual calculations

StreamSplit solves this by automating the entire process on-chain.

## Features

### 🎯 Core Capabilities
- **Multi-Collaborator Support**: Register up to 8 collaborators per revenue stream
- **Flexible Share Allocation**: Use basis points (1% = 100 bps) for precise percentages
- **Payout Caps**: Set maximum amounts per distribution to control costs
- **Status Management**: Enable/disable collaborators without removing them
- **Transparent Tracking**: On-chain record of all earnings per collaborator
- **Automated Distribution**: One-click payout to all active collaborators

### 🔒 Security Features
- Admin-only collaborator management
- Input validation on all parameters
- Safe math operations
- Comprehensive error handling

## Technical Specifications

- **Blockchain**: Stacks (Clarity Smart Contract)
- **Max Collaborators**: 8
- **Contract Size**: ~147 lines
- **Error Codes**: 200-204

## Smart Contract Architecture

### Data Structures

```clarity
collaborators map:
  - collab-id (uint)
  - creator (principal)
  - share-points (uint, basis points)
  - cap-per-payout (uint)
  - earnings (uint)
  - enabled (bool)
```

### State Variables
- `collab-count`: Total registered collaborators
- `revenue-pool`: Current undistributed revenue
- `total-revenue`: Lifetime revenue collected
- `payout-cycle`: Number of distributions executed

## Function Reference

### Administrative Functions

#### `register-collaborator`
Register a new collaborator with revenue share allocation.

**Parameters:**
- `creator` (principal): Wallet address of the collaborator
- `share-points` (uint): Revenue share in basis points (100 = 1%)
- `cap-per-payout` (uint): Maximum amount per distribution in microSTX

**Returns:** `(ok collab-id)` on success

**Example:**
```clarity
;; Register a video editor with 25% share, max 1 STX per payout
(contract-call? .streamsplit register-collaborator 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  u2500 
  u1000000)
```

**Requirements:**
- Only admin can call
- Share-points must be 1-10000
- Cap-per-payout must be > 0
- Less than 8 collaborators already registered

#### `toggle-collaborator`
Enable or disable a collaborator without removing them.

**Parameters:**
- `collab-id` (uint): ID of the collaborator
- `enabled` (bool): true to enable, false to disable

**Returns:** `(ok true)` on success

**Example:**
```clarity
;; Temporarily disable collaborator #3
(contract-call? .streamsplit toggle-collaborator u3 false)
```

### Revenue Functions

#### `deposit-revenue`
Add funds to the revenue pool for distribution.

**Parameters:**
- `amount` (uint): Amount in microSTX (1 STX = 1,000,000 microSTX)

**Returns:** `(ok amount)` on success

**Example:**
```clarity
;; Deposit 100 STX to revenue pool
(contract-call? .streamsplit deposit-revenue u100000000)
```

**Requirements:**
- Amount must be > 0
- Caller must have sufficient STX balance

#### `execute-payout`
Distribute all accumulated revenue to active collaborators.

**Parameters:** None

**Returns:** `(ok payout-cycle-id)` on success

**Example:**
```clarity
;; Execute monthly payout
(contract-call? .streamsplit execute-payout)
```

**Requirements:**
- Revenue pool must have balance > 0
- Automatically distributes to all enabled collaborators

### Query Functions

#### `get-stats`
Retrieve contract statistics.

**Returns:**
```clarity
{
  collaborators: uint,
  total-revenue: uint,
  revenue-pool: uint,
  payout-cycle: uint
}
```

**Example:**
```clarity
(contract-call? .streamsplit get-stats)
;; Returns: {collaborators: u5, total-revenue: u50000000, revenue-pool: u10000000, payout-cycle: u12}
```

#### `get-collaborator`
Get detailed information about a specific collaborator.

**Parameters:**
- `collab-id` (uint): Collaborator ID

**Returns:** Collaborator details or none

**Example:**
```clarity
(contract-call? .streamsplit get-collaborator u1)
```

#### `get-all-collaborators`
Retrieve all collaborator records (including empty slots).

**Returns:** List of collaborator records

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 200 | ERR-NOT-AUTHORIZED | Caller is not the admin |
| 201 | ERR-INVALID-INPUT | Invalid parameter value |
| 202 | ERR-SPLIT-LIMIT | Maximum collaborators reached |
| 203 | ERR-NO-FUNDS | Revenue pool is empty |
| 204 | ERR-INVALID-SHARE | Share points out of valid range |

## Distribution Logic

### How Payouts Are Calculated

1. **Total Pool**: Current revenue pool balance
2. **Share Calculation**: `(pool × share-points) / 10000`
3. **Cap Enforcement**: `min(calculated-amount, cap-per-payout)`
4. **Transfer**: Send calculated amount to collaborator
5. **Update**: Record total earnings for transparency

### Example Calculation

**Setup:**
- Revenue Pool: 100 STX (100,000,000 microSTX)
- Collaborator A: 3000 bps (30%), cap 50 STX
- Collaborator B: 7000 bps (70%), cap 60 STX

**Calculation:**
- Collaborator A: (100,000,000 × 3000) / 10000 = 30,000,000 (30 STX) ✓
- Collaborator B: (100,000,000 × 7000) / 10000 = 70,000,000 (70 STX)
  - Capped at 60 STX = 60,000,000 microSTX
- Total Distributed: 30 + 60 = 90 STX

## Deployment Guide

### Prerequisites
- Stacks wallet with STX for deployment
- Clarinet CLI or Hiro Platform access
- Basic understanding of Clarity

### Deployment Steps

1. **Install Clarinet**
```bash
brew install clarinet
```

2. **Create Project**
```bash
clarinet new my-streamsplit
cd my-streamsplit
```

3. **Add Contract**
```bash
# Copy streamsplit.clar to contracts/
clarinet check
```

4. **Test Locally**
```bash
clarinet test
```

5. **Deploy to Testnet**
```bash
clarinet deploy --testnet
```

6. **Deploy to Mainnet**
```bash
clarinet deploy --mainnet
```
