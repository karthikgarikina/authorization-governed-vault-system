// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IAuthorizationManager {
    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        uint256 chainId,
        uint256 nonce,
        bytes calldata signature
    ) external returns (bool);
}

contract SecureVault {
    /// @dev Authorization manager contract
    IAuthorizationManager public immutable authorizationManager;

    /// @dev emitted when ETH is deposited
    event Deposit(address indexed from, uint256 amount);

    /// @dev emitted when ETH is withdrawn
    event Withdrawal(address indexed to, uint256 amount);

    constructor(address _authorizationManager) {
        require(_authorizationManager != address(0), "Invalid auth manager");
        authorizationManager = IAuthorizationManager(_authorizationManager);
    }

    /// @notice Accept ETH deposits
    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    /**
     * @notice Withdraw ETH with valid authorization
     */
    function withdraw(
        address recipient,
        uint256 amount,
        uint256 nonce,
        bytes calldata signature
    ) external {
        require(address(this).balance >= amount, "Insufficient vault balance");

        // Ask AuthorizationManager to validate permission
        bool authorized = authorizationManager.verifyAuthorization(
            address(this),
            recipient,
            amount,
            block.chainid,
            nonce,
            signature
        );

        require(authorized, "Authorization failed");

        // Transfer ETH AFTER authorization succeeds
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "ETH transfer failed");

        emit Withdrawal(recipient, amount);
    }
}
