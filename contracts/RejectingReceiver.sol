// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IUrbanMoveTaxi {

    function bookTaxi(address payable _driver)
        external payable;

    function acceptBooking(uint256 _bookingId)
        external;

    function completeJourney(uint256 _bookingId)
        external;

    function cancelBooking(uint256 _bookingId)
        external;
}

contract RejectingReceiver {

    // Reject incoming ETH transfers
    receive() external payable {
        revert("ETH rejected");
    }

    function bookTaxi(address _taxi, address payable _driver)
        external payable {

        IUrbanMoveTaxi(_taxi).bookTaxi{
            value: msg.value
        }(_driver);
    }

    function acceptBooking(address _taxi, uint256 _bookingId)
        external {

        IUrbanMoveTaxi(_taxi).acceptBooking(_bookingId);
    }

    function completeJourney(address _taxi, uint256 _bookingId)
        external {

        IUrbanMoveTaxi(_taxi).completeJourney(_bookingId);
    }

    function cancelBooking(address _taxi, uint256 _bookingId)
        external {

        IUrbanMoveTaxi(_taxi).cancelBooking(_bookingId);
    }
}