// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaTokenBridge — bridge tokens between root chain and child chain.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

interface IERC20Minimal {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

interface IExitGame {
    function getExit(uint256 exitId) external view returns (
        address requester, bytes32 outputId, uint256 amount, uint256 bond,
        uint256 startedAt, uint256 challengeDeadline, uint8 status,
        address challenger, string memory challengeReason
    );
}

/// @title XgoPlasmaTokenBridge
/// @notice Lock tokens on the root chain to move them to the child chain
/// (the child chain mints / credits them there, off-chain in this design),
/// and release locked tokens back when a child-chain exit is presented.
/// This contract only handles the root-chain lock and release; the
/// child-chain side is the operator's job and is not claimed here.
contract XgoPlasmaTokenBridge {
    address public owner;
    address public operator; // authorised to confirm child-chain releases
    address public exitGame; // XgoPlasmaExitGame (optional): releases can require a finalised exit

    struct LockedDeposit {
        address token; // address(0) = native ETH
        address depositor;
        uint256 amount;
        uint256 lockedAt;
        bool released;
    }

    LockedDeposit[] public deposits;
    mapping(address => uint256) public lockedByToken;

    event TokensLocked(uint256 indexed depositId, address indexed token, address indexed depositor, uint256 amount);
    event TokensReleased(uint256 indexed depositId, address indexed token, address indexed recipient, uint256 amount);
    event OperatorSet(address indexed operator);
    event ExitGameSet(address indexed exitGame);

    error NotOwner();
    error NotOperator();
    error ZeroAmount();
    error AlreadyReleased();
    error TransferFailed();
    error ExitNotFinalised();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlyOperator() {
        if (msg.sender != operator) revert NotOperator();
        _;
    }

    constructor(address _operator) {
        owner = msg.sender;
        operator = _operator;
    }

    function setOperator(address _operator) external onlyOwner {
        operator = _operator;
        emit OperatorSet(_operator);
    }

    function setExitGame(address _exitGame) external onlyOwner {
        exitGame = _exitGame;
        emit ExitGameSet(_exitGame);
    }

    /// @notice Lock native ETH to move it to the child chain.
    function lockEth() external payable returns (uint256 depositId) {
        if (msg.value == 0) revert ZeroAmount();
        depositId = deposits.length;
        deposits.push(LockedDeposit({
            token: address(0),
            depositor: msg.sender,
            amount: msg.value,
            lockedAt: block.timestamp,
            released: false
        }));
        lockedByToken[address(0)] += msg.value;
        emit TokensLocked(depositId, address(0), msg.sender, msg.value);
    }

    /// @notice Lock ERC20 tokens to move them to the child chain.
    /// Caller must approve this contract first.
    function lockToken(address token, uint256 amount) external returns (uint256 depositId) {
        if (amount == 0) revert ZeroAmount();
        bool ok = IERC20Minimal(token).transferFrom(msg.sender, address(this), amount);
        if (!ok) revert TransferFailed();
        depositId = deposits.length;
        deposits.push(LockedDeposit({
            token: token,
            depositor: msg.sender,
            amount: amount,
            lockedAt: block.timestamp,
            released: false
        }));
        lockedByToken[token] += amount;
        emit TokensLocked(depositId, token, msg.sender, amount);
    }

    /// @notice Release locked tokens back to `recipient` when the operator
    /// confirms the child-chain exit. One release per deposit.
    function releaseTokens(uint256 depositId, address recipient) external onlyOperator {
        LockedDeposit storage d = deposits[depositId];
        if (d.released) revert AlreadyReleased();
        d.released = true;
        lockedByToken[d.token] -= d.amount;
        if (d.token == address(0)) {
            (bool ok, ) = recipient.call{value: d.amount}("");
            if (!ok) revert TransferFailed();
        } else {
            bool ok = IERC20Minimal(d.token).transfer(recipient, d.amount);
            if (!ok) revert TransferFailed();
        }
        emit TokensReleased(depositId, d.token, recipient, d.amount);
    }

    /// @notice Release locked tokens only when the linked exit game shows
    /// the exit as Finalised (status 3). When no exit game is set this
    /// function reverts — use releaseTokens() for operator-confirmed release.
    function releaseForFinalisedExit(uint256 depositId, uint256 exitId, address recipient) external onlyOperator {
        if (exitGame == address(0)) revert ExitNotFinalised();
        (, , , , , , uint8 status, , ) = IExitGame(exitGame).getExit(exitId);
        if (status != 3) revert ExitNotFinalised(); // 3 = Finalised in XgoPlasmaExitGame
        this.releaseTokens(depositId, recipient);
    }


    function depositCount() external view returns (uint256) {
        return deposits.length;
    }

    function getDeposit(uint256 depositId) external view returns (address, address, uint256, uint256, bool) {
        LockedDeposit storage d = deposits[depositId];
        return (d.token, d.depositor, d.amount, d.lockedAt, d.released);
    }
}
