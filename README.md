# Onchain Avatar

A 1-of-1 pixel-art avatar NFT (ERC-721) whose **image is stored entirely on-chain**.
No IPFS, no server: `tokenURI()` builds the JSON metadata and the SVG inside the contract.

![avatar](art/rendered-from-chain.png)

## How it works

```text
mint()      → token #1 → your wallet
tokenURI(1) → "data:application/json;base64,…"
                 └─ {"name", "attributes", "image": "data:image/svg+xml;base64,<24×24 SVG>"}
```

| Piece | Where |
|-------|-------|
| Contract | `src/OnchainAvatar.sol` |
| Tests (6) | `test/OnchainAvatar.t.sol` |
| Deploy + mint script | `script/Deploy.s.sol` |
| Artwork (1.2 KB SVG) | `art/punk-brown.svg` |

## Run the tests

```bash
forge test
```

## Deploy to Base

1. Import your deployer wallet into Foundry's encrypted keystore (asks for the private key once, then a password; the key never sits in a file or your shell history):

```bash
cast wallet import deployer --interactive
```

2. Practice on Base Sepolia (testnet, free test ETH from a faucet):

```bash
forge script script/Deploy.s.sol --rpc-url base_sepolia --account deployer --broadcast
```

3. Deploy for real on Base mainnet (about 2.2M gas, usually well under $1):

```bash
forge script script/Deploy.s.sol --rpc-url base --account deployer --broadcast
```

4. Check it from the chain:

```bash
cast call <CONTRACT_ADDRESS> "tokenURI(uint256)(string)" 1 --rpc-url base
```

Then open the contract on OpenSea (Base) and your avatar shows up as token #1.
