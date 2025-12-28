// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract AuthorizationManager {
    using ECDSA for bytes32;

    // Address allowed to sign withdrawal authorizations
    address public immutable authorizedSigner;

    // Tracks used authorizations to prevent replay
    mapping(bytes32 => bool) private usedAuthorizations;

    // Event emitted when authorization is consumed
    event AuthorizationConsumed(bytes32 indexed authorizationHash);

    constructor(address _authorizedSigner) {
        require(_authorizedSigner != address(0), "Invalid signer");
        authorizedSigner = _authorizedSigner;
    }

    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        uint256 chainId,
        uint256 nonce,
        bytes calldata signature
    ) external returns (bool) {
        // Create deterministic authorization hash
        bytes32 authHash = keccak256(
            abi.encode(
                vault,
                recipient,
                amount,
                chainId,
                nonce
            )
        );

        // Prevent replay
        require(!usedAuthorizations[authHash], "Authorization already used");

        // Convert to Ethereum signed message hash
        bytes32 ethSignedHash =
            MessageHashUtils.toEthSignedMessageHash(authHash);

        // Recover signer
        address recoveredSigner =
            ECDSA.recover(ethSignedHash, signature);

        require(recoveredSigner == authorizedSigner, "Invalid authorization");

        // Mark authorization as used BEFORE returning
        usedAuthorizations[authHash] = true;

        emit AuthorizationConsumed(authHash);

        return true;
    }

    function isAuthorizationUsed(bytes32 authHash)
        external
        view
        returns (bool)
    {
        return usedAuthorizations[authHash];
    }
}
