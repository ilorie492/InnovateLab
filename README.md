# InnovateLab - Decentralized Research & Innovation Funding Platform 🔬💡

A blockchain-based research funding platform built on the Stacks blockchain that empowers researchers to secure grants, track their impact, and earn discovery tokens for breakthrough innovations. The protocol creates a transparent, decentralized ecosystem for scientific advancement and innovation funding.

## Overview

InnovateLab revolutionizes research funding by providing a transparent, blockchain-based grant application system. Researchers can apply for funding, earn Discovery Tokens proportional to their grants, build quarterly momentum through consistent research activity, and achieve Pioneer status by reaching funding milestones.

## Key Features

- **Grant Application System**: Apply for research funding with domain classification
- **Discovery Token Economy**: Earn tokens 1:1 with grant amounts received
- **Quarterly Momentum Tracking**: Build momentum through consistent grant activity
- **Pioneer Recognition Program**: Elite status for prolific researchers
- **Research Domain Categorization**: Classify projects by scientific field
- **Transparent Grant Registry**: Immutable record of all funding activities
- **Director Controls**: Lab management and minimum grant configuration

## Token Economics

- **Discovery Tokens**: Fungible token earned 1:1 with STX grant amounts
- **Minimum Grant**: 3,000,000 micro-STX (3 STX) per application (configurable)
- **Pioneer Grant Factor**: 22x minimum grant required for Pioneer status
- **Discovery Bonus Rate**: 1/16th of lifetime grants as Pioneer bonus
- **Quarterly Blocks**: 12,960 blocks (~90 days) for momentum tracking

### Pioneer Status Calculation

To achieve Pioneer status:
- **Required Funding**: 22 × 3 STX = **66 STX minimum lifetime grants**
- **Pioneer Bonus**: Lifetime grants ÷ 16 = **Additional Discovery Tokens**

Example: A researcher with 80 STX in lifetime grants receives **5 STX worth of bonus tokens** (80 ÷ 16)

## Smart Contract Functions

### Public Functions

#### `apply-for-grant`
```clarity
(apply-for-grant (grant uint) (domain (optional (string-ascii 64))))
```
Submit a grant application by staking STX. Mints equivalent Discovery Tokens.

**Parameters:**
- `grant`: Grant amount in micro-STX (minimum 3,000,000)
- `domain`: Optional research domain classification

**Returns:** `(ok true)` on success

**Effects:**
- Transfers STX to lab treasury
- Mints Discovery Tokens 1:1 with grant amount
- Updates researcher portfolio metrics
- Increments quarterly momentum (if within 12,960 blocks)
- Creates immutable grant record
- Adds to active researcher count (first-time only)

**Example:**
```clarity
;; Apply for 5 STX grant in quantum computing
(contract-call? .innovatelab apply-for-grant u5000000 (some "quantum-computing"))

;; Apply for 10 STX grant in biotechnology
(contract-call? .innovatelab apply-for-grant u10000000 (some "biotech"))
```

---

#### `claim-pioneer-recognition`
```clarity
(claim-pioneer-recognition)
```
Claim Pioneer status and receive bonus Discovery Tokens (one-time achievement).

**Requirements:**
- Lifetime grants ≥ 22x minimum grant size (66 STX at default)
- Pioneer status not previously claimed
- Lab must be operational

**Returns:** `(ok true)` on success

**Bonus Calculation:** `lifetime-grants ÷ 16`

**Example:**
```clarity
;; Researcher with 80 STX lifetime grants claims Pioneer status
(contract-call? .innovatelab claim-pioneer-recognition)
;; Receives: 5,000,000 bonus Discovery Tokens (5 STX worth)
```

---

#### `set-grant-minimum`
```clarity
(set-grant-minimum (new-min uint))
```
Adjust the minimum grant size requirement.

**Parameters:**
- `new-min`: New minimum grant in micro-STX

**Requirements:**
- Caller must be the lab director
- Value must be greater than zero

**Returns:** `(ok true)` on success

**Use Cases:**
- Adjust for STX price volatility
- Lower barriers for emerging researchers
- Raise standards for premium funding

---

#### `toggle-operations`
```clarity
(toggle-operations)
```
Enable or disable the lab (emergency pause mechanism).

**Requirements:**
- Caller must be the lab director

**Returns:** `(ok true)` on success

