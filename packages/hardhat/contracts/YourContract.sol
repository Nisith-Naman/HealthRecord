// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

contract HealthRecordNFT is ERC721, AccessControl {
    using Counters for Counters.Counter;
    Counters.Counter private _tokenIds;

    bytes32 public constant DOCTOR_ROLE = keccak256("DOCTOR_ROLE");
    bytes32 public constant HOSPITAL_ROLE = keccak256("HOSPITAL_ROLE");

    struct RecordEntry {
        string cid;
        uint256 timestamp;
        address addedBy;
        string note;
    }

    mapping(uint256 => RecordEntry[]) private _recordHistory;
    mapping(uint256 => mapping(address => uint256)) public accessExpiry;

    event PatientRegistered(uint256 indexed tokenId, address indexed patient, string initialCid);
    event RecordAdded(uint256 indexed tokenId, address indexed by, string cid, string note);
    event AccessGranted(uint256 indexed tokenId, address indexed viewer, uint256 expiry);
    event AccessRevoked(uint256 indexed tokenId, address indexed viewer);

    constructor() ERC721("HealthRecordNFT", "HRNFT") {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
    }

    function registerPatient(address patient, string memory initialCid)
        external
        onlyRole(HOSPITAL_ROLE)
        returns (uint256)
    {
        _tokenIds.increment();
        uint256 newId = _tokenIds.current();
        _safeMint(patient, newId);

        if (bytes(initialCid).length > 0) {
            _recordHistory[newId].push(
                RecordEntry({
                    cid: initialCid,
                    timestamp: block.timestamp,
                    addedBy: msg.sender,
                    note: "initial"
                })
            );
        }

        emit PatientRegistered(newId, patient, initialCid);
        return newId;
    }

    function addRecord(uint256 tokenId, string memory cid, string memory note) external {
        require(_ownerOf(tokenId) != address(0), "Token does not exist");

        if (hasRole(DOCTOR_ROLE, msg.sender)) {
            require(_hasAccess(tokenId, msg.sender), "Doctor has no access");
        } else if (!hasRole(HOSPITAL_ROLE, msg.sender)) {
            revert("Only doctor or hospital can add record");
        }

        _recordHistory[tokenId].push(
            RecordEntry({
                cid: cid,
                timestamp: block.timestamp,
                addedBy: msg.sender,
                note: note
            })
        );

        emit RecordAdded(tokenId, msg.sender, cid, note);
    }

    function grantAccess(uint256 tokenId, address viewer, uint256 expiryTimestamp) external {
        require(_ownerOf(tokenId) != address(0), "Token does not exist");
        require(ownerOf(tokenId) == msg.sender, "Only patient can grant access");

        accessExpiry[tokenId][viewer] =
            expiryTimestamp == 0 ? type(uint256).max : expiryTimestamp;

        emit AccessGranted(tokenId, viewer, expiryTimestamp);
    }

    function revokeAccess(uint256 tokenId, address viewer) external {
        require(_ownerOf(tokenId) != address(0), "Token does not exist");
        require(ownerOf(tokenId) == msg.sender, "Only patient can revoke access");

        accessExpiry[tokenId][viewer] = 1;
        emit AccessRevoked(tokenId, viewer);
    }

    function viewRecordHistory(uint256 tokenId) external view returns (RecordEntry[] memory) {
        require(_ownerOf(tokenId) != address(0), "Token does not exist");
        require(ownerOf(tokenId) == msg.sender || _hasAccess(tokenId, msg.sender), "No access");
        return _recordHistory[tokenId];
    }

    function _hasAccess(uint256 tokenId, address viewer) internal view returns (bool) {
        uint256 expiry = accessExpiry[tokenId][viewer];
        return expiry > block.timestamp;
    }

    function grantDoctorRole(address account) external onlyRole(DEFAULT_ADMIN_ROLE) {
        _grantRole(DOCTOR_ROLE, account);
    }

    function grantHospitalRole(address account) external onlyRole(DEFAULT_ADMIN_ROLE) {
        _grantRole(HOSPITAL_ROLE, account);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
