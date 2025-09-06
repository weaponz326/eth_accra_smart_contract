// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

interface IProviderRegistry {
    function getProvider(address providerAddress) external view returns (string memory, string memory, uint256);
}

contract ReferralSystem is Ownable {
    struct Referral {
        address patientAddress;
        address fromProvider;
        address toProvider;
        uint256 createdAt;
    }

    mapping(address => Referral[]) private referrals;

    IProviderRegistry public providerRegistry;

    event ReferralCreated(address indexed patientAddress, address indexed fromProvider, address indexed toProvider);

    constructor(address _providerRegistry) Ownable(msg.sender) {
        providerRegistry = IProviderRegistry(_providerRegistry);
    }

    function createReferral(address patientAddress, address toProvider) external {
        (, , uint256 fromCreatedAt) = providerRegistry.getProvider(msg.sender);
        (, , uint256 toCreatedAt) = providerRegistry.getProvider(toProvider);
        require(fromCreatedAt > 0, "Caller not a registered provider");
        require(toCreatedAt > 0, "Target not a registered provider");
        referrals[patientAddress].push(Referral(patientAddress, msg.sender, toProvider, block.timestamp));
        emit ReferralCreated(patientAddress, msg.sender, toProvider);
    }

    function getReferrals(address patientAddress) external view returns (Referral[] memory) {
        require(msg.sender == patientAddress || msg.sender == owner(), "Unauthorized");
        return referrals[patientAddress];
    }
}