# Artifact Gallery

Complete NFT collection with minting, transfers, marketplace, and creator royalties.

## What It Does

Artifact Gallery is a full-featured NFT contract that enables users to mint unique digital collectibles, list them for sale, transfer ownership, and automatically pay creator royalties on secondary sales.

## Key Features

- **NFT Minting**: Create unique tokens with metadata and rarity
- **Ownership Transfer**: Standard ERC721-like transfer mechanics
- **Approval System**: Approve operators and specific transfers
- **Built-in Marketplace**: List and buy NFTs directly
- **Creator Royalties**: Automatic 5% royalty on all sales
- **Token Burning**: Permanently destroy NFTs
- **Metadata Storage**: On-chain name, description, attributes, rarity

## How It Works

**For Creators:**
1. Mint NFT with metadata (name, description, attributes, rarity)
2. Token stored with IPFS URI
3. Automatically set as creator for royalties
4. List for sale or transfer directly
5. Earn 5% on all future sales

**For Collectors:**
1. Browse and buy listed NFTs
2. Transfer to other users
3. List owned NFTs for resale
4. Approve operators for management
5. Burn unwanted tokens

## Core Functions

**Minting:**
- `mint` - Create new NFT with full metadata

**Transfers:**
- `transfer` - Transfer NFT to another user
- `approve` - Approve specific address for token
- `set-approval-for-all` - Approve operator for all tokens

**Marketplace:**
- `list-for-sale` - List NFT with price
- `unlist` - Remove from marketplace
- `buy` - Purchase listed NFT

**Management:**
- `burn` - Destroy NFT permanently
- `claim-royalties` - Withdraw creator earnings

**Admin:**
- `update-base-uri` - Change metadata base URL
- `update-royalty-percentage` - Adjust royalty rate

## NFT Metadata

**On-Chain Data:**
- Name (128 chars)
- Description (512 chars UTF-8)
- Attributes (256 chars)
- Rarity tier

**Token Data:**
- Owner and creator addresses
- Token URI (IPFS hash)
- Mint timestamp
- Listing status and price

## Marketplace Features

**Listing:**
```
Token ID: 42
Owner: Alice
Price: 100 STX
Status: Listed

Anyone can buy instantly
```

**Buying:**
```
Purchase Price: 100 STX
Royalty (5%): 5 STX → Creator
Seller Receives: 95 STX
Buyer Gets: Token #42
```

## Royalty System

- **Default Rate**: 5% (configurable up to 20%)
- **Paid To**: Original creator on every sale
- **Automatic**: Deducted from sale price
- **Cumulative**: Track total royalties earned
- **Claimable**: Withdraw anytime

**Example:**
```
Original Sale: Creator sells for 100 STX
Secondary Sale: 200 STX
  - Royalty: 10 STX → Original creator
  - Seller: 190 STX

Third Sale: 300 STX
  - Royalty: 15 STX → Original creator
  - Seller: 285 STX

Creator Total Royalties: 25 STX

Approval Mechanics
Token-Specific:
clarityapprove(token-id: 42, approved: Bob)
// Bob can now transfer token #42
Operator Approval:
clarityset-approval-for-all(operator: Marketplace, approved: true)
// Marketplace can transfer all your NFTs
```

## Rarity Tiers

- Common
- Uncommon
- Rare
- Epic
- Legendary
- Mythic

## Use Cases

**Digital Art:**
- Artist creates unique pieces
- Collectors purchase and trade
- Artists earn ongoing royalties

**Gaming Items:**
- Unique in-game assets
- Player-owned items
- Cross-game compatibility

**Collectibles:**
- Limited edition releases
- Trading card collections
- Virtual memorabilia

**Virtual Real Estate:**
- Digital land parcels
- Virtual world assets
- Metaverse properties

**Membership Passes:**
- Exclusive access tokens
- Community memberships
- VIP privileges

## Data Tracked

**Per Token:**
- Current owner
- Original creator
- Metadata URI
- Mint timestamp
- Listing price
- Sale history

**Per User:**
- Owned tokens (up to 200)
- Created tokens
- Royalties earned
- Operator approvals

**Per Sale:**
- Seller and buyer
- Sale price
- Transaction time
- Royalty amount

## Security Features

- Owner-only transfers (or approved)
- Approval validation
- Existence checks
- Royalty caps (max 20%)
- Burn authorization
- Marketplace safety

## Example Collection

**Token #1:**
```
Name: "Cosmic Wanderer #1"
Description: "A lone traveler exploring the digital cosmos"
Attributes: "Background: Nebula, Eyes: Glowing, Outfit: Spacesuit"
Rarity: "Legendary"
Creator: Alice
Owner: Bob
Price: 250 STX (Listed)
```

**Token #2:**
```
Name: "Pixel Knight #2"
Description: "8-bit warrior from the retro realm"
Attributes: "Weapon: Sword, Armor: Gold, Helmet: Crown"
Rarity: "Epic"
Creator: Alice
Owner: Alice
Price: Not Listed
Benefits
For Creators:

Passive income from royalties
Proof of authenticity
Direct sales without middlemen
Full creative control

For Collectors:

True ownership
Verifiable provenance
Easy trading
Investment potential

For Platform:

Automated royalty distribution
Transparent transactions
Community-driven marketplace
Low operational overhead