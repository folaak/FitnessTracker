# Fitness Tracker Smart Contract

A comprehensive Clarity smart contract for tracking fitness activities, managing member profiles, awarding achievements, and distributing health coins on the Stacks blockchain.

## Overview

This smart contract provides a decentralized fitness tracking platform where users can:
- Join fitness programs with personalized profiles
- Log workout progress and intensity
- Earn fitness badges for achievements
- Collect health coins as rewards
- Track completion rates and fitness levels

## Features

### 🏃‍♂️ Member Management
- **Profile Creation**: Join the fitness program with a unique member name
- **Progress Tracking**: Monitor total points, fitness level, and completed workouts
- **Profile Validation**: Enforced name length requirements (3-50 characters)

### 📊 Workout Tracking
- **Progress Logging**: Record workout intensity and completion rates
- **Automatic Updates**: Increment workout counters upon logging
- **Validation**: Ensure workout IDs and intensity values are within valid ranges

### 🏆 Achievement System
- **Badge Earning**: Collect fitness badges with custom titles and descriptions
- **Point Rewards**: Earn points that contribute to your total score
- **Achievement History**: Track when badges were earned with block height timestamps

### 🪙 Health Coin Economy
- **Token Minting**: Generate health coins as rewards
- **Balance Tracking**: Monitor your health coin accumulation
- **Flexible Distribution**: Mint coins based on achievements or participation

## Contract Constants

```clarity
CONTRACT-ADMIN: Principal who deployed the contract
Error Codes:
- ERR-NOT-AUTHORIZED (u1): Insufficient permissions
- ERR-INVALID-MEMBER (u2): Member not found or already exists
- ERR-INSUFFICIENT-POINTS (u3): Not enough points for operation
- ERR-WORKOUT-NOT-FOUND (u4): Workout session not found
- ERR-BADGE-EXISTS (u5): Badge already earned
- ERR-BADGE-NOT-FOUND (u6): Badge doesn't exist
- ERR-INVALID-INPUT (u7): Input validation failed
```

## Data Structures

### Member Profiles
```clarity
{
  member-name: string-ascii 50,
  total-points: uint,
  fitness-level: uint,
  workouts-completed: uint
}
```

### Workout Tracking
```clarity
{
  current-intensity: uint (1-99),
  completion-rate: uint (0-100),
  finished: bool
}
```

### Fitness Badges
```clarity
{
  title: string-ascii 100,
  badge-info: string-ascii 255,
  points-earned: uint,
  earned-at: uint (block-height)
}
```

## Public Functions

### `join-fitness-program`
Join the fitness tracking platform with a personalized profile.

**Parameters:**
- `member-name` (string-ascii 50): Your display name (3-50 characters)

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .fitness-tracker join-fitness-program "FitnessEnthusiast")
```

### `log-workout-progress`
Record your workout session with intensity and completion metrics.

**Parameters:**
- `workout-id` (uint): Unique identifier for the workout (< 1,000,000)
- `current-intensity` (uint): Workout intensity level (1-99)
- `completion-rate` (uint): Percentage completed (0-100)

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .fitness-tracker log-workout-progress u1 u75 u100)
```

### `earn-fitness-badge`
Award yourself a fitness badge for achieving specific goals.

**Parameters:**
- `badge-id` (uint): Unique badge identifier
- `title` (string-ascii 100): Badge title (1-100 characters)
- `badge-info` (string-ascii 255): Badge description (1-255 characters)
- `points-earned` (uint): Points awarded for this achievement

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .fitness-tracker earn-fitness-badge 
  u1 
  "Marathon Finisher" 
  "Completed a full 26.2 mile marathon race" 
  u500)
```

### `mint-health-coins`
Generate health coins as rewards for your fitness activities.

**Parameters:**
- `amount` (uint): Number of health coins to mint (> 0)

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .fitness-tracker mint-health-coins u100)
```

### `admin-reset-member-data` (Admin Only)
Reset a member's profile data. Only callable by the contract administrator.

**Parameters:**
- `member` (principal): The member's principal address

**Returns:** `(response bool uint)`

## Read-Only Functions

### `get-member-profile`
Retrieve a member's complete profile information.

**Parameters:**
- `member` (principal): Member's principal address

**Returns:** `(optional profile)`

### `get-workout-progress`
Get details about a specific workout session.

**Parameters:**
- `member` (principal): Member's principal address
- `workout-id` (uint): Workout identifier

**Returns:** `(optional workout-data)`

### `get-member-badges`
Retrieve up to 5 badges earned by a member.

**Parameters:**
- `member` (principal): Member's principal address

**Returns:** `(list 5 (optional badge-data))`

### `get-health-coin-balance`
Check a member's health coin balance.

**Parameters:**
- `member` (principal): Member's principal address

**Returns:** `uint`

## Input Validation

The contract includes comprehensive input validation:

- **Workout IDs**: Must be less than 1,000,000
- **Intensity Levels**: Between 1-99 (exclusive)
- **Completion Rates**: 0-100% (inclusive)
- **Badge Titles**: 1-100 characters
- **Badge Descriptions**: 1-255 characters
- **Member Names**: 3-50 characters
- **Point Values**: Must be greater than 0

## Security Features

### Access Control
- Admin functions restricted to contract deployer
- Member-specific data protected by principal validation
- Duplicate badge prevention

### Data Integrity
- Comprehensive input validation on all parameters
- Automatic workout completion detection (100% = finished)
- Point accumulation with overflow protection

### Error Handling
- Descriptive error codes for debugging
- Graceful failure modes with informative responses
- Input sanitization to prevent invalid data

## Usage Examples

### Complete User Journey

1. **Join the Program**
```clarity
(contract-call? .fitness-tracker join-fitness-program "HealthyLifestyle")
```

2. **Log Your First Workout**
```clarity
(contract-call? .fitness-tracker log-workout-progress u1 u60 u85)
```

3. **Earn a Badge**
```clarity
(contract-call? .fitness-tracker earn-fitness-badge 
  u1 
  "First Workout" 
  "Completed your first fitness session" 
  u50)
```

4. **Mint Reward Coins**
```clarity
(contract-call? .fitness-tracker mint-health-coins u25)
```

5. **Check Your Progress**
```clarity
(contract-call? .fitness-tracker get-member-profile tx-sender)
```

## Gas Optimization

The contract is optimized for gas efficiency:
- Minimal storage operations
- Efficient data structures
- Batch operations where possible
- Read-only functions for data queries

## Future Enhancements

Potential improvements for future versions:
- Leaderboards and social features
- Workout plan templates
- Integration with fitness devices
- Staking mechanisms for health coins
- Community challenges and competitions

## Contributing

When contributing to this contract:
1. Maintain comprehensive input validation
2. Include appropriate error handling
3. Add corresponding read-only functions for new data
4. Update documentation for any new features
5. Test all edge cases thoroughly