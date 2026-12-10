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
    
    event TaxiBooked(
    uint256 bookingId,
    address passenger,
    address driver,
    uint256 amount
    );

    event BookingAccepted(uint256 bookingId);

    event JourneyCompleted(uint256 bookingId);

    event PaymentReleased(
    uint256 bookingId,
    address driver,
    uint256 amount
    );

    event BookingCancelled(uint256 bookingId);

    // Constructor
    constructor() {
        owner = msg.sender;
    }

    // Only the owner can execute certain functions
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

        // Check if the booking exists
    modifier validBooking(uint256 _bookingId) {
        require(
            bookings[_bookingId].passenger != address(0),
            "Booking does not exist"
        );
        _;
    }

        // Register a new taxi driver
    function registerDriver(address _driver) external onlyOwner {

        require(_driver != address(0), "Invalid driver address");

        require(!drivers[_driver], "Driver already registered");

        drivers[_driver] = true;

        emit DriverRegistered(_driver);
    }

            // Book a taxi and deposit the fare
    function bookTaxi(address payable _driver) external payable {

        require(drivers[_driver], "Driver is not registered");

        require(msg.sender != _driver, "Cannot book your own taxi");

        require(msg.value == fare, "Incorrect fare amount");

        uint256 bookingId = nextBookingId++;

        bookings[bookingId] = Booking(
            bookingId,
            msg.sender,
            _driver,
            msg.value,
            Status.Pending
        );

        emit TaxiBooked(
            bookingId,
            msg.sender,
            _driver,
            msg.value
        );
    }

        // Driver accepts the booking
    function acceptBooking(uint256 _bookingId)
        external validBooking(_bookingId) {

        Booking storage booking = bookings[_bookingId];

        require(
            msg.sender == booking.driver,
            "Only assigned driver"
        );

        require(
            booking.status == Status.Pending,
            "Booking is not pending"
        );

        booking.status = Status.Accepted;

        emit BookingAccepted(_bookingId);
    }

        // Driver completes the journey
    function completeJourney(uint256 _bookingId)
        external validBooking(_bookingId) {

        Booking storage booking = bookings[_bookingId];

        require(
            msg.sender == booking.driver,
            "Only assigned driver"
        );

        require(
            booking.status == Status.Accepted,
            "Booking has not been accepted"
        );

        booking.status = Status.Completed;

        emit JourneyCompleted(_bookingId);
    }

        // Passenger confirms and releases payment
    function confirmJourney(uint256 _bookingId)
        external validBooking(_bookingId) {

        Booking storage booking = bookings[_bookingId];

        require(
            msg.sender == booking.passenger,
            "Only passenger"
        );

        require(
            booking.status == Status.Completed,
            "Journey is not completed"
        );

        booking.status = Status.Paid;

        (bool success, ) = booking.driver.call{
            value: booking.amount
        }("");

        require(success, "Payment failed");

        emit PaymentReleased(
            _bookingId,
            booking.driver,
            booking.amount
        );
    }

        // Cancel a booking and refund the passenger
    function cancelBooking(uint256 _bookingId)
        external validBooking(_bookingId) {

        Booking storage booking = bookings[_bookingId];

        require(
            msg.sender == booking.passenger,
            "Only passenger"
        );

        require(
            booking.status == Status.Pending,
            "Booking cannot be cancelled"
        );

        booking.status = Status.Cancelled;

        (bool success, ) = payable(
            booking.passenger
        ).call{value: booking.amount}("");

        require(success, "Refund failed");

        emit BookingCancelled(_bookingId);
    }

        // Display smart contract balance
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}