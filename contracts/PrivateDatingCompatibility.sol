// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {FHE, euint8, ebool, externalEuint8} from "@fhevm/solidity/lib/FHE.sol";
import {SepoliaConfig} from "@fhevm/solidity/config/ZamaConfig.sol";

/// @title PrivateDatingCompatibility
/// @notice Private compatibility check for dating: users register encrypted attributes;
///         contract computes encrypted "match / no match" without revealing profiles.
/// @dev Uses only supported FHE operations: fromExternal, eq, select, add, ge, allow, allowThis, makePubliclyDecryptable, toBytes32.
contract PrivateDatingCompatibility is ZamaEthereumConfig {
    address public owner;

    // Fixed number of attributes per profile to simplify external type handling
    uint8 public constant ATTR_COUNT = 6;

    struct Profile {
        euint8[ATTR_COUNT] attrs;
        bool exists;
    }

    // user => profile
    mapping(address => Profile) private _profiles;

    // requester => target => encrypted match result (ebool)
    mapping(address => mapping(address => ebool)) private _matches;
    mapping(address => mapping(address => bool)) private _hasMatch;

    // encrypted threshold for minimum matching attributes
    euint8 private _minMatchesEncrypted;
    bool public thresholdSet;

    event ProfileRegistered(address indexed user);
    event CompatibilityChecked(address indexed requester, address indexed target);
    event MatchPublished(address indexed requester, address indexed target);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
        thresholdSet = false;

        // default encrypted threshold = 0 (must be set for real checks)
        _minMatchesEncrypted = FHE.asEuint8(0);
        FHE.allowThis(_minMatchesEncrypted);
        FHE.allow(_minMatchesEncrypted, owner);
    }

    /// @notice Register encrypted profile attributes
    /// @param externalAttrs array of external encrypted euint8 handles (length = ATTR_COUNT)
    /// @param attestation bytes attestation/proof for external handles (coprocessor attestation)
    function registerProfile(
        externalEuint8[ATTR_COUNT] calldata externalAttrs,
        bytes calldata attestation
    ) external {
        require(!_profiles[msg.sender].exists, "profile exists");

        euint8[ATTR_COUNT] memory internalAttrs;
        for (uint8 i = 0; i < ATTR_COUNT; i++) {
            internalAttrs[i] = FHE.fromExternal(externalAttrs[i], attestation);
            // grant contract and user permissions for each stored attribute handle
            FHE.allowThis(internalAttrs[i]);
            FHE.allow(internalAttrs[i], msg.sender);
        }

        _profiles[msg.sender] = Profile({attrs: internalAttrs, exists: true});
        emit ProfileRegistered(msg.sender);
    }

    /// @notice Owner sets encrypted minimum matches threshold (external input)
    /// @param externalMinMatches external encrypted euint8 handle representing minimum matching attributes
    /// @param attestation attestation for the external handle
    function setEncryptedMinMatches(externalEuint8 externalMinMatches, bytes calldata attestation) external onlyOwner {
        euint8 t = FHE.fromExternal(externalMinMatches, attestation);
        _minMatchesEncrypted = t;
        thresholdSet = true;

        FHE.allowThis(_minMatchesEncrypted);
        FHE.allow(_minMatchesEncrypted, owner);
    }

    /// @notice Check compatibility between msg.sender and target (both must have registered profiles)
    /// @dev The resulting encrypted boolean is stored for (msg.sender, target). It can be made decryptable by owner or granted to addresses.
    function checkCompatibility(address target) external {
        require(_profiles[msg.sender].exists, "requester profile missing");
        require(_profiles[target].exists, "target profile missing");
        require(thresholdSet, "threshold not set");

        // sum of per-attribute matches as encrypted euint8
        euint8 matchesCount = FHE.asEuint8(0);

        for (uint8 i = 0; i < ATTR_COUNT; i++) {
            // ebool: equal?
            ebool eq = FHE.eq(_profiles[msg.sender].attrs[i], _profiles[target].attrs[i]);

            // convert ebool -> euint8 (1 if equal, 0 otherwise) using FHE.select
            euint8 one = FHE.asEuint8(1);
            euint8 zero = FHE.asEuint8(0);
            euint8 addend = FHE.select(eq, one, zero);

            // add to total (use scalar add when possible)
            matchesCount = FHE.add(matchesCount, addend);
        }

        // Compare matchesCount >= minMatchesEncrypted -> ebool result
        ebool meets = FHE.ge(matchesCount, _minMatchesEncrypted);

        // Store result
        _matches[msg.sender][target] = meets;
        _hasMatch[msg.sender][target] = true;

        // Grant permissions: owner and both users
        FHE.allow(meets, owner);
        FHE.allow(meets, msg.sender);
        FHE.allow(meets, target);
        FHE.allowThis(meets);

        emit CompatibilityChecked(msg.sender, target);
    }

    /// @notice Get encrypted match handle for (caller -> target)
    function getMatchHandle(address target) external view returns (bytes32) {
        require(_hasMatch[msg.sender][target], "no match result");
        return FHE.toBytes32(_matches[msg.sender][target]);
    }

    /// @notice Owner can make a (requester,target) match publicly decryptable
    function publishMatch(address requester, address target) external onlyOwner {
        require(_hasMatch[requester][target], "no match");
        FHE.makePubliclyDecryptable(_matches[requester][target]);
        emit MatchPublished(requester, target);
    }

    /// @notice Owner can grant decryption access to a third party for a given match result
    function grantMatchAccess(address requester, address target, address to) external onlyOwner {
        require(_hasMatch[requester][target], "no match");
        require(to != address(0), "invalid address");
        FHE.allow(_matches[requester][target], to);
    }

    /// -----------------------
    /// DEV / TEST helpers (remove in production)
    /// -----------------------
    /// @notice TEST ONLY: set plaintext minimum matches (for local dev)
    function setMinMatchesPlain(uint8 plainMin) external onlyOwner {
        require(plainMin <= ATTR_COUNT, "invalid");
        _minMatchesEncrypted = FHE.asEuint8(plainMin);
        thresholdSet = true;
        FHE.allowThis(_minMatchesEncrypted);
        FHE.allow(_minMatchesEncrypted, owner);
    }

    /// @notice Check if user registered
    function isRegistered(address user) external view returns (bool) {
        return _profiles[user].exists;
    }

    /// @notice For debugging: owner can read stored profile handles (bytes32) - BE CAREFUL (owner-only)
    function getProfileHandle(address user, uint8 idx) external view onlyOwner returns (bytes32) {
        require(_profiles[user].exists, "no profile");
        require(idx < ATTR_COUNT, "idx OOB");
        return FHE.toBytes32(_profiles[user].attrs[idx]);
    }
}
