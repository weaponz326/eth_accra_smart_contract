// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

interface IPatientRegistry {
    function hasAccess(address patientAddress, address providerAddress) external view returns (bool);
}

contract Records is Ownable {
    struct Record {
        uint256 id;
        address patientAddress;
        address providerAddress;
        string ipfsHash;
        uint256 createdAt;
    }

    mapping(address => Record[]) private records;
    mapping(address => uint256) private recordCount;

    IPatientRegistry public patientRegistry;

    event RecordAdded(address indexed patientAddress, address indexed providerAddress, string ipfsHash);

    constructor(address _patientRegistry) Ownable(msg.sender) {
        patientRegistry = IPatientRegistry(_patientRegistry);
    }

    function addRecord(address patientAddress, string memory ipfsHash, address providerAddress) external {
        require(patientRegistry.hasAccess(patientAddress, providerAddress), "Provider lacks access");
        uint256 id = recordCount[patientAddress]++;
        records[patientAddress].push(Record(id, patientAddress, providerAddress, ipfsHash, block.timestamp));
        emit RecordAdded(patientAddress, providerAddress, ipfsHash);
    }

    function getRecords(address patientAddress) external view returns (Record[] memory) {
        require(patientRegistry.hasAccess(patientAddress, msg.sender) || msg.sender == patientAddress, "Unauthorized access");
        return records[patientAddress];
    }
}