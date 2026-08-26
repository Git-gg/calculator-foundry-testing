// SPDX-License-Identifier: MIT

pragma solidity 0.8.35;

import "../src/Calculator.sol";
import "forge-std/Test.sol";

contract CalculatorTest is Test {
    Calculator calculator;
    uint256 firstResult = 100;
    address owner = vm.addr(1);
    address randomUser = vm.addr(2);

    function setUp() public {
        calculator = new Calculator(firstResult, owner);
    }

    //Unit testing

    function testCheckFirstResult() public view {
        uint256 firstResult_ = calculator.result();
        assert(firstResult_ == firstResult);
    }

    function testCheckOwner() public view {
        address owner_ = calculator.owner();
        assert(owner_ == owner);
    }

    function testCheckAddition() public {
        uint256 firstNumber_ = 10;
        uint256 secondNumber_ = 20;

        uint256 result_ = calculator.addition(firstNumber_, secondNumber_);

        assert(result_ == firstNumber_ + secondNumber_);
    }

    function testCheckSubtraction() public {
        uint256 firstNumber_ = 20;
        uint256 secondNumber_ = 10;

        uint256 result_ = calculator.subtraction(firstNumber_, secondNumber_);

        assert(result_ == firstNumber_ - secondNumber_);
    }

    function testCheckSubtractionNegativeRevert() public {
        uint256 firstNumber_ = 10;
        uint256 secondNumber_ = 20;

        vm.expectRevert();
        calculator.subtraction(firstNumber_, secondNumber_);
    }

    function testFuzzingSubtractionUnderflow(uint256 firstNumber_, uint256 secondNumber_) public {
        vm.assume(firstNumber_ < secondNumber_);
        vm.expectRevert();
        calculator.subtraction(firstNumber_, secondNumber_);
    }

    function testCheckMultiplier() public {
        uint256 firstNumber_ = 10;
        uint256 secondNumber_ = 20;

        uint256 result_ = calculator.multiplier(firstNumber_, secondNumber_);

        assert(result_ == firstNumber_ * secondNumber_);
    }

    function testCanNotMultiply2LargeNumbers() public {
        uint256 firstNumber_ = 10;
        uint256 secondNumber_ = 115792089237316195423570985008687907853269984665640564039457584007913129639934;

        vm.expectRevert();
        calculator.multiplier(firstNumber_, secondNumber_);
    }

    function testIfNotAdminCallsDivisionRevert() public {
        vm.startPrank(randomUser);

        uint256 firstNumber_ = 20;
        uint256 secondNumber_ = 10;
        vm.expectRevert();
        calculator.division(firstNumber_, secondNumber_);

        vm.stopPrank();
    }

    function testAdminCallDivisionCorrectly() public {
        vm.startPrank(owner);

        uint256 firstNumber_ = 20;
        uint256 secondNumber_ = 10;
        uint256 result_ = calculator.division(firstNumber_, secondNumber_);
        assert(result_ == firstNumber_ / secondNumber_);

        vm.stopPrank();
    }

    function testCanNotDivideByZero() public {
        vm.startPrank(owner);

        uint256 firstNumber_ = 20;
        uint256 secondNumber_ = 0;
        vm.expectRevert();
        calculator.division(firstNumber_, secondNumber_);

        vm.stopPrank();
    }

    //Unit testing = given inputs
    //Fuzzing testing = random inputs

    function testFuzzingDivision(uint256 firstNumber_, uint256 secondNumber_) public {
        vm.startPrank(owner);

        vm.assume(secondNumber_ != 0);
        uint256 result_ = calculator.division(firstNumber_, secondNumber_);
        assert(result_ == firstNumber_ / secondNumber_);

        vm.stopPrank();
    }
}

