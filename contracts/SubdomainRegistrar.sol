// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@ensdomains/ens-contracts/contracts/registry/ENS.sol";
import "@ensdomains/ens-contracts/contracts/resolvers/PublicResolver.sol";

contract SubdomainRegistrar is Ownable {
    ENS public immutable ens;
    PublicResolver public immutable resolver;
    bytes32 private immutable baseNode;
    string public baseName;

    error NameAlreadyRegistered(string name);

    event NameRegistered(bytes32 indexed node, string name, address owner);

    constructor(
        ENS _ens,
        PublicResolver _resolver,
        string memory _baseName
    ) Ownable(msg.sender) {
        ens = _ens;
        resolver = _resolver;
        baseName = _baseName;
        baseNode = keccak256(abi.encodePacked(bytes32(0), keccak256(abi.encodePacked(baseName))));
    }

    // This function can only be called by the `clinic-data.eth` owner (this contract).
    function registerSubdomain(string memory label, address owner) external onlyOwner {
        bytes32 labelHash = keccak256(abi.encodePacked(label));
        bytes32 node = keccak256(abi.encodePacked(baseNode, labelHash));

        // Check if the name is already registered
        if (ens.owner(node) != address(0)) {
            revert NameAlreadyRegistered(label);
        }

        // 1. Set the owner of the new subdomain to this contract.
        ens.setSubnodeOwner(baseNode, labelHash, address(this));

        // 2. Set the resolver for the new subdomain to PublicResolver.
        ens.setResolver(node, address(resolver));

        // 3. Set the address for the new subdomain.
        resolver.setAddr(node, owner);

        emit NameRegistered(node, label, owner);
    }
}