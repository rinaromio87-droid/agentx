🤖 A decentralized marketplace for trading verified autonomous AI agents on the Stacks blockchain.

## Overview

AgentX is a comprehensive smart contract platform that enables users to register, trade, and verify AI agents in a trustless, decentralized manner. Built with Clarity smart contracts, AgentX provides a secure and transparent environment for the emerging AI agent economy.

## Key Features

### 🏪 **Agent Registration & Trading**
- Register AI agents with detailed metadata and pricing
- Secure peer-to-peer agent trading with automatic escrow
- Dynamic pricing with owner-controlled updates
- Toggle agents on/off the marketplace

### 🛡️ **Verification System**
- Professional verification process for agent authenticity
- Paid verification requests with fee-based system
- Admin-controlled verification approval/rejection
- Verified badge system for trusted agents

### ⭐ **Rating & Reputation**
- Community-driven rating system (1-5 stars)
- Written reviews with timestamp tracking
- Automated reputation scoring for users
- Sales and purchase history tracking

### 💰 **Economic Features**
- Platform fee collection (2.5% of each trade)
- Minimum price enforcement (1 STX)
- Verification fee system (0.5 STX)
- User reputation bonuses

### 🔧 **Administrative Controls**
- Agent suspension/unsuspension capabilities
- Dynamic verification fee adjustments
- Platform fee collector management
- Owner-only administrative functions

## Smart Contract Architecture

### Core Data Structures

#### Agents Map
Stores comprehensive agent information including:
- Owner, name, description, category
- Pricing, sale status, verification status
- Creation timestamp, sales history
- Rating aggregation, suspension status
- Optional metadata URI for extended data

#### User Management
- Agent ownership tracking per user
- Purchase and sales history
- Reputation scoring system
- Registration timestamps

#### Verification System
- Verification request tracking
- Fee payment records
- Status management (pending/approved/rejected)
- Admin reviewer assignment

#### Rating System
- Individual ratings per agent/rater pair
- Written reviews with timestamps
- Aggregated rating calculations
- Prevention of self-rating

## Key Functions

### Public Functions

#### Agent Management
- `register-agent`: Register new AI agents
- `update-agent-price`: Modify agent pricing
- `toggle-for-sale`: Control marketplace availability
- `purchase-agent`: Execute agent trades

#### Interaction Functions
- `rate-agent`: Submit ratings and reviews
- `request-verification`: Apply for verification

#### Administrative Functions
- `verify-agent`: Approve/reject verification requests
- `suspend-agent`: Suspend malicious agents
- `update-verification-fee`: Modify verification costs
- `update-fee-collector`: Change fee recipient

### Read-Only Functions
- `get-agent-info`: Retrieve complete agent data
- `get-user-agents`: List user's owned agents
- `get-user-reputation`: View user reputation scores
- `get-marketplace-stats`: Platform-wide statistics
- `calculate-agent-rating`: Compute average ratings

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 100  | ERR-OWNER-ONLY | Admin-only function access |
| 101  | ERR-NOT-FOUND | Resource does not exist |
| 102  | ERR-ALREADY-EXISTS | Duplicate resource creation |
| 103  | ERR-INSUFFICIENT-FUNDS | Inadequate balance |
| 104  | ERR-UNAUTHORIZED | Permission denied |
| 105  | ERR-INVALID-PRICE | Price below minimum |
| 106  | ERR-AGENT-NOT-FOR-SALE | Agent unavailable |
| 107  | ERR-CANNOT-BUY-OWN-AGENT | Self-purchase attempt |
| 108  | ERR-VERIFICATION-FAILED | Verification error |
| 109  | ERR-INVALID-RATING | Rating out of range |
| 110  | ERR-AGENT-SUSPENDED | Suspended agent access |

## Economic Model

### Fee Structure
- **Platform Fee**: 2.5% of each trade
- **Verification Fee**: 0.5 STX per verification request
- **Minimum Price**: 1 STX for all agents

### Reputation System
- **Seller Bonus**: +10 reputation points per sale
- **Buyer Bonus**: +5 reputation points per purchase
- **Rating Impact**: Community ratings affect agent visibility

## Getting Started

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet) installed
- Stacks wallet with STX balance
- Basic understanding of Clarity smart contracts

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd agentx
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Check contract syntax**
   ```bash
   clarinet check
   ```

4. **Run tests**
   ```bash
   npm test
   ```

### Deployment

1. **Deploy to testnet**
   ```bash
   clarinet deploy --testnet
   ```

2. **Deploy to mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## Usage Examples

### Registering an Agent
```clarity
(contract-call? .agentx-marketplace register-agent 
  "AutoTrader Pro"
  "Advanced trading algorithm with ML capabilities"
  "Finance"
  u5000000  ;; 5 STX
  (some "https://metadata.agentx.com/agent/1"))
```

### Purchasing an Agent
```clarity
(contract-call? .agentx-marketplace purchase-agent u1)
```

### Rating an Agent
```clarity
(contract-call? .agentx-marketplace rate-agent 
  u1 
  u5 
  "Excellent performance, highly recommended!")
```

## Security Features

- **Ownership Verification**: All agent modifications require ownership proof
- **Payment Escrow**: Automatic STX transfer handling with fee collection
- **Admin Controls**: Centralized oversight for malicious agent suspension
- **Input Validation**: Comprehensive parameter checking and bounds enforcement

## Contract Limits

- **Maximum Agents per User**: 100 agents
- **Rating Range**: 1-5 stars only
- **String Limits**: Names (64), descriptions (256), categories (32)
- **Review Length**: Maximum 256 characters

## Development

### Project Structure
```
agentx/
├── contracts/
│   └── agentx-marketplace.clar    # Main marketplace contract
├── tests/
│   └── agentx-marketplace.test.ts # TypeScript tests
├── settings/                      # Network configurations
├── Clarinet.toml                 # Project configuration
├── package.json                  # Dependencies
└── README.md                     # This file
```

### Testing
The project includes comprehensive TypeScript tests covering:
- Agent registration and trading flows
- Verification system functionality
- Rating and reputation mechanics
- Error condition handling
- Administrative functions

### Contributing
1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or contributions:
- Create an issue on GitHub
- Join our Discord community
- Check the [Stacks documentation](https://docs.stacks.co)

---

**Built with ❤️ for the decentralized AI agent economy**