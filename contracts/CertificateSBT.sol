// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";

/// @title CertificateSBT - Non-transferable certificate NFT (simple)
contract CertificateSBT is ERC721URIStorage, Ownable {
    uint256 public nextTokenId;

    mapping(uint256 => bytes32) public fileHash;

    event CertificateMinted(uint256 indexed tokenId, address indexed owner, bytes32 fileHash, string tokenURI);

    constructor() ERC721("BlockchainCertificate", "BCERT") Ownable(msg.sender) {}

    /// @notice Mint a certificate (non-transferable)
    function mintCertificate(address _owner, bytes32 _fileHash, string memory _tokenURI) external onlyOwner {
        uint256 tokenId = nextTokenId++;
        _safeMint(_owner, tokenId);
        _setTokenURI(tokenId, _tokenURI);
        fileHash[tokenId] = _fileHash;

        emit CertificateMinted(tokenId, _owner, _fileHash, _tokenURI);
    }

    function verifyHash(uint256 tokenId, bytes32 _fileHash) external view returns(bool){
        return fileHash[tokenId] == _fileHash;
    }

    // -------- Soulbound: block transfers & approvals --------
    function approve(address, uint256) public pure override(ERC721, IERC721) { revert("SBT: non-transferable"); }
    function setApprovalForAll(address, bool) public pure override(ERC721, IERC721) { revert("SBT: non-transferable"); }
    function transferFrom(address, address, uint256) public pure override(ERC721, IERC721) { revert("SBT: non-transferable"); }
    function safeTransferFrom(address, address, uint256, bytes memory) public pure override(ERC721, IERC721) { revert("SBT: non-transferable"); }

    // -------- housekeeping --------
    function _update(address to, uint256 tokenId, address auth) internal override(ERC721) returns (address) {
        address from = _ownerOf(tokenId);
        if(to != address(0) && from != address(0)){
            revert("SBT: non-transferable");
        }

        address previousOwner = super._update(to, tokenId, auth);
        if(to == address(0)){
            delete fileHash[tokenId];
        }
        return previousOwner;
    }


    function supportsInterface(bytes4 interfaceId) public view override(ERC721URIStorage) returns (bool) {
        return interfaceId == type(IERC721).interfaceId || super.supportsInterface(interfaceId);
    }
}

