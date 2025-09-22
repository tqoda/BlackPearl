# 🏴‍☠️ BlackPearl - Cosmic Treasure Hunt

**A decentralized pirate lottery system on the Stacks blockchain**

## Overview

BlackPearl is a smart contract-based treasure hunting game where pirates join crews to embark on cosmic voyages in search of legendary treasure. Built on the Stacks blockchain, it combines the thrill of pirate adventures with decentralized gaming mechanics.

### 🌟 Key Features

- **Decentralized Lottery System**: Fair and transparent treasure distribution
- **Pirate Crew Mechanics**: Join voyages with other treasure hunters
- **Cosmic Adventure Theme**: Space-faring pirates exploring the galaxy
- **STX-based Economy**: Uses Stacks native token for fuel costs
- **Transparent Selection**: Provably fair treasure hunter selection algorithm

## 🎮 How It Works

### The Voyage System

1. **Launch Voyage**: The Captain launches a new treasure hunting voyage
2. **Join Crew**: Pirates pay 1 STX in fuel costs to join the current voyage
3. **Automatic Conclusion**: When the crew reaches maximum capacity (100 pirates), the voyage concludes automatically
4. **Treasure Distribution**: One lucky pirate wins 95% of the treasure pool, while 5% goes to the ship's maintenance

### Game Mechanics

- **Fuel Cost**: 1 STX per pirate to join a voyage
- **Crew Size**: 2-100 pirates per voyage
- **Treasure Pool**: Accumulated from all fuel payments
- **Selection Algorithm**: Uses block height, timestamp, and fuel reserves for fair randomization
- **Ship Tax**: 5% goes to the Captain for ship maintenance

## 📋 Contract Functions

### Read-Only Functions

#### `get-ship-status`
Returns the current status of the BlackPearl ship:
```clarity
{
  current-voyage: uint,
  voyage-active: bool,
  fuel-reserves: uint,
  active-crew: uint,
  fuel-cost: uint,
  max-crew: uint
}
```

#### `get-current-crew`
Returns the list of pirates in the current voyage.

#### `has-pirate-joined (pirate: principal)`
Checks if a specific pirate has already joined the current voyage.

#### `get-voyage-log (voyage: uint)`
Returns historical data for a completed voyage.

#### `get-fuel-cost`
Returns the current fuel cost (1 STX in micro-STX).

### Public Functions

#### `launch-new-voyage`
**Captain Only** - Starts a new treasure hunting voyage.

#### `join-crew`
Allows a pirate to join the current active voyage by paying the fuel cost.

#### `conclude-voyage`
Ends the current voyage and distributes treasure (can be called by anyone when minimum crew requirements are met).

#### `captain-conclude-voyage`
**Captain Only** - Forces conclusion of the current voyage.

#### `emergency-abandon-ship`
**Captain Only** - Emergency function to abort the current voyage.

#### `emergency-treasure-recovery`
**Captain Only** - Recovers any remaining funds when no voyage is active.

## 🔧 Technical Specifications

### Constants
- `CAPTAIN`: Contract deployer (tx-sender)
- `FUEL-COST`: 1,000,000 micro-STX (1 STX)
- `MIN-CREW`: 2 pirates minimum
- `MAX-CREW`: 100 pirates maximum
- `SHIP-TAX-PERCENT`: 5% ship maintenance tax

### Error Codes
- `ERR-NOT-CAPTAIN` (100): Only the captain can perform this action
- `ERR-ALREADY-ABOARD` (101): Pirate has already joined this voyage
- `ERR-SHIP-FULL` (102): Maximum crew capacity reached
- `ERR-INSUFFICIENT-FUEL` (103): Not enough STX to pay fuel cost
- `ERR-NOT-ENOUGH-CREW` (104): Minimum crew size not reached
- `ERR-VOYAGE-NOT-ACTIVE` (105): No active voyage in progress
- `ERR-FUEL-TRANSFER-FAILED` (106): STX transfer failed

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for fuel costs
- Access to Stacks blockchain (mainnet or testnet)

### Deployment
1. Deploy the contract to Stacks blockchain
2. The deployer automatically becomes the Captain
3. Call `launch-new-voyage` to start the first treasure hunt

### For Pirates (Players)
1. Ensure you have at least 1 STX in your wallet
2. Check if a voyage is active using `get-ship-status`
3. Call `join-crew` to join the current voyage
4. Wait for the voyage to conclude and treasure to be distributed

### For Captains (Contract Owners)
1. Use `launch-new-voyage` to start new treasure hunts
2. Monitor crew sizes and voyage progress
3. Use emergency functions if needed for contract maintenance

## 🎯 Game Strategy

### For Pirates
- **Early Bird Advantage**: Join voyages early before they fill up
- **Monitor Activity**: Check voyage status regularly
- **Risk Management**: Only join with funds you can afford to lose

### Probability
- **Winning Odds**: 1 in N chance, where N is the crew size
- **Expected Value**: Slightly negative due to 5% ship tax
- **Fair Play**: Selection is cryptographically secure and transparent

## 🔍 Transparency & Security

### Randomness
The treasure hunter selection uses a combination of:
- Block height (cosmic variance)
- Voyage timestamp
- Current fuel reserves
- Modulo operation for fair distribution

### Security Features
- **Access Control**: Captain-only functions protected
- **State Validation**: Comprehensive checks prevent invalid states
- **Emergency Controls**: Captain can abort voyages if needed
- **Immutable Logic**: Core game mechanics cannot be changed

## 📊 Economics

### Revenue Model
- **Ship Tax**: 5% of each treasure pool goes to the Captain
- **Fuel Costs**: Fixed at 1 STX per pirate
- **Treasure Pool**: 95% of collected fuel distributed to winner

### Example Voyage
- 50 pirates join (50 STX total pool)
- Winner receives: 47.5 STX (95%)
- Ship maintenance: 2.5 STX (5%)

## 🛠️ Development & Testing

### Testing Scenarios
1. **Basic Voyage**: 2-10 pirates, normal conclusion
2. **Full Capacity**: 100 pirates, automatic conclusion
3. **Emergency Abort**: Test captain emergency functions
4. **Edge Cases**: Single pirate, maximum capacity, etc.

### Integration
The contract can be integrated into:
- Web applications using Stacks.js
- Mobile apps with Stacks Connect
- DeFi protocols for yield farming
- Gaming platforms for tournaments

## 🤝 Community & Support

### Contributing
Contributions to improve BlackPearl are welcome:
- Bug reports and fixes
- Feature enhancements
- Documentation improvements
- UI/UX suggestions
