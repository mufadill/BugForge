# BugForge - Code Bug Bounty Platform

Decentralized security marketplace where companies reward researchers for discovering code vulnerabilities.

## Overview

BugForge connects software projects with security researchers through bug bounty programs. Companies post bounties, hackers find vulnerabilities, and get paid instantly.

## Key Features

- **Bounty Programs**: Post rewards for vulnerability discovery
- **Hacker Profiles**: Build reputation through bug findings
- **Security Incentives**: Reward responsible disclosure
- **Hunt Management**: Control timelines and prize pools
- **Bonus Rewards**: Extra compensation for critical bugs
- **Protocol Fee**: 1.9% platform charge

## Core Functions

### For Publishers
- `post-bounty(vulnerability, prize, hunt-duration)` - Create bug bounty
- `close-bounty(bounty-id)` - End program and refund
- `extend-hunt(bounty-id, extra-time)` - Add more hunting time
- `reward-hacker(hunter, reward)` - Send bonus payment

### For Security Researchers
- `claim-bounty(bounty-id)` - Submit finding and claim reward
- `check-hacker(address)` - View researcher stats

### Read-Only
- `check-bounty(bounty-id)` - Bounty details
- `bounty-total()` - Total bounties posted
- `protocol-cut(prize)` - Calculate platform fee

## Security Flow

1. **Publisher** posts bounty with prize pool (escrowed)
2. **Hunter** discovers vulnerability before hunt ends
3. **Prize** awarded instantly minus protocol fee
4. **Skills** upgraded with reputation and earnings boost

## Bounty States

- `hunting` - Active vulnerability search
- `solved` - Bug found and claimed
- `closed` - Ended by publisher

## Error Codes

- `u801` - Bounty not found
- `u802` - Access denied
- `u803` - Already claimed
- `u804` - Insufficient funds
- `u805` - Invalid parameters
- `u806` - Hunt period over

## Security Chief

Platform admin adjusts protocol fee (max 9.5%):
```clarity
(set-protocol-fee new-rate)
```

## Ideal For

- Blockchain projects
- DeFi protocols
- Smart contract auditing
- Software security
- Responsible disclosure programs

---

**Hunt Bugs, Earn Rewards | Secured by Stacks**