**Use Cases:**
- Maintenance periods
- Emergency situations
- Protocol upgrades
- Grant cycle management

---

#### `withdraw-funding`
```clarity
(withdraw-funding (amount uint))
```
Withdraw STX from the lab treasury.

**Parameters:**
- `amount`: Amount to withdraw in micro-STX

**Requirements:**
- Caller must be the lab director
- Amount must be greater than zero

**Returns:** `(ok true)` on success

**Treasury Uses:**
- Research equipment purchases
- Conference sponsorships
- Lab operations funding
- Community grants
- Prize distributions

---

### Read-Only Functions

#### `get-researcher-stats`
```clarity
(get-researcher-stats (scientist principal))
```
Retrieve complete research portfolio for a scientist.

**Returns:**
```clarity
{
  lifetime-grants: uint,         // Total STX grants received
  projects-funded: uint,         // Number of grants awarded
  last-grant-block: uint,        // Block height of last grant
  pioneer-status-claimed: bool,  // Pioneer achievement status
  quarterly-momentum: uint       // Consecutive grants within quarters
}
```

**Example:**
```clarity
(contract-call? .innovatelab get-researcher-stats 'SP2ABC...)
;; Returns: (ok {lifetime-grants: u25000000, projects-funded: u5, ...})
```

---

#### `get-grant-details`
```clarity
(get-grant-details (id uint))
```
Retrieve details of a specific grant record.

**Parameters:**
- `id`: The grant record ID number

**Returns:**
```clarity
{
  researcher: principal,          // Grant recipient
  grant-amount: uint,            // Amount funded
  awarded-at: uint,              // Block height of award
  proof-id: uint,                // Unique proof/certificate ID
  research-domain: (optional string) // Domain classification
}
```

**Example:**
```clarity
(contract-call? .innovatelab get-grant-details u12)
;; Returns details of the 13th grant (0-indexed)
```

---

#### `lab-metrics`
```clarity
(lab-metrics)
```
Get overall platform statistics and configuration.

**Returns:**
```clarity
{
  total-funding: uint,        // Cumulative STX deployed
  researcher-count: uint,     // Number of active researchers
  minimum-grant: uint,        // Current minimum grant requirement
  operational-status: bool,   // Lab open/closed status
  grants-issued: uint         // Total grants awarded
}
```

**Example:**
```clarity
(contract-call? .innovatelab lab-metrics)
;; Returns: (ok {total-funding: u500000000, researcher-count: u87, ...})
```

---

## Research Domains

Suggested domain classifications for grant applications:

### Natural Sciences
- `"physics"` - Classical and modern physics
- `"quantum-computing"` - Quantum mechanics and computing
- `"chemistry"` - Chemical research and materials science
- `"biology"` - Life sciences and biological systems
- `"astronomy"` - Space science and astrophysics

### Life Sciences
- `"biotech"` - Biotechnology and genetic engineering
- `"medicine"` - Medical research and clinical studies
- `"neuroscience"` - Brain and nervous system research
- `"genetics"` - Genomics and heredity studies
- `"ecology"` - Environmental and ecosystem research

### Technology
- `"ai-ml"` - Artificial intelligence and machine learning
- `"blockchain"` - Distributed ledger technology
- `"robotics"` - Autonomous systems and robotics
- `"cybersecurity"` - Information security research
- `"nanotechnology"` - Nanoscale engineering

### Applied Sciences
- `"engineering"` - General engineering research
- `"energy"` - Renewable energy and sustainability
- `"materials"` - Advanced materials research
- `"agriculture"` - Agricultural innovation
- `"climate"` - Climate science and mitigation

### Social Sciences
- `"economics"` - Economic theory and analysis
- `"psychology"` - Behavioral and cognitive research
- `"education"` - Educational methodology
- `"sociology"` - Social systems research

## Quarterly Momentum System

The momentum system rewards consistent research activity:

- **Active Momentum**: Submit another grant within 12,960 blocks (~90 days)
- **Broken Momentum**: Wait longer than 90 days, momentum resets to 1
- **Momentum Counter**: Increments with each on-time grant

**Example Timeline:**
```
Grant 1: Block 10,000 → Momentum: 1
Grant 2: Block 20,000 → Momentum: 2 (within 12,960 blocks)
Grant 3: Block 35,000 → Momentum: 1 (gap > 12,960 blocks, resets)
```

