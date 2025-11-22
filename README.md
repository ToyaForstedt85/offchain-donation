# Offchain Donation

An offchain donation platform leveraging blockchain for improved transparency and automation on the Stacks blockchain.

## Overview

Offchain Donation provides a transparent infrastructure for charitable giving with on-chain verification and routing. The donation-router contract handles donation processing, distribution, and verification while maintaining complete transparency and automated workflows.

## Features

- **Donation Routing**: Intelligent routing of donations to verified recipients
- **Recipient Registry**: Verified registry of charitable organizations and causes
- **Transparent Tracking**: Complete on-chain records of all donations
- **Batch Processing**: Efficient batch donation capabilities
- **Automated Distribution**: Smart contract-based fund distribution
- **Receipt Generation**: Immutable donation receipts for tax purposes
- **Campaign Management**: Support for specific donation campaigns
- **Impact Tracking**: Monitor donation impact and fund utilization

## Smart Contracts

### donation-router

The core routing and orchestration contract that handles:
- Donation acceptance and processing
- Recipient registration and verification
- Fund routing to designated recipients
- Receipt generation and storage
- Campaign creation and management
- Donation history tracking
- Batch donation processing
- Platform statistics

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd offchain-donation

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Run tests
npm test

# Open Clarinet console
clarinet console
```

## Architecture

The donation system follows a transparent flow:

1. **Recipient Registration**: Organizations register and get verified
2. **Donation Submission**: Donors send funds with designated recipients
3. **Routing**: Contract routes funds to verified recipients
4. **Receipt Generation**: Immutable receipts created for all donations
5. **Distribution**: Funds automatically distributed to recipients
6. **Tracking**: Complete audit trail of all transactions

## Use Cases

- Individual charitable giving
- Corporate social responsibility programs
- Disaster relief donations
- Educational fundraising
- Healthcare support campaigns
- Environmental conservation projects
- Community development initiatives
- Emergency response funding

## Key Features

### For Donors
- Direct donation to verified recipients
- Transparent fund tracking
- Tax receipt generation
- Batch donation capabilities
- Campaign-specific giving
- Donation history access

### For Recipients
- Verified recipient status
- Automated fund reception
- Transparent donor records
- Campaign management tools
- Impact reporting capabilities
- Platform integration

### For the Platform
- Complete transparency
- Automated routing
- Recipient verification system
- Fee management
- Statistical reporting
- Audit trail maintenance

## Security Considerations

- All recipients verified before registration
- Funds routed only to verified recipients
- Complete on-chain audit trail
- Receipt immutability
- Proper authorization for all actions
- Platform fee transparency

## Transparency Features

The platform ensures complete transparency through:
- On-chain donation records
- Public recipient registry
- Verifiable fund distribution
- Immutable receipt generation
- Open platform statistics

## Testing

The project includes comprehensive test coverage for all contract functions:

```bash
# Run all tests
npm test

# Run specific test file
npm test tests/donation-router.test.ts
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see LICENSE file for details

## Contact

For questions and support, please open an issue in the repository.
