// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

interface IProviderRegistry {
    function getProvider(address providerAddress) external view returns (string memory, string memory, uint256);
}

contract Billing is Ownable {
    struct Invoice {
        uint256 id;
        address patientAddress;
        address providerAddress;
        uint256 amount;
        string description;
        string status;
        uint256 createdAt;
    }

    mapping(address => Invoice[]) private invoices;
    mapping(address => uint256) private invoiceCount;

    IProviderRegistry public providerRegistry;

    event InvoiceCreated(uint256 indexed invoiceId, address indexed patientAddress, address indexed providerAddress);
    event InvoicePaid(uint256 indexed invoiceId, address indexed patientAddress);

    constructor(address _providerRegistry) Ownable(msg.sender) {
        providerRegistry = IProviderRegistry(_providerRegistry);
    }

    function createInvoice(address patientAddress, uint256 amount, string memory description) external {
        (, , uint256 createdAt) = providerRegistry.getProvider(msg.sender);
        require(createdAt > 0, "Provider not registered");
        uint256 id = invoiceCount[patientAddress]++;
        invoices[patientAddress].push(Invoice(id, patientAddress, msg.sender, amount, description, "Pending", block.timestamp));
        emit InvoiceCreated(id, patientAddress, msg.sender);
    }

    function payInvoice(uint256 invoiceId) external payable {
        Invoice[] storage patientInvoices = invoices[msg.sender];
        require(invoiceId < patientInvoices.length, "Invalid invoice ID");
        Invoice storage invoice = patientInvoices[invoiceId];
        require(keccak256(bytes(invoice.status)) == keccak256(bytes("Pending")), "Invoice already paid");
        require(msg.value == invoice.amount, "Incorrect payment amount");
        invoice.status = "Paid";
        payable(invoice.providerAddress).transfer(msg.value);
        emit InvoicePaid(invoiceId, msg.sender);
    }

    function getInvoices(address addr) external view returns (Invoice[] memory) {
        return invoices[addr];
    }
}