# ArtistDistricts

A decentralized smart contract platform on the Stacks blockchain that enables digital artists to create virtual galleries (districts), showcase their artwork, and facilitate peer-to-peer art sales with built-in royalty and platform fee mechanisms.

## Overview

ArtistDistricts provides a comprehensive ecosystem for digital artists to register their profiles, create dedicated gallery spaces called "districts," list their artwork for sale, and enable secure on-chain purchases. The platform leverages IPFS for decentralized artwork storage and uses STX tokens for all transactions.

## Features

- **Artist Registration**: Artists can register with a name and bio, creating a verified on-chain identity
- **District Management**: Create and manage multiple gallery spaces (up to 100 per artist)
- **Artwork Listings**: Upload artwork metadata with IPFS references and set prices
- **Secure Purchases**: Built-in payment splitting with platform fees and direct artist payments
- **Secondary Market**: Support for artwork resale with updated pricing
- **Transparent History**: On-chain sales tracking for provenance and ownership verification
- **Profile Management**: Update artist profiles and district information at any time
- **Gallery Organization**: Each district can contain up to 200 artworks

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Platform Fee**: 5% (configurable, max 20%)
- **Maximum Districts per Artist**: 100
- **Maximum Artworks per District**: 200

### Contract Architecture

The contract utilizes the following data structures:

- **Artists Map**: Stores artist profiles with registration metadata
- **Districts Map**: Gallery spaces owned by artists
- **Artworks Map**: Individual artwork listings with IPFS references
- **Sales Map**: Historical transaction records
- **Artist-Districts Map**: Links artists to their created districts
- **District-Artworks Map**: Links districts to their contained artworks

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ArtistDistricts
```

2. Install dependencies:
```bash
cd ArtistDistricts_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage and cost analysis:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Register as an Artist

```clarity
(contract-call? .ArtistDistricts register-artist "ArtistName" u"Artist bio and description")
```

### Create a District (Gallery)

```clarity
(contract-call? .ArtistDistricts create-district u"Gallery Name" u"Gallery description showcasing digital art")
```

### List an Artwork

```clarity
(contract-call? .ArtistDistricts create-artwork
    u1  ;; district-id
    u"Artwork Title"
    u"Detailed artwork description"
    "QmX...IPFS-hash"  ;; IPFS hash
    u1000000)  ;; price in microSTX (1 STX)
```

### Purchase an Artwork

```clarity
(contract-call? .ArtistDistricts purchase-artwork u1)  ;; artwork-id
```

### Update Artwork Details

```clarity
(contract-call? .ArtistDistricts update-artwork
    u1  ;; artwork-id
    u"Updated Title"
    u"Updated description"
    u2000000  ;; new price
    true)  ;; for-sale status
```

### Resell a Purchased Artwork

```clarity
(contract-call? .ArtistDistricts resell-artwork u1 u1500000)  ;; artwork-id, new-price
```

## Contract Functions Documentation

### Read-Only Functions

#### `get-artist (artist principal)`
Returns the artist profile data for the specified principal.

**Returns**: `(response (optional artist-data) uint)`

#### `get-district (district-id uint)`
Retrieves district information by district ID.

**Returns**: `(response (optional district-data) uint)`

#### `get-artwork (artwork-id uint)`
Fetches artwork details by artwork ID.

**Returns**: `(response (optional artwork-data) uint)`

#### `get-artist-districts (artist principal)`
Returns a list of district IDs owned by the artist.

**Returns**: `(response (list 100 uint) uint)`

#### `get-district-artworks (district-id uint)`
Returns a list of artwork IDs in the specified district.

**Returns**: `(response (list 200 uint) uint)`

#### `get-district-count ()`
Returns the total number of districts created.

**Returns**: `(response uint uint)`

#### `get-artwork-count ()`
Returns the total number of artworks created.

**Returns**: `(response uint uint)`

#### `get-platform-fee ()`
Returns the current platform fee percentage.

**Returns**: `(response uint uint)`

#### `is-artist-registered (artist principal)`
Checks if an artist is registered.

**Returns**: `bool`

### Public Functions

#### `register-artist (name (string-ascii 50)) (bio (string-utf8 500))`
Registers a new artist on the platform.

**Parameters**:
- `name`: Artist's display name (max 50 ASCII characters)
- `bio`: Artist's biography (max 500 UTF-8 characters)

**Returns**: `(response bool uint)`

**Errors**:
- `err-already-exists (u102)`: Artist is already registered

#### `update-artist-profile (name (string-ascii 50)) (bio (string-utf8 500))`
Updates an existing artist's profile information.

**Parameters**:
- `name`: Updated display name
- `bio`: Updated biography

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-found (u101)`: Artist not registered

#### `create-district (name (string-utf8 100)) (description (string-utf8 500))`
Creates a new district (gallery) for the calling artist.

**Parameters**:
- `name`: District name (max 100 UTF-8 characters)
- `description`: District description (max 500 UTF-8 characters)

**Returns**: `(response uint uint)` - Returns the new district ID

**Errors**:
- `err-unauthorized (u103)`: Caller is not a registered artist

#### `update-district (district-id uint) (name (string-utf8 100)) (description (string-utf8 500))`
Updates an existing district's information.

**Parameters**:
- `district-id`: ID of the district to update
- `name`: Updated district name
- `description`: Updated district description

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-found (u101)`: District not found
- `err-unauthorized (u103)`: Caller is not the district owner

