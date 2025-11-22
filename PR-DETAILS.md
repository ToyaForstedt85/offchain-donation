## Overview
This PR introduces an offchain donation platform leveraging blockchain for improved transparency and automation, enabling verifiable charitable giving on the Stacks blockchain.

## Changes Made

### donation-router Contract
A comprehensive routing contract with 333 lines of Clarity code implementing:

**Recipient Management**
- Registration system for charitable organizations
- Owner-controlled verification process
- Recipient statistics tracking (total received, donation count)
- Verification status management
- Registration timestamp tracking

**Donation Processing**
- Direct donation to verified recipients
- Minimum donation enforcement (0.01 STX)
- Platform fee collection (2%)
- Automatic recipient payment
- Receipt hash generation with SHA256
- Campaign-specific donation support
- Message attachment capability

**Campaign System**
- Verified recipient campaign creation
- Goal setting and tracking
- Raised amount monitoring
- Active/inactive status management
- Duration-based campaigns
- Campaign-specific donations
- Recipient-only campaign management

**Receipt Generation**
- Automatic receipt creation for all donations
- Receipt hash for verification
- Receipt data storage
- Immutable donation records
- Tax documentation support

**Donor Tracking**
- Complete donation history per donor
- Total donated amount tracking
- Donation count statistics
- First donation timestamp
- Lifetime giving records

**Batch Donations**
- Multiple recipient support (up to 10)
- Single transaction processing
- Efficient bulk giving
- Simplified corporate donations

## Key Features
- **Verified Recipients**: Only verified organizations can receive donations
- **Transparent Routing**: All donations tracked on-chain
- **Receipt System**: Automatic receipt generation with hash verification
- **Campaign Support**: Recipients can create fundraising campaigns
- **Donor History**: Complete giving records for all donors
- **Batch Processing**: Efficient multi-recipient donations
- **Automated Distribution**: Immediate payment to recipients

## Technical Details
- No cross-contract calls or traits used
- 8 error constants for comprehensive error handling
- Uses `stacks-block-height` for timestamp tracking
- SHA256 for receipt hash generation
- Proper escrow with `as-contract` for STX transfers
- Platform fee system (2% default)
- Match expressions for optional campaign validation
- Nested let bindings for complex donation logic
- Private helper function for batch processing

## Recipient Verification
Recipients must:
- Register with their name
- Wait for owner verification
- Maintain verified status to receive donations
- Build trust through donation history

## Receipt System
Each donation generates:
- Unique receipt hash
- Receipt data storage
- Verifiable on-chain proof
- Tax documentation support

## Testing
Contract passes `clarinet check` with only informational warnings about unchecked data (expected for user inputs like names, messages, and campaign titles).

## Impact
Enables transparent charitable giving with verifiable recipients, automated fund distribution, and complete audit trails, increasing trust in online philanthropy.
