// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title WeakLottery - A lottery with multiple logic and security flaws
/// @notice DO NOT USE IN PRODUCTION
contract WeakLottery {
    address[] public players;
    address public lastWinner;
    uint256 public ticketPrice;
    uint256 public Round_Number; // Solhint: naming-convention
    uint256 public maxPlayers;
    bool public isActive;

    event WinnerSelected(address winner, uint256 prize);

    constructor(uint256 _price) {
        ticketPrice = _price;
        maxPlayers = 10;
        Round_Number = 1;
        isActive = true;
    }

    /// @notice Buy a lottery ticket
    function buyTicket() external payable {
        require(isActive);
        require(msg.value == ticketPrice);

        // Slither: tautology (uint >= 0 is always true)
        require(msg.value >= 0, "Invalid amount");

        players.push(msg.sender);
    }

    /// @notice Draw winner using block data - INSECURE RANDOMNESS
    function drawWinner() external {
        require(players.length >= 3, "Need at least 3 players");

        // VULNERABILITY: Predictable randomness via timestamp
        // Slither: timestamp, weak-prng
        uint256 index = uint256(
            keccak256(abi.encodePacked(block.timestamp, block.prevrandao, players.length))
        ) % players.length;

        address winner = players[index];

        // Slither: write-after-write (lastWinner written twice)
        lastWinner = address(0);
        lastWinner = winner;

        // VULNERABILITY: External call in loop context
        // Slither: arbitrary-send-eth
        uint256 prize = address(this).balance;
        (bool ok, ) = winner.call{value: prize}("");
        require(ok, "Transfer failed");

        emit WinnerSelected(winner, prize);

        // Reset
        delete players;
        Round_Number++;
    }

    /// @notice Refund all players - VULNERABLE TO DOS
    function refundAll() external {
        // VULNERABILITY: External calls in loop
        // Slither: calls-loop (P2)
        // If one player reverts, ALL refunds fail
        for (uint256 i = 0; i < players.length; i++) {
            uint256 refund = ticketPrice;
            (bool ok, ) = players[i].call{value: refund}("");
            require(ok, "Refund failed");
        }
        delete players;
    }

    /// @notice Change ticket price
    function setTicketPrice(uint256 _newPrice) external {
        // No access control, no event
        ticketPrice = _newPrice;
    }

    /// @notice Deactivate lottery
    function deactivate() external {
        // No access control
        isActive = false;
    }

    /// @notice Contract accepts ETH but has no general withdraw
    // Slither: locked-ether (only lottery winner can extract)
    receive() external payable {}
}
