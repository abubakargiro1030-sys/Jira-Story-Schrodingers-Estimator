# Schrödinger's Estimator

A quantum approach to sprint planning where every task exists in a superposition of story points until sprint end.

## Overview

Schrödinger's Estimator is a revolutionary Clarity smart contract system that ensures every task simultaneously maintains multiple estimation states. Based on the quantum mechanical principle, each story exists as both a 1-pointer and a 13-pointer until the wave function collapses at sprint completion.

## Problem Statement

Traditional sprint planning suffers from:
- Deterministic estimation that lacks flexibility
- Static acceptance criteria that don't evolve
- Dependencies that remain fixed in space and time
- Predictable task states that limit creative problem-solving

## Solution

This system introduces quantum uncertainty into sprint management through two core contracts:

### 1. Acceptance Criteria Nebulizer

Continuously redefines what "done" means throughout the sprint lifecycle. Features include:
- Dynamic criteria evolution based on sprint momentum
- Multi-state completion tracking
- Probability-based definition of done
- Entropy management for specification clarity

### 2. Dependency Teleporter

Moves blockers to new teams each day, ensuring no single team bears the burden of impediments. Features include:
- Time-based dependency rotation
- Cross-team blocker distribution
- Quantum entanglement of related tasks
- Automatic impediment reassignment

## Architecture

```
┌─────────────────────────────────────┐
│   Acceptance Criteria Nebulizer    │
│  - Story estimation superposition  │
│  - Dynamic criteria redefinition   │
│  - Completion state management     │
└─────────────────────────────────────┘
                 │
                 │ Quantum Link
                 │
┌─────────────────────────────────────┐
│      Dependency Teleporter          │
│  - Daily blocker rotation          │
│  - Team impediment distribution    │
│  - Dependency state tracking       │
└─────────────────────────────────────┘
```

## Technical Details

### Contract: acceptance-criteria-nebulizer.clar

Manages the quantum superposition of story points and acceptance criteria:
- Story creation with simultaneous multiple point estimates
- Dynamic criteria updates throughout sprint
- Completion probability calculations
- Sprint-end wave function collapse

### Contract: dependency-teleporter.clar

Handles dependency management and blocker rotation:
- Dependency registration and tracking
- Automated daily team reassignment
- Blocker state management
- Cross-team dependency visualization

## Key Features

- **Quantum Estimation**: Every story maintains multiple point values simultaneously
- **Dynamic Definition**: Acceptance criteria continuously evolve
- **Fair Distribution**: Blockers rotate among teams daily
- **Blockchain Immutability**: All state changes recorded on-chain
- **Transparency**: Complete audit trail of estimation and dependency changes

## Use Cases

1. **Agile Sprint Planning**: Teams can maintain flexibility in estimation while preserving historical context
2. **Dependency Management**: Organizations can distribute blockers fairly across teams
3. **Retrospective Analysis**: Teams can analyze how estimations and criteria evolved over time
4. **Resource Allocation**: Managers can identify patterns in estimation uncertainty

## Data Structures

- **Story**: Contains ID, title, point estimates, criteria states, owner
- **Dependency**: Contains ID, blocker ID, blocked task ID, assigned team, rotation count
- **Criteria**: Contains description, completion probability, last update
- **Team**: Contains ID, name, current blocker count

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks blockchain knowledge
- Understanding of quantum mechanics (optional but recommended)

### Installation

```bash
clarinet integrate
```

### Testing

```bash
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## Contract Functions

### Acceptance Criteria Nebulizer
- `create-story`: Initialize new story in quantum superposition
- `update-criteria`: Redefine acceptance criteria
- `observe-story`: Collapse wave function and determine final points
- `get-story-state`: Query current estimation superposition

### Dependency Teleporter
- `register-dependency`: Create new blocker relationship
- `rotate-dependencies`: Trigger daily team reassignment
- `resolve-blocker`: Mark dependency as resolved
- `get-team-blockers`: Query current team impediments

## Benefits

- **Increased Flexibility**: Adapt to changing requirements without losing context
- **Improved Transparency**: All changes recorded immutably on blockchain
- **Fair Workload**: Automated blocker distribution prevents team burnout
- **Better Insights**: Historical data enables pattern recognition and process improvement

## Limitations

- Wave function collapse is irreversible
- Quantum entanglement may cause unexpected side effects
- Observer effect may influence sprint outcomes
- Heisenberg uncertainty principle applies to velocity measurements

## Future Enhancements

- Integration with Jira and other project management tools
- Machine learning for optimal blocker distribution
- Multi-sprint quantum coherence
- Parallel universe sprint simulation

## Contributing

Contributions are welcome! Please ensure:
- All code follows Clarity best practices
- Tests achieve 100% coverage
- Documentation is updated
- Quantum mechanics principles are respected

## License

MIT License - See LICENSE file for details

## Support

For questions, issues, or philosophical discussions about quantum sprint planning, please open an issue on GitHub.

## Acknowledgments

- Inspired by Erwin Schrödinger's thought experiment
- Built on Stacks blockchain
- Powered by Clarity smart contracts

---

**Note**: No story points were harmed in the making of this system. All estimations exist peacefully in superposition until observed.
