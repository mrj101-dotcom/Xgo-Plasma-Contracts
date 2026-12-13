// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaRegistry — registry of the plasma suite: contract names, versions, addresses.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaRegistry
/// @notice One place to look up every contract in the Xgo plasma suite,
/// with its version and address, so other contracts and front-ends can
/// find the current deposit, exit, vault, checkpoint and bridge contracts.
contract XgoPlasmaRegistry {
    address public owner;

    struct Entry {
        string name;
        string version;
        address contractAddress;
        bool active;
        uint256 registeredAt;
    }

    mapping(string => Entry) private entries;
    string[] public names;

    event ContractRegistered(string indexed name, string version, address indexed contractAddress);
    event ContractUpdated(string indexed name, string version, address indexed contractAddress);
    event ContractDeactivated(string indexed name);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function registerContract(string calldata name, string calldata version, address contractAddress) external onlyOwner {
        require(contractAddress != address(0), "zero address");
        require(bytes(name).length > 0, "empty name");
        if (entries[name].registeredAt == 0) {
            names.push(name);
        }
        entries[name] = Entry(name, version, contractAddress, true, block.timestamp);
        emit ContractRegistered(name, version, contractAddress);
    }

    /// @notice Register (or re-register) the whole suite in one call.
    /// Arrays must be the same length; names/versions/addresses line up by index.
    function registerSuite(string[] calldata suiteNames, string[] calldata versions, address[] calldata addresses) external onlyOwner {
        require(suiteNames.length == versions.length && versions.length == addresses.length, "length mismatch");
        for (uint256 i = 0; i < suiteNames.length; i++) {
            require(addresses[i] != address(0), "zero address");
            require(bytes(suiteNames[i]).length > 0, "empty name");
            if (entries[suiteNames[i]].registeredAt == 0) {
                names.push(suiteNames[i]);
            }
            entries[suiteNames[i]] = Entry(suiteNames[i], versions[i], addresses[i], true, block.timestamp);
            emit ContractRegistered(suiteNames[i], versions[i], addresses[i]);
        }
    }

    function updateContract(string calldata name, string calldata version, address contractAddress) external onlyOwner {
        require(entries[name].registeredAt != 0, "not registered");
        require(contractAddress != address(0), "zero address");
        entries[name].version = version;
        entries[name].contractAddress = contractAddress;
        entries[name].active = true;
        emit ContractUpdated(name, version, contractAddress);
    }

    function deactivateContract(string calldata name) external onlyOwner {
        require(entries[name].registeredAt != 0, "not registered");
        entries[name].active = false;
        emit ContractDeactivated(name);
    }

    function getContract(string calldata name) external view returns (Entry memory) {
        require(entries[name].registeredAt != 0, "not registered");
        return entries[name];
    }

    function lookup(string calldata name) external view returns (address contractAddress, string memory version, bool active) {
        Entry storage e = entries[name];
        require(e.registeredAt != 0, "not registered");
        return (e.contractAddress, e.version, e.active);
    }

    function listNames() external view returns (string[] memory) {
        return names;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }
}
