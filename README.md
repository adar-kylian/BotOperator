# BotOperator

BotOperator is an address reputation system smart contract for trading bot operator performance and legitimacy scoring on the Stacks blockchain. The contract provides a comprehensive framework for tracking, rating, and verifying trading bot operators based on their performance metrics and community feedback.

## Features

- **Operator Registration**: Secure registration system for trading bot operators
- **Performance Tracking**: Comprehensive tracking of trade statistics including success rates, volume, and trade counts
- **Community Rating System**: 5-star rating system allowing users to rate operator performance
- **Reputation Scoring**: Automated calculation of reputation scores based on performance metrics
- **Verification System**: Contract owner verification mechanism for trusted operators
- **Performance Metrics**: Advanced metrics tracking including profit/loss ratios, risk scores, and consistency ratings
- **Self-Management**: Operators can update their own statistics and performance metrics
- **Anti-Gaming Protection**: Prevents self-rating and validates score boundaries

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Contract Architecture

The contract consists of three main data structures:

1. **Operators Map**: Core operator information including reputation scores and trade statistics
2. **User Ratings Map**: Individual ratings given by users to operators
3. **Performance Metrics Map**: Advanced performance tracking metrics

### Reputation Score System

- **Range**: 0-1000 points
- **Starting Score**: 500 points (neutral)
- **Calculation Factors**:
  - Success rate (percentage of successful trades)
  - Trading volume bonus
  - Trade count bonus
  - Maximum cap at 1000 points

### Rating System

- **Scale**: 1-5 stars
- **Protection**: Users cannot rate themselves
- **Updates**: Users can update their ratings for operators
- **Aggregation**: Automatic calculation of average ratings

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for development tools)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd BotOperator
```

2. Navigate to the contract directory:
```bash
cd BotOperator_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Registering as an Operator

```clarity
;; Register as a new trading bot operator
(contract-call? .BotOperator register-operator)
```

### Updating Trade Statistics

```clarity
;; Update your trade performance (total trades, successful trades, volume)
(contract-call? .BotOperator update-trade-stats u100 u85 u50000000)
```

### Rating an Operator

```clarity
;; Rate an operator (1-5 stars)
(contract-call? .BotOperator rate-operator 'SP1ABC...XYZ u5)
```

### Updating Performance Metrics

```clarity
;; Update advanced performance metrics
(contract-call? .BotOperator update-performance-metrics
  u150    ;; profit-loss-ratio (1.5x)
  u10     ;; average-trade-duration (blocks)
  u25     ;; risk-score (0-100, lower is better)
  u80)    ;; consistency-score (0-100, higher is better)
```

### Querying Operator Information

```clarity
;; Get operator details
(contract-call? .BotOperator get-operator 'SP1ABC...XYZ)

;; Get performance metrics
(contract-call? .BotOperator get-performance-metrics 'SP1ABC...XYZ)

;; Get average rating
(contract-call? .BotOperator get-average-rating 'SP1ABC...XYZ)

;; Get success rate
(contract-call? .BotOperator get-success-rate 'SP1ABC...XYZ)
```

## Contract Functions Documentation

### Public Functions

#### `register-operator()`
Registers the caller as a new trading bot operator with default values.
- **Returns**: `(ok true)` on success, error on failure
- **Errors**: `ERR_ALREADY_REGISTERED` if already registered

#### `update-trade-stats(total-trades, successful-trades, total-volume)`
Updates the operator's trading statistics and recalculates reputation score.
- **Parameters**:
  - `total-trades`: Total number of trades executed
  - `successful-trades`: Number of successful trades
  - `total-volume`: Total trading volume
- **Authorization**: Only the operator can update their own stats
- **Returns**: `(ok true)` on success

#### `rate-operator(operator, rating)`
Allows users to rate an operator on a 1-5 scale.
- **Parameters**:
  - `operator`: Principal address of the operator
  - `rating`: Rating value (1-5)
- **Restrictions**: Cannot rate yourself
- **Returns**: `(ok true)` on success

#### `update-performance-metrics(profit-loss-ratio, average-trade-duration, risk-score, consistency-score)`
Updates advanced performance metrics for the operator.
- **Parameters**:
  - `profit-loss-ratio`: Multiplied by 100 for precision (e.g., 150 = 1.5x)
  - `average-trade-duration`: Average duration in blocks
  - `risk-score`: Risk assessment (0-100, lower is better)
  - `consistency-score`: Consistency rating (0-100, higher is better)
- **Authorization**: Only the operator can update their own metrics

#### `verify-operator(operator)`
Verifies an operator as trusted (contract owner only).
- **Parameters**: `operator` - Principal address to verify
- **Authorization**: Contract owner only
- **Returns**: `(ok true)` on success

#### `transfer-ownership(new-owner)`
Transfers contract ownership to a new principal.
- **Parameters**: `new-owner` - New owner's principal address
- **Authorization**: Current contract owner only

### Read-Only Functions

#### `get-operator(operator)`
Returns complete operator information.

#### `get-performance-metrics(operator)`
Returns performance metrics for an operator.

#### `get-user-rating(rater, operator)`
Returns the rating given by a specific user to an operator.

#### `get-average-rating(operator)`
Calculates and returns the average rating for an operator.

#### `get-success-rate(operator)`
Calculates the success rate percentage for an operator.

#### `is-operator-registered(operator)`
Checks if an address is registered as an operator.

#### `get-contract-owner()`
Returns the current contract owner address.

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .BotOperator register-operator)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Access Controls
- **Self-Management**: Operators can only update their own statistics and metrics
- **Owner Privileges**: Only contract owner can verify operators and transfer ownership
- **Anti-Gaming**: Users cannot rate themselves to prevent reputation manipulation

### Input Validation
- Rating values must be between 1-5
- Successful trades cannot exceed total trades
- Risk and consistency scores are capped at 100
- Reputation scores are bounded between 0-1000

### Data Integrity
- Ratings can be updated by users, with automatic recalculation of averages
- Reputation scores are automatically recalculated when trade statistics are updated
- All critical operations include proper error handling

### Considerations
- The contract owner has significant privileges (verification, ownership transfer)
- Operators self-report their trading statistics (trust-based system)
- No slashing mechanism for false reporting
- Rating system relies on community participation

## Error Codes

- `ERR_UNAUTHORIZED (100)`: Unauthorized access attempt
- `ERR_OPERATOR_NOT_FOUND (101)`: Operator not registered
- `ERR_INVALID_SCORE (102)`: Score outside valid range
- `ERR_ALREADY_REGISTERED (103)`: Operator already registered
- `ERR_INVALID_RATING (104)`: Rating outside valid range (1-5)
- `ERR_SELF_RATING (105)`: Attempt to rate yourself

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly with Clarinet
5. Submit a pull request

## License

This project is part of a blockchain development initiative. Please review the license terms before use.