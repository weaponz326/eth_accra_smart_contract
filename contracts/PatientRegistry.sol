// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract PatientRegistry is Ownable {
    struct Patient {
        string name;
        string bio;
        uint256 createdAt;
        mapping(address => bool) accessPermissions;
    }

    mapping(address => Patient) private patients;
    mapping(address => bool) private isRegistered;

    event PatientRegistered(address indexed patientAddress, string name);
    event AccessGranted(address indexed patientAddress, address indexed providerAddress);
    event AccessRevoked(address indexed patientAddress, address indexed providerAddress);

    constructor() Ownable(msg.sender) {}

    function registerPatient(string memory name, string memory bio) external {
        require(!isRegistered[msg.sender], "Patient already registered");
        Patient storage patient = patients[msg.sender];
        patient.name = name;
        patient.bio = bio;
        patient.createdAt = block.timestamp;
        isRegistered[msg.sender] = true;
        emit PatientRegistered(msg.sender, name);
    }

    function getPatient(address patientAddress) external view returns (string memory name, string memory bio, uint256 createdAt) {
        require(isRegistered[patientAddress], "Patient not registered");
        Patient storage patient = patients[patientAddress];
        return (patient.name, patient.bio, patient.createdAt);
    }

    function grantAccess(address providerAddress) external {
        require(isRegistered[msg.sender], "Patient not registered");
        require(providerAddress != address(0), "Invalid provider address");
        patients[msg.sender].accessPermissions[providerAddress] = true;
        emit AccessGranted(msg.sender, providerAddress);
    }

    function revokeAccess(address providerAddress) external {
        require(isRegistered[msg.sender], "Patient not registered");
        require(providerAddress != address(0), "Invalid provider address");
        patients[msg.sender].accessPermissions[providerAddress] = false;
        emit AccessRevoked(msg.sender, providerAddress);
    }

    function hasAccess(address patientAddress, address providerAddress) external view returns (bool) {
        return patients[patientAddress].accessPermissions[providerAddress];
    }
}