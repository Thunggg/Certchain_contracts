// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IERC165} from "@openzeppelin/contracts/utils/introspection/IERC165.sol";
import {IERC4907} from "./interfaces/IERC4907.sol";

contract CreativeAsset4907 is ERC721URIStorage, Ownable, IERC4907 {
    uint256 public nextTokenId;

    struct UserInfo {
        address user;
        uint64 expires;
    }

    mapping(uint256 => UserInfo) private _users;
    mapping(uint256 => bytes32) public fileHashes;

    event AssetMinted(uint256 indexed tokenId, address indexed owner, bytes32 fileHash, string tokenURI);

    constructor() ERC721("CreativeAsset4907", "CA4907") Ownable(msg.sender) {}

    function mintAsset(address owner, string calldata tokenURI_, bytes32 hash_) external onlyOwner {
        uint256 tokenId = nextTokenId++;
        _safeMint(owner, tokenId);
        _setTokenURI(tokenId, tokenURI_);
        fileHashes[tokenId] = hash_;

        emit AssetMinted(tokenId, owner, hash_, tokenURI_);
    }

    function verifyHash(uint256 tokenId, bytes32 input) external view returns(bool){
        return fileHashes[tokenId] == input;
    }

    // -------- ERC-4907 minimal --------
    function setUser(uint256 tokenId, address user, uint64 expires) external override {
        require(ownerOf(tokenId) == _msgSender(), "ERC4907: not owner");
        require(expires > block.timestamp, "ERC4907: expires must be future");

        _users[tokenId] = UserInfo({user: user, expires: expires});

        emit UpdateUser(tokenId, user, expires);
    }

    function userOf(uint256 tokenId) public view override returns(address){
        uint256 expires = _users[tokenId].expires;
        if (expires < block.timestamp) {
            return address(0);
        }
        return _users[tokenId].user;
    }

    function userExpires(uint256 tokenId) public view override returns(uint256){
        return _users[tokenId].expires;
    }

    // -------- housekeeping --------
    function _update(address to, uint256 tokenId, address auth) internal override(ERC721) returns (address) {
        // Nếu burn thì dọn luôn dữ liệu khác
        if (to == address(0)){
            delete _users[tokenId];
            delete fileHashes[tokenId];
        }

        address previousOwner = super._update(to, tokenId, auth);

        // Xóa user nếu token bị chuyển (chủ sở hữu thay đổi)
        if (to != address(0) && previousOwner != address(0)) {
            delete _users[tokenId];
        }

        return previousOwner;
    }

    function supportsInterface(bytes4 interfaceId) public view override(ERC721URIStorage, IERC165) returns (bool) {
        return interfaceId == type(IERC4907).interfaceId || super.supportsInterface(interfaceId);
    }
}


