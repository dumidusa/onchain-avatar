// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";

/// @title OnchainAvatar
/// @notice A 1-of-1 pixel-art avatar NFT. The image itself (a 24x24 SVG) is
///         stored inside this contract, so it needs no server or IPFS to survive.
contract OnchainAvatar is ERC721, Ownable {
    /// Only one token will ever exist: this is a personal 1-of-1 avatar.
    uint256 public constant MAX_SUPPLY = 1;

    /// Number of tokens minted so far (0 or 1).
    uint256 public totalSupply;

    /// The artwork. A `constant` is baked into the contract bytecode at deploy
    /// time, which is cheaper than writing it to storage slots.
    string private constant SVG =
        "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' shape-rendering='crispEdges'><rect width='24' height='24' fill='#6e8796'/><path fill='#0f0f0f' d='M8 3h1v1h-1zM11 3h1v1h-1zM7 4h6v1h-6zM14 4h1v1h-1zM6 5h10v1h-10zM5 6h12v1h-12zM4 7h14v1h-14zM4 8h3v1h-3zM16 8h2v1h-2zM5 9h2v1h-2zM17 9h1v1h-1zM5 10h2v1h-2z'/><path fill='#ae805c' d='M7 8h9v1h-9zM7 9h10v1h-10zM7 10h10v1h-10zM6 11h11v1h-11zM6 12h1v1h-1zM6 13h2v1h-2zM12 13h1v1h-1zM7 14h2v1h-2zM11 14h3v1h-3zM16 14h1v1h-1zM7 15h10v1h-10zM6 16h8v1h-8zM15 16h2v1h-2zM7 17h10v1h-10zM7 18h4v1h-4zM15 18h2v1h-2zM7 19h10v1h-10zM7 20h9v1h-9zM8 21h2v1h-2zM8 22h3v1h-3zM8 23h3v1h-3z'/><path fill='#000000' d='M17 10h1v1h-1zM5 11h1v1h-1zM17 11h1v1h-1zM5 12h1v1h-1zM7 12h12v1h-12zM5 13h1v1h-1zM8 13h4v1h-4zM13 13h5v1h-5zM5 14h1v1h-1zM9 14h2v1h-2zM14 14h2v1h-2zM17 14h1v1h-1zM5 15h1v1h-1zM17 15h1v1h-1zM5 16h1v1h-1zM14 16h1v1h-1zM17 16h1v1h-1zM6 17h1v1h-1zM17 17h1v1h-1zM6 18h1v1h-1zM17 18h1v1h-1zM6 19h1v1h-1zM17 19h1v1h-1zM6 20h1v1h-1zM16 20h1v1h-1zM7 21h1v1h-1zM10 21h6v1h-6zM7 22h1v1h-1zM11 22h1v1h-1zM7 23h1v1h-1zM11 23h1v1h-1z'/><path fill='#8c6446' d='M6 14h1v1h-1zM6 15h1v1h-1z'/><path fill='#6e1e1e' d='M11 18h4v1h-4z'/></svg>";

    error MaxSupplyReached();

    constructor(address initialOwner) ERC721("Onchain Avatar", "AVTR") Ownable(initialOwner) {}

    /// @notice Mint the avatar. Only the contract owner can call this, and only once.
    function mint(address to) external onlyOwner returns (uint256 tokenId) {
        if (totalSupply >= MAX_SUPPLY) revert MaxSupplyReached();
        tokenId = ++totalSupply; // first token is #1
        _safeMint(to, tokenId);
    }

    /// @notice The raw SVG, handy for checking the art straight from the chain.
    function svg() external pure returns (string memory) {
        return SVG;
    }

    /// @notice Metadata that wallets and marketplaces read.
    /// Returns: data:application/json;base64,<JSON>, and the JSON's "image" is
    /// itself data:image/svg+xml;base64,<SVG>. Everything is generated on-chain.
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId); // reverts for tokens that don't exist

        string memory image = string.concat("data:image/svg+xml;base64,", Base64.encode(bytes(SVG)));

        string memory json = string.concat(
            '{"name":"Onchain Avatar #',
            Strings.toString(tokenId),
            '","description":"A 24x24 pixel-art avatar stored fully on-chain.",',
            '"image":"',
            image,
            '","attributes":[',
            '{"trait_type":"Hair","value":"Messy Black"},',
            '{"trait_type":"Eyes","value":"Shades"},',
            '{"trait_type":"Background","value":"Blue Gray"}',
            "]}"
        );

        return string.concat("data:application/json;base64,", Base64.encode(bytes(json)));
    }
}
