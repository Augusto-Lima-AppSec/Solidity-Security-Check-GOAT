// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title VulnerableVault - A vault with multiple intentional security issues
/// @notice DO NOT USE IN PRODUCTION - Educational purposes only
contract VulnerableVault {
    mapping(address => uint256) public balances;
    address public Owner; // Solhint: naming-convention (should be lowercase)
    uint256 public total_deposited; // Solhint: naming-convention
    uint256 public withdrawalDeadline;

    // Aderyn: missing event for state changes
    // Solhint: no events emitted

    constructor() {
        Owner = msg.sender; // Slither: should be immutable
    }

    /// @notice Deposit ETH into the vault
    function deposit() public payable {
        require(msg.value > 0);
        balances[msg.sender] += msg.value;
        total_deposited += msg.value;
    }

    /// @notice Withdraw ETH - VULNERABLE TO REENTRANCY
    /// @dev State update happens AFTER external call
    function withdraw(uint256 _amount) public {
        require(balances[msg.sender] >= _amount, "Insufficient balance");

        // VULNERABILITY: Reentrancy - external call before state update
        // Slither: reentrancy-eth (P0)
        (bool success, ) = msg.sender.call{value: _amount}("");
        require(success, "Transfer failed");

        // State update AFTER external call = reentrancy
        balances[msg.sender] -= _amount;
        total_deposited -= _amount;
    }

    /// @notice Emergency withdraw all funds to any address
    /// @dev No access control = anyone can drain
    function emergencyWithdraw(address _to) public {
        // VULNERABILITY: No access control
        // Slither: arbitrary-send-eth (P0)
        // Aderyn: centralization-risk / unprotected function
        uint256 amount = address(this).balance;
        payable(_to).transfer(amount);
    }

    /// @notice Set a new owner
    function setOwner(address _newOwner) public {
        // VULNERABILITY: No zero-address check
        // Slither: missing-zero-check (P2)
        // No access control either
        Owner = _newOwner;
    }

    /// @notice Check if withdrawal period is active
    function isWithdrawalActive() public view returns (bool) {
        // VULNERABILITY: Timestamp dependence
        // Slither: timestamp (P2)
        // Solhint: not-rely-on-time
        return block.timestamp >= withdrawalDeadline;
    }

    /// @notice Send ETH using low-level call without checking return
    function unsafeSend(address _to, uint256 _amount) public {
        // VULNERABILITY: Unchecked low-level call
        // Slither: unchecked-lowlevel (P1), low-level-calls (P1)
        _to.call{value: _amount}("");
    }

    // Contract can receive ETH
    receive() external payable {}
}
