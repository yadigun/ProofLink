# ProofLink

A decentralized identity attestation system built on the Stacks blockchain that issues verifiable credentials as NFTs (vNFTs) for reputation, education, and certifications. ProofLink provides a trustless infrastructure for credential issuance, verification, and revocation with built-in attestation capabilities.

## Overview

ProofLink implements a SIP-009 compliant NFT standard to represent verifiable credentials on-chain. The system enables authorized issuers to mint credentials, track their lifecycle, and revoke them when necessary. Each credential contains metadata including type, issuer information, issuance date, expiration date, and revocation status.

## Features

- **Verifiable Credentials as NFTs**: Each credential is minted as a unique NFT that can be owned, transferred, and verified on-chain
- **Multiple Credential Types**: Support for reputation, education, and certification credentials
- **Authorized Issuer System**: Role-based access control ensuring only approved entities can issue credentials
- **Credential Revocation**: Issuers can revoke credentials they have issued
- **Expiration Management**: Optional expiration dates for time-limited credentials
- **Batch Issuance**: Issue up to 10 credentials in a single transaction
- **Credential Validation**: Built-in validation checking for revocation and expiration status
- **Statistics Tracking**: Monitor credentials by type, owner, and issuer performance
- **Platform Fee System**: Configurable fee collection for credential issuance
- **SIP-009 Compliance**: Full compatibility with Stacks NFT standard for interoperability

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Standard**: SIP-009 NFT Trait
- **Clarity Version**: 3
- **Contract Name**: ProofLink

### Credential Types

The contract supports three predefined credential types:

- `CREDENTIAL-TYPE-REPUTATION` (u1): Reputation-based credentials
- `CREDENTIAL-TYPE-EDUCATION` (u2): Educational achievements and degrees
- `CREDENTIAL-TYPE-CERTIFICATION` (u3): Professional certifications

### Data Structures

**Credential Metadata**:
```clarity
{
  credential-type: uint,
  issuer: principal,
  issued-at: uint,
  expires-at: (optional uint),
  metadata-uri: (string-ascii 256),
  revoked: bool
}
```

**Issuer Statistics**:
```clarity
{
  total-issued: uint,
  total-revoked: uint
}
```

### Error Codes

- `u100`: Owner-only operation
- `u101`: Not token owner
- `u102`: Credential not found
- `u103`: Not authorized issuer
- `u104`: Already exists (e.g., credential already revoked)
- `u105`: Credential revoked
- `u106`: Invalid issuer

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ProofLink
```

2. Navigate to the contract directory:
```bash
cd ProofLink_contract
```

3. Install dependencies (if any):
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Issue a Credential

Issue a single credential to a recipient:

```clarity
(contract-call? .ProofLink issue-credential
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; recipient
  u2                                              ;; credential-type (education)
  "ipfs://QmX...metadata"                         ;; metadata-uri
  (some u52560))                                  ;; expires-at (optional block height)
