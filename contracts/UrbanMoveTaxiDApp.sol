// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract UrbanMoveTaxi {

    // Contract variables
    address public owner;
    uint256 public constant fare = 0.01 ether;
    uint256 public nextBookingId = 1;

    // Booking status
    enum Status {
        Pending,
        Accepted,
        Completed,
        Paid,
        Cancelled
    }

    // Booking information
    struct Booking {
        uint256 bookingId;
        address passenger;
        address payable driver;
        uint256 amount;
        Status status;
    }

    // Mappings
    mapping(address => bool) public drivers;
    mapping(uint256 => Booking) public bookings;

    // Events
    event DriverRegistered(address driver);

    // Constructor
    constructor() {
        owner = msg.sender;
    }

    // Only the owner can execute certain functions
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

        // Register a new taxi driver
    function registerDriver(address _driver) external onlyOwner {

        require(_driver != address(0), "Invalid driver address");

        require(!drivers[_driver], "Driver already registered");

        drivers[_driver] = true;

        emit DriverRegistered(_driver);
    }
}