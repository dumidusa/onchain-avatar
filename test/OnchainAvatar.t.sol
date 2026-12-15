// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {OnchainAvatar} from "../src/OnchainAvatar.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IERC721Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";

contract OnchainAvatarTest is Test {
    OnchainAvatar avatar;
    address owner = makeAddr("owner");
    address stranger = makeAddr("stranger");

    function setUp() public {
        avatar = new OnchainAvatar(owner);
    }

    function test_OwnerCanMintTokenOne() public {
        vm.prank(owner);
        uint256 id = avatar.mint(owner);
        assertEq(id, 1);
        assertEq(avatar.ownerOf(1), owner);
        assertEq(avatar.totalSupply(), 1);
    }

    function test_StrangerCannotMint() public {
        vm.prank(stranger);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, stranger));
        avatar.mint(stranger);
    }

    function test_CannotMintTwice() public {
        vm.startPrank(owner);
        avatar.mint(owner);
        vm.expectRevert(OnchainAvatar.MaxSupplyReached.selector);
        avatar.mint(owner);
        vm.stopPrank();
    }

    function test_TokenURIIsOnchainJson() public {
        vm.prank(owner);
        avatar.mint(owner);
        string memory uri = avatar.tokenURI(1);
        assertTrue(_startsWith(uri, "data:application/json;base64,"));
    }

    function test_TokenURIRevertsForMissingToken() public {
        vm.expectRevert(abi.encodeWithSelector(IERC721Errors.ERC721NonexistentToken.selector, 1));
        avatar.tokenURI(1);
    }

    function test_SvgIsValidLooking() public view {
        string memory s = avatar.svg();
        assertTrue(_startsWith(s, "<svg"));
        assertLt(bytes(s).length, 2000); // stays small = cheap to deploy
    }

    function _startsWith(string memory s, string memory prefix) internal pure returns (bool) {
        bytes memory a = bytes(s);
        bytes memory b = bytes(prefix);
        if (a.length < b.length) return false;
        for (uint256 i; i < b.length; i++) if (a[i] != b[i]) return false;
        return true;
    }
}