#### `create-artwork (district-id uint) (title (string-utf8 100)) (description (string-utf8 500)) (ipfs-hash (string-ascii 100)) (price uint)`
Creates a new artwork listing in a district.

**Parameters**:
- `district-id`: ID of the district to add artwork to
- `title`: Artwork title (max 100 UTF-8 characters)
- `description`: Artwork description (max 500 UTF-8 characters)
- `ipfs-hash`: IPFS content hash (max 100 ASCII characters)
- `price`: Price in microSTX (must be greater than 0)

**Returns**: `(response uint uint)` - Returns the new artwork ID

**Errors**:
- `err-not-found (u101)`: District not found
- `err-unauthorized (u103)`: Caller is not the district owner
- `err-invalid-price (u104)`: Price must be greater than 0

#### `update-artwork (artwork-id uint) (title (string-utf8 100)) (description (string-utf8 500)) (price uint) (for-sale bool)`
Updates an existing artwork's details.

**Parameters**:
- `artwork-id`: ID of the artwork to update
- `title`: Updated artwork title
- `description`: Updated artwork description
- `price`: Updated price in microSTX
- `for-sale`: Whether the artwork is available for purchase

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-found (u101)`: Artwork not found
- `err-unauthorized (u103)`: Caller is not the artwork owner
- `err-invalid-price (u104)`: Price must be greater than 0

#### `purchase-artwork (artwork-id uint)`
Purchases an artwork, transferring ownership and payment.

**Parameters**:
- `artwork-id`: ID of the artwork to purchase

**Returns**: `(response bool uint)`

**Process**:
1. Validates artwork is for sale
2. Calculates platform fee (default 5%)
3. Transfers seller amount to artwork owner
4. Transfers platform fee to contract owner
5. Updates artwork ownership
6. Records sale in sales history

**Errors**:
- `err-not-found (u101)`: Artwork not found
- `err-not-for-sale (u106)`: Artwork is not listed for sale
- `err-unauthorized (u103)`: Buyer cannot be the seller
- `err-insufficient-funds (u105)`: Buyer has insufficient STX balance

#### `resell-artwork (artwork-id uint) (new-price uint)`
Lists a previously purchased artwork for resale.

**Parameters**:
- `artwork-id`: ID of the artwork to resell
- `new-price`: New listing price in microSTX

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-found (u101)`: Artwork not found
- `err-unauthorized (u103)`: Caller is not the artwork owner
- `err-invalid-price (u104)`: Price must be greater than 0

#### `set-platform-fee (new-fee uint)`
Updates the platform fee percentage (contract owner only).

**Parameters**:
- `new-fee`: New fee percentage (0-20)

**Returns**: `(response bool uint)`

**Errors**:
- `err-owner-only (u100)`: Caller is not the contract owner
- `err-invalid-input (u107)`: Fee exceeds maximum of 20%

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-not-found` | Requested resource does not exist |
| u102 | `err-already-exists` | Resource already exists |
| u103 | `err-unauthorized` | Caller lacks permission for this action |
| u104 | `err-invalid-price` | Price must be greater than zero |
| u105 | `err-insufficient-funds` | Insufficient STX balance for transaction |
| u106 | `err-not-for-sale` | Artwork is not currently listed for sale |
| u107 | `err-invalid-input` | Invalid parameter value provided |

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL.

### Testnet Deployment

1. Configure your testnet wallet in `settings/Devnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure your mainnet wallet in `settings/Mainnet.toml`

2. Review and test thoroughly on testnet first

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment

- Record the deployed contract address
- Verify all functions are accessible
- Test registration, district creation, and artwork listing
- Monitor initial platform fee settings

## Security Notes

### Best Practices

1. **Price Validation**: All prices must be greater than zero to prevent zero-value transfers
2. **Ownership Checks**: Functions verify caller ownership before allowing modifications
3. **Registration Requirements**: Artists must register before creating districts
4. **Sale Status Verification**: Purchase function validates artwork is actually for sale
5. **Self-Purchase Prevention**: Buyers cannot purchase their own artworks
6. **Platform Fee Limits**: Maximum fee is capped at 20% to protect users

### Known Limitations

1. **District Limit**: Artists can create a maximum of 100 districts
2. **Artwork per District**: Each district can contain up to 200 artworks
3. **Immutable IPFS Hash**: Artwork IPFS hashes cannot be updated after creation
4. **No Auction Mechanism**: Only fixed-price sales are supported
5. **Single Owner**: Artworks can only have one owner at a time (no fractional ownership)

### Recommendations

- Store high-resolution artwork files on IPFS before creating listings
- Keep backup copies of IPFS hashes for all artwork
- Verify IPFS content availability before purchasing
- Test all operations on testnet before mainnet deployment
- Monitor platform fee changes if you're a frequent seller
- Ensure sufficient STX balance before attempting purchases
- Consider gas costs when creating multiple districts or artworks

### Audit Status

This contract has not undergone a professional security audit. Users should exercise caution and perform their own due diligence before interacting with the contract on mainnet.

## License

ISC

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the repository.
