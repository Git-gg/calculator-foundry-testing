# Calculator

A Solidity smart contract implementing basic arithmetic operations with role-based access control, explicit failure handling, and a Foundry test suite covering standard, adversarial, and randomized inputs.

## Overview

`Calculator` performs four arithmetic operations — addition, subtraction, multiplication, and division — over `uint256` values, persisting the last computed result on-chain and emitting an event for every operation.

## Features

- **Role-based access control.** `division` is restricted to a designated `owner` address through an `onlyOwner` modifier; addition, subtraction, and multiplication remain open to any caller.
- **Explicit failure over silent defaults.** Division by zero reverts with a clear, explicit error (`"Division by zero"`) instead of silently returning a fallback value — avoiding any ambiguity between "the result is legitimately zero" (e.g. `0 / n`) and "the call failed."
- **Zero-address protection at deployment.** The constructor requires `owner_ != address(0)`, preventing a misconfigured deployment — for instance, through an intermediary factory contract — from permanently locking `division` behind an unreachable owner.
- **Native overflow/underflow safety.** Addition, subtraction, and multiplication rely on Solidity ≥0.8's built-in checked arithmetic, reverting automatically on overflow or underflow with no manual guards required.
- **Full event coverage.** Every state-changing call emits an event with both operands and the computed result, giving off-chain consumers a complete activity log.

## Tech Stack

- Solidity `0.8.35`
- [Foundry](https://book.getfoundry.sh/) for compilation and testing

## Architecture

**State**
```solidity
uint256 public result;
address public owner;
```

**Access control**
```solidity
modifier onlyOwner() {
    require(msg.sender == owner, "Not allowed");
    _;
}
```

**Constructor**
```solidity
constructor(uint256 firstResult_, address owner_)
```
Sets the initial result and owner; reverts if `owner_` is `address(0)`.

**Operations**
```solidity
function addition(uint256 firstNumber_, uint256 secondNumber_) external returns (uint256 result_);
function subtraction(uint256 firstNumber_, uint256 secondNumber_) external returns (uint256 result_);
function multiplier(uint256 firstNumber_, uint256 secondNumber_) external returns (uint256 result_);
function division(uint256 firstNumber_, uint256 secondNumber_) external onlyOwner returns (uint256 result_);
```

## Events

```solidity
event Addition(uint256 firstNumber, uint256 secondNumber, uint256 result);
event Subtraction(uint256 firstNumber, uint256 secondNumber, uint256 result);
event Multiplier(uint256 firstNumber, uint256 secondNumber, uint256 result);
event Division(uint256 firstNumber, uint256 secondNumber, uint256 result);
```

## Installation

**Prerequisites**
```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

**Setup**
```bash
git clone git@github.com:Git-gg/calculator-foundry-testing.git
cd calculator-foundry-testing
forge install
```

## Usage

```bash
# Compile
forge build

# Run the full test suite
forge test

# Run with detailed execution traces
forge test -vvvv

# Run a specific test
forge test --match-test <testName>

# Gas report
forge test --gas-report

# Coverage
forge coverage
```

## Testing

The suite (`CalculatorTest.t.sol`) contains 12 tests across three categories:

**Unit tests**
- Initial state and owner assignment on deployment
- Correct addition, subtraction, and multiplication results
- Correct division when called by the owner

**Adversarial tests (expected reverts)**
- Multiplication overflow
- Subtraction underflow
- Division by zero
- Unauthorized (non-owner) call to `division`

**Fuzz tests**
- Subtraction underflow across randomized inputs, constrained with `vm.assume` to the underflow-triggering input space
- Division across randomized inputs, with the zero-divisor case excluded via `vm.assume` (covered separately by a dedicated unit test) and results checked against expected output

```bash
forge test
```

## Design Notes

**Division by zero reverts explicitly.** An earlier version returned `0` when the divisor was zero. This was replaced with `require(secondNumber_ != 0, "Division by zero")`, because a silent `0` return is indistinguishable from a legitimate result (e.g. `0 / 5`). In any contract whose output feeds further on-chain logic, that ambiguity can propagate a false value undetected — explicit reverts remove it entirely.

**Zero-address check in the constructor.** `msg.sender` can never equal `address(0)` in a real transaction. If `owner` were ever set to `address(0)` — for example, due to a bug in a factory contract that deploys `Calculator` on a user's behalf — `onlyOwner` would become permanently unsatisfiable, locking `division` forever with no recovery path. The constructor check turns that failure mode into an immediate, explicit revert at deploy time instead.

## License

MIT
