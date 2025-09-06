// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract ProviderRegistry is Ownable {
    struct Provider {
        string name;
        string specialty;
        uint256 createdAt;
    }

    mapping(address => Provider) private providers;
    mapping(address => bool) private isRegistered;

    event ProviderRegistered(address indexed providerAddress, string name);

    constructor() Ownable(msg.sender) {}

    function registerProvider(string memory name, string memory specialty) external {
        require(!isRegistered[msg.sender], "Provider already registered");
        providers[msg.sender] = Provider(name, specialty, block.timestamp);
        isRegistered[msg.sender] = true;
        emit ProviderRegistered(msg.sender, name);
    }

    function getProvider(address providerAddress) external view returns (string memory name, string memory specialty, uint256 createdAt) {
        require(isRegistered[providerAddress], "Provider not registered");
        Provider memory provider = providers[providerAddress];
        return (provider.name, provider.specialty, provider.createdAt);
    }
}