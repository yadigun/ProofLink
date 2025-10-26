# ProofLink Smart Contract

## Overview
ProofLink is a decentralized identity attestation system that issues verifiable credentials (vNFTs) for reputation, education, and certifications on the Stacks blockchain.

## Key Features

### 1. **Credential Types**
- Reputation (`CREDENTIAL-TYPE-REPUTATION` = 1)
- Education (`CREDENTIAL-TYPE-EDUCATION` = 2)
- Certification (`CREDENTIAL-TYPE-CERTIFICATION` = 3)

### 2. **Core Functionality**

#### Issue Credentials
- `issue-credential`: Issue a single verifiable credential NFT
- `batch-issue-credentials`: Issue credentials to multiple recipients
- Requires authorized issuer status
- Pays platform fee (1 STX default)
- Supports optional expiration dates
- Stores metadata URI for credential details

#### Credential Management
- `revoke-credential`: Revoke a credential (issuer only)
- `transfer`: Transfer credential to another user (prevents transfer of revoked credentials)
- `is-credential-valid`: Check if credential is valid (not revoked and not expired)

#### Authorization
- `add-authorized-issuer`: Add new credential issuer (owner only)
- `remove-authorized-issuer`: Remove issuer authorization (owner only)
- Contract owner is automatically authorized on deployment

### 3. **Data Tracking**
- **Credential Metadata**: Type, issuer, issue date, expiration, URI, revocation status
- **Owner Credentials**: List of all credentials owned by each address
- **Issuer Statistics**: Total issued and revoked credentials per issuer
- **Type Statistics**: Count of credentials by type

### 4. **Read-Only Functions**
- `get-credential-metadata`: Get full credential details
- `get-credentials-by-owner`: List all credentials for an address
- `get-credential-type-count`: Count credentials by type
- `get-issuer-statistics`: Get issuer's issue/revoke stats
- `check-issuer-authorization`: Verify issuer status
- `get-platform-fee`: Check current platform fee
- `get-last-token-id`: Get the latest token ID
- `get-token-uri`: Get metadata URI for a credential
- `get-owner`: Get owner of a credential

### 5. **SIP-009 NFT Standard Compliance**
Implements core NFT functions:
- `get-last-token-id`
- `get-token-uri`
- `get-owner`
- `transfer`

## Security Features
- Only authorized issuers can create credentials
- Only credential issuers can revoke their own credentials
- Revoked credentials cannot be transferred
- Contract owner controls issuer authorization
- Platform fee prevents spam

## Usage Example

1. **Deploy Contract**: Contract owner is automatically an authorized issuer
2. **Add Issuers**: Owner adds trusted organizations as authorized issuers
3. **Issue Credentials**: Authorized issuers mint credentials for users
4. **Verify Credentials**: Anyone can check credential validity and metadata
5. **Revoke if Needed**: Issuers can revoke credentials if they become invalid

## Error Codes
- `u100`: Owner-only operation
- `u101`: Not token owner
- `u102`: Credential not found
- `u103`: Not authorized
- `u104`: Already exists/revoked
- `u105`: Credential revoked
- `u106`: Invalid issuer

## Contract Status
✅ Successfully compiled with Clarinet
✅ Ready for testing and deployment
