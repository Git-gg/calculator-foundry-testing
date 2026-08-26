// SPDX-License-Identifier: MIT

pragma solidity 0.8.35;

contract Calculator {
    //Variables
    uint256 public result;
    address public owner;

    //Events

    event Addition(uint256 firstNumber, uint256 secondNumber, uint256 result);

    event Subtraction(uint256 firstNumber, uint256 secondNumber, uint256 result);

    event Multiplier (uint256 firstNumber, uint256 secondNumber, uint256 result);

    event Division (uint256 firstNumber, uint256 secondNumber, uint256 result);


    //Modifiers

    modifier onlyOwner() {
        require(msg.sender == owner, "Not allowed"); 
        _;
    }

    constructor (uint256 firstResult_, address owner_) {
        require(owner_ != address(0), "Owner cannot be zero address");
        result = firstResult_; 
        owner = owner_;
    }

    //Functions

    //1. Addition

    function addition (uint256 firstNumber_, uint256 secondNumber_) external returns (uint256 result_) {
        result_= firstNumber_ + secondNumber_;
        result = result_;  

        emit Addition(firstNumber_, secondNumber_, result_);
    }

    //2. Subtraction

    function subtraction (uint256 firstNumber_, uint256 secondNumber_) external returns (uint256 result_) {
        result_= firstNumber_ - secondNumber_;
        result = result_;  

        emit Subtraction(firstNumber_, secondNumber_, result_);
    }

    //3. Multiplication

    function multiplier (uint256 firstNumber_, uint256 secondNumber_) external returns (uint256 result_) {
        result_= firstNumber_ * secondNumber_;
        result = result_;  

        emit Multiplier(firstNumber_, secondNumber_, result_);
    }

    //4. Division

    function division (uint256 firstNumber_, uint256 secondNumber_) external onlyOwner returns (uint256 result_) {
        require(secondNumber_ != 0, "Division by zero");
        result_= firstNumber_ / secondNumber_;
        result = result_;  

        emit Division(firstNumber_, secondNumber_, result_);
    }
}