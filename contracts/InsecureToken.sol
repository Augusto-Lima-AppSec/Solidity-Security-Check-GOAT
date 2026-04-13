// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title InsecureToken - Token handler with transfer vulnerabilities
/// @notice DO NOT USE IN PRODUCTION
contract InsecureToken {
    address public admin;
    address public feeCollector;
    uint256 public feePercent = 3; // Slither: constable-states or immutable-states
    bool public paused = false;

    mapping(address => uint256) public deposits;

    constructor(address _feeCollector) {
        admin = msg.sender; // Slither: immutable-states
        feeCollector = _feeCollector; // Slither: missing-zero-check
    }

    /// @notice Deposit ERC20 tokens
    function depositToken(IERC20 _token, uint256 _amount) external {
        // VULNERABILITY: Return value of transferFrom not checked
        // Slither: unchecked-transfer (P1)
        _token.transferFrom(msg.sender, address(this), _amount);
        deposits[msg.sender] += _amount;
    }

    /// @notice Withdraw ERC20 tokens
    function withdrawToken(IERC20 _token, uint256 _amount) external {
        require(deposits[msg.sender] >= _amount, "Not enough deposited");
        deposits[msg.sender] -= _amount;

        // VULNERABILITY: Return value of transfer not checked
        // Slither: unchecked-transfer (P1)
        _token.transfer(msg.sender, _amount);
    }

    /// @notice Collect fees - sends to feeCollector
    function collectFees(IERC20 _token) external {
        uint256 bal = _token.balanceOf(address(this));
        uint256 fee = bal * feePercent / 100;

        // VULNERABILITY: unchecked transfer
        _token.transfer(feeCollector, fee);
    }

    /// @notice Pause the contract
    function setPaused(bool _paused) external {
        // VULNERABILITY: No access control - anyone can pause
        // Aderyn: centralization-risk / missing access control
        // No event emitted
        paused = _paused;
    }

    /// @notice Change fee collector
    function setFeeCollector(address _newCollector) external {
        // VULNERABILITY: No zero check, no access control, no event
        // Slither: missing-zero-check
        feeCollector = _newCollector;
    }

    /// @notice Redundant comparison
    function isValidAmount(uint256 _amount) public pure returns (bool) {
        // Slither: boolean-equal
        return (_amount > 0) == true;
    }

    /// @notice Unused internal function
    function _calculateFee(uint256 _amount) internal pure returns (uint256) {
        // Slither: dead-code
        return _amount * 3 / 100;
    }
}
