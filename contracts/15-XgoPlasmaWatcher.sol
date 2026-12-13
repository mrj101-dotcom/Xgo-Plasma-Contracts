// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaWatcher — watchtower: watchers monitor exits and flag bad ones.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

interface IExitGameChallenge {
    function challengeExit(uint256 exitId, string calldata reason) external;
}

/// @title XgoPlasmaWatcher
/// @notice A watchtower registry. Watchers sign up (with a small bond),
/// watch exits on behalf of users, and flag exits they believe are
/// invalid. A flagged exit is recorded on-chain so the exit game or
/// challenge contract can act on it. Watchers can be removed by the owner.
contract XgoPlasmaWatcher {
    address public owner;
    address public exitGame; // XgoPlasmaExitGame (optional): flags can also open an on-chain challenge
    uint256 public watcherBond = 0.01 ether;

    struct Watcher {
        bool active;
        uint256 bond;
        uint256 flagsRaised;
        uint256 registeredAt;
    }

    struct Flag {
        uint256 exitId;
        address watcher;
        string reason;
        uint256 raisedAt;
        bool resolved;
        bool upheld;
    }

    mapping(address => Watcher) public watchers;
    address[] public watcherList;
    mapping(uint256 => Flag) public flags;
    uint256 public nextFlagId;

    event WatcherRegistered(address indexed watcher, uint256 bond);
    event WatcherRemoved(address indexed watcher);
    event ExitGameSet(address indexed exitGame);
    event ExitFlagged(uint256 indexed flagId, uint256 indexed exitId, address indexed watcher, string reason);
    event FlagResolved(uint256 indexed flagId, bool upheld);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function setWatcherBond(uint256 newBond) external onlyOwner {
        watcherBond = newBond;
    }

    function setExitGame(address _exitGame) external onlyOwner {
        exitGame = _exitGame;
        emit ExitGameSet(_exitGame);
    }

    function registerWatcher() external payable {
        require(msg.value >= watcherBond, "bond required");
        require(!watchers[msg.sender].active, "already registered");
        watchers[msg.sender] = Watcher(true, msg.value, 0, block.timestamp);
        watcherList.push(msg.sender);
        emit WatcherRegistered(msg.sender, msg.value);
    }

    function removeWatcher(address watcher) external onlyOwner {
        require(watchers[watcher].active, "not active");
        watchers[watcher].active = false;
        uint256 bond = watchers[watcher].bond;
        watchers[watcher].bond = 0;
        (bool ok, ) = payable(watcher).call{value: bond}("");
        require(ok, "bond return failed");
        emit WatcherRemoved(watcher);
    }

    function flagExit(uint256 exitId, string calldata reason) external returns (uint256 flagId) {
        require(watchers[msg.sender].active, "not a watcher");
        require(bytes(reason).length > 0, "empty reason");
        flagId = nextFlagId++;
        flags[flagId] = Flag(exitId, msg.sender, reason, block.timestamp, false, false);
        watchers[msg.sender].flagsRaised += 1;
        emit ExitFlagged(flagId, exitId, msg.sender, reason);
    }

    /// @notice Flag an exit AND open a challenge against it in the exit game
    /// in one call, so a watcher's flag is acted on instead of only recorded.
    function flagAndChallengeExit(uint256 exitId, string calldata reason) external returns (uint256 flagId) {
        require(exitGame != address(0), "no exit game");
        flagId = this.flagExit(exitId, reason);
        IExitGameChallenge(exitGame).challengeExit(exitId, reason);
    }


    function resolveFlag(uint256 flagId, bool upheld) external onlyOwner {
        Flag storage f = flags[flagId];
        require(!f.resolved, "already resolved");
        f.resolved = true;
        f.upheld = upheld;
        emit FlagResolved(flagId, upheld);
    }

    function isWatcher(address account) external view returns (bool) {
        return watchers[account].active;
    }

    function listWatchers() external view returns (address[] memory) {
        return watcherList;
    }
}