```

### Batch Issue Credentials

Issue multiple credentials at once:

```clarity
(contract-call? .ProofLink batch-issue-credentials
  (list 'SP2J6... 'SP3K4... 'SP1AB...)  ;; recipients
  u1                                     ;; credential-type (reputation)
  "ipfs://QmY...metadata"                ;; metadata-uri
  none)                                  ;; expires-at (no expiration)
```

### Verify Credential Validity

Check if a credential is valid (not revoked and not expired):

```clarity
(contract-call? .ProofLink is-credential-valid u1)
;; Returns: (ok true) or (ok false)
```

### Revoke a Credential

Revoke a previously issued credential (issuer only):

```clarity
(contract-call? .ProofLink revoke-credential u1)
```

### Query Credentials by Owner

Get all credentials owned by an address:

```clarity
(contract-call? .ProofLink get-credentials-by-owner 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: (ok (list u1 u5 u12))
```

### Check Issuer Authorization

Verify if an address is authorized to issue credentials:

```clarity
(contract-call? .ProofLink check-issuer-authorization 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: (ok true) or (ok false)
```

## Contract Functions Documentation

### Administrative Functions

#### `add-authorized-issuer`
Authorize a principal to issue credentials (owner only).

**Parameters**:
- `issuer` (principal): Address to authorize

**Returns**: `(ok bool)`

**Access**: Contract owner only

---

#### `remove-authorized-issuer`
Remove authorization from a credential issuer (owner only).

**Parameters**:
- `issuer` (principal): Address to deauthorize

**Returns**: `(ok bool)`

**Access**: Contract owner only

---

#### `set-platform-fee`
Update the platform fee for credential issuance (owner only).

**Parameters**:
- `new-fee` (uint): Fee amount in microSTX

**Returns**: `(ok bool)`

**Access**: Contract owner only

**Default**: 1,000,000 microSTX (1 STX)

---

### Core Credential Functions

#### `issue-credential`
Issue a single verifiable credential to a recipient.

**Parameters**:
- `recipient` (principal): Address receiving the credential
- `credential-type` (uint): Type of credential (1=reputation, 2=education, 3=certification)
- `metadata-uri` (string-ascii 256): URI pointing to credential metadata
- `expires-at` (optional uint): Block height when credential expires (none for no expiration)

**Returns**: `(ok uint)` - Token ID of the issued credential

**Access**: Authorized issuers only

**Fee**: Platform fee is charged from issuer to contract owner

---

#### `revoke-credential`
Revoke a previously issued credential.

**Parameters**:
- `token-id` (uint): ID of the credential to revoke

**Returns**: `(ok bool)`

**Access**: Original issuer of the credential only

**Note**: Cannot revoke an already revoked credential

---

#### `batch-issue-credentials`
Issue multiple credentials in a single transaction.

**Parameters**:
- `recipients` (list 10 principal): List of addresses receiving credentials (max 10)
- `credential-type` (uint): Type of credential
- `metadata-uri` (string-ascii 256): URI pointing to credential metadata
- `expires-at` (optional uint): Block height when credentials expire

**Returns**: `(ok (list uint))` - List of token IDs

**Access**: Authorized issuers only

**Note**: This function has simplified fee handling for batch operations

---

#### `transfer`
Transfer a credential NFT to another address (SIP-009 standard).

**Parameters**:
- `token-id` (uint): ID of the credential to transfer
- `sender` (principal): Current owner
- `recipient` (principal): New owner

**Returns**: `(ok bool)`

**Access**: Token owner only

**Restrictions**: Cannot transfer revoked credentials

---

### Read-Only Functions

#### `is-credential-valid`
Check if a credential is valid (not revoked and not expired).

**Parameters**:
- `token-id` (uint): Credential ID to validate

**Returns**: `(ok bool)` - true if valid, false otherwise

---

#### `get-credential-metadata`
Retrieve complete metadata for a credential.

**Parameters**:
- `token-id` (uint): Credential ID

**Returns**: `(ok (optional metadata))` - Credential metadata or none

---

#### `get-credentials-by-owner`
Get all credentials owned by an address.

**Parameters**:
- `owner` (principal): Address to query

**Returns**: `(ok (list uint))` - List of token IDs (max 100)

---

#### `get-credential-type-count`
Get the total number of credentials issued for a specific type.

**Parameters**:
- `credential-type` (uint): Type to query

**Returns**: `(ok uint)` - Total count

---

#### `get-issuer-statistics`
Retrieve statistics for an issuer.

**Parameters**:
- `issuer` (principal): Issuer address

**Returns**: `(ok (optional {total-issued: uint, total-revoked: uint}))`

---

#### `check-issuer-authorization`
Check if an address is authorized to issue credentials.

**Parameters**:
- `issuer` (principal): Address to check

**Returns**: `(ok bool)`

---

#### `get-platform-fee`
Get the current platform fee for credential issuance.

**Returns**: `(ok uint)` - Fee in microSTX

---

#### `get-last-token-id`
Get the ID of the most recently issued credential.

**Returns**: `(ok uint)`

---

#### `get-token-uri`
Get the metadata URI for a credential (SIP-009 standard).

**Parameters**:
- `token-id` (uint): Credential ID

**Returns**: `(ok (optional string-ascii))` - Metadata URI

---

#### `get-owner`
Get the owner of a credential (SIP-009 standard).

**Parameters**:
- `token-id` (uint): Credential ID

**Returns**: `(ok (optional principal))` - Owner address

---

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract ProofLink
```

3. Interact with the contract using the examples above.

### Testnet Deployment

1. Configure your testnet settings in `ProofLink_contract/settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment on [Stacks Explorer (Testnet)](https://explorer.hiro.so/?chain=testnet)

### Mainnet Deployment

1. Configure mainnet settings in `ProofLink_contract/settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the generated deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

5. Verify deployment on [Stacks Explorer](https://explorer.hiro.so/)

**Important**: Ensure you have sufficient STX in your deployment wallet for transaction fees.

## Security Notes

### Access Control

- **Contract Owner**: The deployer address has exclusive rights to:
  - Add and remove authorized issuers
  - Modify platform fees
  - Automatically authorized as an issuer upon deployment

- **Authorized Issuers**: Can issue and revoke credentials they have issued

- **Credential Owners**: Can transfer their credentials to other addresses

### Security Considerations

1. **Immutable Issuance**: Once a credential is issued, its core metadata (type, issuer, issued-at) cannot be modified, only revoked

2. **Revocation Control**: Only the original issuer can revoke their credentials, preventing unauthorized revocation

3. **Transfer Restrictions**: Revoked credentials cannot be transferred, protecting the integrity of the system

4. **Fee Collection**: Platform fees are transferred atomically during issuance, preventing fee evasion

5. **Owner Limits**: Each owner can hold a maximum of 100 credentials to prevent unbounded storage growth

6. **Batch Limits**: Batch issuance is limited to 10 recipients to prevent transaction size issues

### Best Practices

- **Metadata Storage**: Store credential details off-chain (IPFS, Arweave) and reference via metadata-uri
- **Expiration Dates**: Use block heights for expiration to ensure deterministic validation
- **Issuer Vetting**: Carefully vet authorized issuers as they can issue credentials on behalf of the platform
- **Regular Audits**: Monitor issuer statistics to detect anomalous issuance patterns
- **Fee Management**: Adjust platform fees based on network conditions and business requirements

### Known Limitations

1. **No Credential Update**: Credentials cannot be updated after issuance; revoke and reissue for corrections
2. **Fixed Credential Types**: The three credential types are hardcoded; custom types require contract modification
3. **Batch Fee Simplification**: The batch issuance function does not collect per-credential fees
4. **Metadata URI Length**: Limited to 256 ASCII characters
5. **Owner Credential Cap**: Maximum 100 credentials per owner address

## License

This project is provided as-is for educational and commercial use. Please review the license file for specific terms and conditions.

## Support and Contribution

For issues, questions, or contributions, please refer to the project repository and follow the standard contribution guidelines.

## Additional Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [SIP-009 NFT Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-009/sip-009-nft-standard.md)
- [Clarinet Documentation](https://docs.hiro.so/clarinet)
- [Stacks Explorer](https://explorer.hiro.so/)
