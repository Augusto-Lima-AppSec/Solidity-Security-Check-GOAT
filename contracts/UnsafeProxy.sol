// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title UnsafeProxy - Proxy with controlled delegatecall
/// @notice DO NOT USE IN PRODUCTION
contract UnsafeProxy {
    address public implementation;
    address public owner;

    constructor(address _impl) {
        implementation = _impl;
        owner = msg.sender;
    }

    /// @notice Upgrade to new implementation - NO ACCESS CONTROL
    function upgrade(address _newImpl) external {
        // VULNERABILITY: Anyone can upgrade
        // Slither: missing-zero-check
        // Aderyn: unprotected upgrade function
        implementation = _newImpl;
    }

    /// @notice Forward calls via delegatecall
    /// @dev This is dangerous - target is changeable
    fallback() external payable {
        address impl = implementation;
        // VULNERABILITY: Controlled delegatecall
        // Slither: controlled-delegatecall (P0)
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }

    /// @notice Destroy the proxy - CRITICAL
    function destroy() external {
        // VULNERABILITY: No access control on selfdestruct
        // Slither: suicidal (P0)
        selfdestruct(payable(msg.sender));
    }

    receive() external payable {}
}

/// @title VaultLogic - Implementation contract
contract VaultLogic {
    uint256 public value;

    function setValue(uint256 _val) external {
        value = _val;
    }

    function getValue() external view returns (uint256) {
        return value;
    }
}