**Benefits of High Momentum:**
- Demonstrates consistent research productivity
- Potential for future reputation-based features
- Foundation for governance participation
- Enhanced researcher credibility

## Error Codes

| Code | Name | Description |
|------|------|-------------|
| u800 | ERR-UNAUTHORIZED-ACCESS | Caller is not the lab director |
| u801 | ERR-FUNDING-MINIMUM | Grant amount below minimum requirement |
| u802 | ERR-INVALID-REQUEST | Invalid or malformed request |
| u803 | ERR-PIONEER-CLAIMED | Pioneer status already claimed |
| u804 | ERR-BAD-RESEARCHER | Researcher validation failed |
| u805 | ERR-LAB-SHUTDOWN | Lab is currently closed |
| u806 | ERR-TRANSACTION-ERROR | Transaction processing failed |
| u807 | ERR-GRANTS-INSUFFICIENT | Insufficient grants for requirement |
| u808 | ERR-PROOF-INVALID | Invalid proof or certificate |
| u809 | ERR-RESEARCHER-ABSENT | Researcher profile not found |
| u810 | ERR-VALUE-ZERO | Zero amount not allowed |

## Usage Examples

### For Researchers

```clarity
;; Submit your first grant application
(contract-call? .innovatelab apply-for-grant u5000000 (some "ai-ml"))

;; Apply for a larger grant in biotechnology
(contract-call? .innovatelab apply-for-grant u15000000 (some "biotech"))

;; Check your research portfolio
(contract-call? .innovatelab get-researcher-stats tx-sender)
;; Response: {lifetime-grants: u20000000, projects-funded: u2, quarterly-momentum: u2, ...}

;; After reaching 66 STX in lifetime grants, claim Pioneer status
(contract-call? .innovatelab claim-pioneer-recognition)

;; View a specific grant record
(contract-call? .innovatelab get-grant-details u0)

;; Check overall lab statistics
(contract-call? .innovatelab lab-metrics)
```

### For Lab Director

```clarity
;; Adjust minimum grant to 5 STX
(contract-call? .innovatelab set-grant-minimum u5000000)

;; Pause lab for quarterly review
(contract-call? .innovatelab toggle-operations)

;; Withdraw funds for equipment purchase
(contract-call? .innovatelab withdraw-funding u100000000)

;; Reopen lab after maintenance
(contract-call? .innovatelab toggle-operations)

;; Check total funding deployed
(contract-call? .innovatelab lab-metrics)
```

## Use Cases

### Academic Research Funding
- Transparent grant allocation system
- Immutable research portfolio tracking
- Multi-institution collaboration
- Performance metrics for tenure review

### Independent Researchers
- Access to decentralized funding
- Build credible research history
- Earn tokens proportional to impact
- Network with global research community

### Innovation Accelerators
- Track startup R&D investments
- Milestone-based funding releases
- Portfolio analytics and reporting
- Discovery token liquidity for exits

### Scientific DAOs
- Community-governed research priorities
- Transparent fund allocation
- Researcher reputation system
- Collaborative breakthrough rewards

### Corporate R&D
- Decentralized innovation labs
- Cross-company research collaboration
- IP rights and attribution tracking
- Research budget transparency

## Researcher Journey

### Emerging Researcher (0-3 Grants)
- Apply for initial funding
- Build research portfolio
- Establish domain expertise
- Begin momentum tracking

### Active Researcher (4-10 Grants)
- Maintain quarterly momentum
- Diversify research domains
- Accumulate Discovery Tokens
- Build toward Pioneer status

### Pioneer Researcher (22+ Grants)
- Claim Pioneer recognition
- Receive bonus Discovery Tokens
- Mentor emerging researchers
- Potential governance participation

## Security Considerations

- All researcher funds are held in the contract treasury
- Only the lab director can withdraw funds or modify settings
- The `lab-operational` flag provides emergency pause capability
- Token minting is 1:1 with STX grants (no inflation beyond bonuses)
- Grant records are immutable and permanently verifiable
- Pioneer status can only be claimed once per researcher

## Development

### Prerequisites
- Clarinet CLI (latest version)
- Stacks blockchain node (testnet/mainnet)
- Basic understanding of Clarity smart contracts

### Project Structure
```
innovatelab/
├── contracts/
│   └── innovatelab.clar
├── tests/
│   └── innovatelab_test.ts
├── Clarinet.toml
└── README.md
```
