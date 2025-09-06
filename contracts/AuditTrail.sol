// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract AuditTrail is Ownable {
    struct Log {
        address accessor;
        address patientAddress;
        string action;
        uint256 timestamp;
    }

    mapping(address => Log[]) private logs;

    event LogCreated(address indexed patientAddress, address indexed accessor, string action);

    constructor() Ownable(msg.sender) {}

    function logAccess(address patientAddress, address accessor, string memory action) external onlyOwner {
        logs[patientAddress].push(Log(accessor, patientAddress, action, block.timestamp));
        emit LogCreated(patientAddress, accessor, action);
    }

    function getLogs(address patientAddress) external view returns (Log[] memory) {
        require(msg.sender == patientAddress || msg.sender == owner(), "Unauthorized");
        return logs[patientAddress];
    }
}