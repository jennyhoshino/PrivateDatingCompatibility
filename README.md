# 💕 Private Dating Compatibility

> **Private compatibility matching for dating: users encrypt attributes, contract returns "match/no match" without revealing profiles**

A smart contract based on [Zama FHEVM](https://www.zama.ai/fhevm) for confidential dating compatibility checks. User profiles with 6 attributes are stored encrypted on-chain, and the match result (match/no match) is decrypted privately only by the user via EIP-712.

## 📋 Table of Contents

- [Project Idea](#-project-idea)
- [Architecture](#️-architecture)
- [Installation](#-installation)
- [Launch](#-launch)
  - [Backend (Smart Contract)](#backend-smart-contract)
  - [Frontend](#frontend)
- [Deploy Contract](#️-deploy-contract)
- [Example Commands](#-example-commands)
- [Contract Address](#-contract-address)
- [UI Screenshots](#-ui-screenshots)
- [Technical Details](#-technical-details)
- [Resources](#-resources)

---

## 💡 Project Idea

**Problem:** Traditional dating platforms expose user profiles, preferences, and compatibility scores publicly or to central servers, compromising privacy and potentially leading to data misuse.

**Solution:** Using Fully Homomorphic Encryption (FHE) from Zama enables:

1. **Users** register profiles with 6 encrypted attributes:
   - Examples: Age, Interests, Hobbies, Music taste, Sports preference, Food preference
   - All values stored as encrypted `euint8` (0-255)

2. **Admin (Owner)** sets encrypted minimum match threshold:
   - Number of matching attributes required (1-6)
   - Stored encrypted on-chain

3. **Users** check compatibility with another user:
   - Contract compares all 6 attributes **under encryption**
   - Counts how many attributes match
   - Returns encrypted boolean: `matches >= threshold`

4. **Users** decrypt their match result privately:
   - Uses **EIP-712 User Decrypt** (signature via MetaMask)
   - Sees only: 💕 **IT'S A MATCH!** or 💔 **NO MATCH**
   - No one can see actual attribute values or match count

### 🎯 Benefits

- ✅ **Complete Privacy**: Neither admin, other users, nor network operators see actual profile attributes
- ✅ **Encrypted Comparison**: FHE operations compare attributes without decryption
- ✅ **Boolean Result Only**: Users only learn if they match, not why or how many attributes matched
- ✅ **Decentralized**: Fully on-chain without trusted third parties
- ✅ **Private Decryption**: Only authorized parties see match results

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                          Frontend (UI)                          │
│  • Admin Setup: Set Encrypted Match Threshold (1-6)            │
│  • Register Profile: Submit 6 Encrypted Attributes             │
│  • Check Compatibility: Compare with Another User              │
│  • View Match: Decrypt Result (EIP-712)                        │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    Zama Relayer SDK (JS)                        │
│  • Client-side Encryption (euint8 × 6)                         │
│  • EIP-712 Signature Generation                                │
│  • User Decrypt API                                            │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│           Smart Contract (PrivateDatingCompatibility)           │
│  • FHE Operations:                                              │
│    - FHE.fromExternal() → import encrypted values              │
│    - FHE.eq() → compare attributes (encrypted)                 │
│    - FHE.select() → convert bool to uint (encrypted)           │
│    - FHE.add() → sum matching attributes (encrypted)           │
│    - FHE.ge() → check if sum >= threshold (encrypted)          │
│  • Access Control (onlyOwner)                                  │
│  • Permission Management (allow, allowThis)                    │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    Zama FHEVM (Ethereum Sepolia)                │
│  • Fully Homomorphic Encryption on-chain                       │
│  • Encrypted State Storage (euint8, ebool)                     │
└─────────────────────────────────────────────────────────────────┘
```

### 📦 Technology Stack

**Smart Contract:**
- Solidity ^0.8.24
- Zama FHEVM (@fhevm/solidity)
- Hardhat for development

**Frontend:**
- Vanilla HTML/CSS/JS (Single Page Application)
- Ethers.js v6 (Web3 interaction)
- Zama Relayer SDK (Encryption/Decryption)
- Romantic gradient UI with floating hearts animation

---

## 📦 Installation

### Requirements

- **Node.js** >= 20
- **npm** >= 7.0.0
- **MetaMask** (browser extension)
- **Sepolia ETH** (for testing on Sepolia testnet)

### Installation Steps

```bash
# 1. Clone the repository
git clone https://github.com/OlehK25/private-dating-compatibility.git
cd private-dating-compatibility

# 2. Install dependencies
npm install

# 3. Create .env file
cp .env.example .env

# 4. Add your private key to .env
# MNEMONIC="your twelve word mnemonic seed phrase here"
# or
# DEPLOYER_PRIVATE_KEY="0xYourPrivateKeyHere"
```

### .env Configuration

Create a `.env` file in the project root:

```env
# Deployer Account
MNEMONIC="your twelve word mnemonic seed phrase here"
# or use private key directly:
# DEPLOYER_PRIVATE_KEY="0xYourPrivateKeyHere"

# Sepolia RPC (optional, uses public endpoint if not set)
# SEPOLIA_RPC_URL="https://sepolia.infura.io/v3/YOUR_KEY"

# Etherscan API Key (for contract verification)
# ETHERSCAN_API_KEY="YOUR_ETHERSCAN_API_KEY"
```

⚠️ **IMPORTANT**: Never commit the `.env` file to git!

---

## 🚀 Launch

### Backend (Smart Contract)

#### 1. Compile Contract

```bash
npm run compile
```

This will compile `contracts/PrivateDatingCompatibility.sol` and generate artifacts and typechain types.

#### 2. Run Tests (optional)

```bash
# Local tests
npm run test

# Tests on Sepolia testnet (requires ETH)
npm run test:sepolia
```

#### 3. Deploy to Sepolia

```bash
npm run deploy:sepolia
```

After successful deployment, you'll see the contract address:

```
Deployed at: 0xA6256DfAbC7F873A23D234418F13DfecEd8709EB
```

**Save this address** - you'll need it for the frontend!

---

### Frontend

The frontend is a single-page application (HTML + vanilla JS) located in `frontend-dating/public/index.html`.

#### Launch via Simple HTTP Server

**Option 1: Python (built-in)**

```bash
cd frontend-dating/public
python3 -m http.server 8080
```

Open in browser: `http://localhost:8080`

**Option 2: Node.js http-server**

```bash
# Install globally (one time)
npm install -g http-server

# Start server
cd frontend-dating/public
http-server -p 8080
```

Open in browser: `http://localhost:8080`

**Option 3: Live Server (VS Code Extension)**

1. Install "Live Server" extension in VS Code
2. Open `frontend-dating/public/index.html`
3. Click "Go Live" in the status bar

#### Configure Contract Address

After deploying the contract, update the address in `frontend-dating/public/index.html`:

```javascript
// Find this line (around line 790):
const CONFIG = {
  CONTRACT_ADDRESS: "0xA6256DfAbC7F873A23D234418F13DfecEd8709EB", // 👈 Replace with your address
  RELAYER_URL: "https://relayer.testnet.zama.cloud",
  CHAIN_ID_HEX: "0xaa36a7",
  NETWORK_NAME: "Sepolia",
  ATTR_COUNT: 6
};
```

---

## 🛠️ Deploy Contract

### Method 1: Automatic (hardhat-deploy)

The simplest way - use our universal deploy script:

```bash
npm run deploy:sepolia
```

The script automatically:
- Finds the `PrivateDatingCompatibility.sol` contract
- Deploys it from your deployer account
- Outputs the contract address

### Method 2: With Parameters via ENV

If you need to configure additional parameters:

```bash
# Specify exact contract name
CONTRACT_NAME=PrivateDatingCompatibility npm run deploy:sepolia

# Specify contract file
CONTRACT_FILE=PrivateDatingCompatibility.sol npm run deploy:sepolia

# Specify number of confirmations
WAIT_CONFIRMS=2 npm run deploy:sepolia
```

### Method 3: Manual Deploy via Hardhat Console

```bash
npx hardhat console --network sepolia
```

In console:

```javascript
const PrivateDatingCompatibility = await ethers.getContractFactory("PrivateDatingCompatibility");
const contract = await PrivateDatingCompatibility.deploy();
await contract.waitForDeployment();
console.log("Contract deployed to:", await contract.getAddress());
```

### Verify Contract on Etherscan

After deployment, verify the contract for transparency:

```bash
# Use your contract address
npx hardhat verify --network sepolia 0xA6256DfAbC7F873A23D234418F13DfecEd8709EB
```

---

## 📝 Example Commands

### Smart Contract Development

```bash
# Compilation
npm run compile

# Run tests
npm run test

# Run tests on Sepolia
npm run test:sepolia

# Generate TypeChain types
npm run typechain

# Clean artifacts
npm run clean

# Code linting
npm run lint

# Code formatting
npm run prettier:write

# Code coverage
npm run coverage
```

### Deploy and Verification

```bash
# Deploy to localhost (need to start local node first)
npm run chain  # in separate terminal
npm run deploy:localhost

# Deploy to Sepolia
npm run deploy:sepolia

# Verify on Etherscan
npm run verify:sepolia -- 0xYOUR_CONTRACT_ADDRESS
```

### Frontend

```bash
# Launch frontend via Python
cd frontend-dating/public && python3 -m http.server 8080

# Launch frontend via Node.js
npx http-server frontend-dating/public -p 8080

# Or use any other static server
```

---

## 📍 Contract Address

### Sepolia Testnet (Current Deployment)

```
Contract: PrivateDatingCompatibility
Address:  0xA6256DfAbC7F873A23D234418F13DfecEd8709EB
Network:  Sepolia Testnet
Chain ID: 11155111
Explorer: https://sepolia.etherscan.io/address/0xA6256DfAbC7F873A23D234418F13DfecEd8709EB
```

### Main Contract Functions

**Owner Functions:**
```solidity
function setEncryptedMinMatches(
    externalEuint8 externalMinMatches,
    bytes calldata attestation
) external onlyOwner

// DEV/TEST only:
function setMinMatchesPlain(uint8 plainMin) external onlyOwner
```

**User Functions:**
```solidity
function registerProfile(
    externalEuint8[6] calldata externalAttrs,
    bytes calldata attestation
) external

function checkCompatibility(address target) external
```

**View Functions:**
```solidity
function getMatchHandle(address target) external view returns (bytes32)
function isRegistered(address user) external view returns (bool)
function ATTR_COUNT() external view returns (uint8)
function thresholdSet() external view returns (bool)
```

**Admin Functions (Owner):**
```solidity
function publishMatch(address requester, address target) external onlyOwner
function grantMatchAccess(
    address requester,
    address target,
    address to
) external onlyOwner
```

---

## 📸 UI Screenshots

### 1. Admin Setup - Setting Match Threshold

> **Section for Contract Owner**
>
> - Set minimum matching attributes (1-6)
> - Encryption via Zama Relayer SDK
> - Send transaction to contract
> - Display encrypted threshold handle
<img width="1920" height="919" alt="image" src="https://github.com/user-attachments/assets/3f482b85-c0b0-4eed-8e7e-93bcbf5d897a" />


### 2. Register Profile - Create Encrypted Profile

> **Section for Users**
>
> - Input 6 personal attributes (age, interests, hobbies, etc.)
> - Each value: 0-255 (euint8)
> - Client-side encryption (all 6 attributes)
> - Display all 6 encrypted handles
> - Save transaction hash
<img width="1920" height="919" alt="image" src="https://github.com/user-attachments/assets/9c421c58-fa0f-429a-98df-ad4b5049d9d1" />


### 3. Check Compatibility - Private Comparison

> **Section for compatibility checking**
>
> - Enter target user's address
> - Smart contract compares all 6 attributes encrypted
> - Counts matching attributes (encrypted)
> - Compares count with threshold (encrypted)
> - Returns encrypted boolean result
<img width="1920" height="919" alt="image" src="https://github.com/user-attachments/assets/c4ee5ac3-3eb4-4712-b029-9835d4e12066" />


### 4. View Match - Decrypt Result

> **Section for viewing match result**
>
> - Fetch encrypted match handle from contract
> - EIP-712 User Decrypt via MetaMask
> - Display result with animation:
>   - 💕 **IT'S A MATCH!** (green glow, pulse)
>   - 💔 **NO MATCH** (pink glow)
> - Owner functions: Grant Access, Make Public
<img width="1920" height="919" alt="image" src="https://github.com/user-attachments/assets/88d177fe-aaa8-4e84-95e4-86afecbac9e1" />


### 5. Romantic Design - Floating Hearts

> **Unique UI features**
>
> - Animated gradient background (purple-pink-magenta)
> - Floating hearts animation
> - Soft glassmorphism effects
> - Rounded card design
> - Pulse animations

---

## 🎨 Design Features

### Unique Romantic Futuristic Design

- **Color Scheme**: Purple (#9D4EDD) + Pink (#FF6B9D) + Cyan (#00F5D4)
- **Animated Background**: Gradient shifts smoothly across the screen
- **Floating Hearts**: 9 hearts continuously float upward
- **Glassmorphism**: Soft glass effects with backdrop blur
- **Rounded Everything**: All elements use border-radius (no sharp angles)
- **Pulse Animations**: Hearts and active elements pulse gently
- **Soft Shadows**: Gentle glowing shadows instead of hard edges

### UI/UX Features

- ✅ **Connect/Disconnect Wallet** with automatic state change
- ✅ **Auto-switch to Sepolia** if user is on different network
- ✅ **Gas Estimation** with 20% buffer for FHE operations
- ✅ **Real-time Logging** of every operation
- ✅ **Encrypted Handles Display** with scroll for long values
- ✅ **Etherscan Links** for all transactions
- ✅ **Responsive Design** for mobile/tablet/desktop
- ✅ **Animated Match Result** with glowing effects

---

## 🔧 Technical Details

### How Compatibility Matching Works

#### Step 1: Profile Registration
```solidity
// User submits 6 encrypted attributes
euint8[6] memory attrs;
for (uint8 i = 0; i < 6; i++) {
    attrs[i] = FHE.fromExternal(externalAttrs[i], attestation);
    FHE.allowThis(attrs[i]);
    FHE.allow(attrs[i], msg.sender);
}
```

#### Step 2: Compatibility Check
```solidity
// Count matching attributes (all encrypted)
euint8 matchesCount = FHE.asEuint8(0);

for (uint8 i = 0; i < 6; i++) {
    // Compare: attr[i] == target_attr[i]
    ebool eq = FHE.eq(requester.attrs[i], target.attrs[i]);

    // Convert bool to uint (1 if equal, 0 otherwise)
    euint8 addend = FHE.select(eq, one, zero);

    // Add to total
    matchesCount = FHE.add(matchesCount, addend);
}
```

#### Step 3: Threshold Comparison
```solidity
// Check if matchesCount >= minMatchesEncrypted
ebool meets = FHE.ge(matchesCount, _minMatchesEncrypted);

// Store result (encrypted boolean)
_matches[requester][target] = meets;
```

#### Step 4: Private Decryption
```javascript
// Frontend: EIP-712 User Decrypt
const kp = generateKeypair();
const eip = relayer.createEIP712(kp.publicKey, [contractAddress], startTs, days);
const sig = await signer.signTypedData(eip.domain, eip.types, eip.message);

const decrypted = await relayer.userDecrypt(
    [{ handle, contractAddress }],
    kp.privateKey,
    kp.publicKey,
    sig,
    [contractAddress],
    userAddress,
    startTs,
    days
);

// Result: true (match) or false (no match)
```

### Permissions Management

```solidity
// Grant permissions to owner and both users
FHE.allow(meets, owner);
FHE.allow(meets, requester);
FHE.allow(meets, target);
FHE.allowThis(meets);
```

### Privacy Guarantees

- ✅ **Attribute Values**: Never revealed (stored as euint8)
- ✅ **Match Count**: Never revealed (computed as euint8)
- ✅ **Threshold**: Never revealed (stored as euint8)
- ✅ **Comparison Logic**: Executed under encryption
- ✅ **Final Result**: Only boolean (match/no match) decryptable by authorized users

---

## 📚 Resources

### Documentation

- [Zama FHEVM Docs](https://docs.zama.ai/fhevm)
- [FHEVM Solidity Library](https://github.com/zama-ai/fhevm)
- [Hardhat Documentation](https://hardhat.org/docs)
- [Ethers.js v6 Docs](https://docs.ethers.org/v6/)

### Useful Links

- [Sepolia Faucet](https://sepoliafaucet.com/) - get test ETH
- [Sepolia Etherscan](https://sepolia.etherscan.io/) - explorer
- [MetaMask](https://metamask.io/) - wallet browser extension
- [Zama Discord](https://discord.fhe.org) - community support

---


## 📄 License

This project is licensed under the **BSD-3-Clause-Clear License** - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- **[Zama](https://www.zama.ai/)** - for FHEVM technology and support
- **Ethereum Foundation** - for Sepolia testnet
- **Hardhat Team** - for excellent development framework

---

## 🔒 Use Cases

### Real-World Applications

1. **Dating Apps**
   - Users create encrypted profiles
   - Platform matches compatible users
   - Privacy-preserving recommendations

2. **Professional Networking**
   - Skill matching without revealing exact expertise levels
   - Confidential job compatibility checks

3. **Team Formation**
   - Find team members with compatible work styles
   - Private personality assessments

4. **Medical Matching**
   - Donor-recipient compatibility (anonymous)
   - Clinical trial participant matching

5. **Housing/Roommate Matching**
   - Lifestyle compatibility checks
   - Privacy-preserving preferences

---

<div align="center">

**Built with 💕 using Zama FHEVM**

⭐ Star this repo if you find it useful!

</div>