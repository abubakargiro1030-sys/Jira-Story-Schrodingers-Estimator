## Overview

This PR introduces the Schrödinger's Estimator system - a quantum approach to sprint planning where tasks exist in superposition until observed.

## Changes

### New Contracts

**acceptance-criteria-nebulizer.clar** (262 lines)
- Manages story estimation in quantum superposition (1-13 story points)
- Dynamic acceptance criteria redefinition throughout sprint
- Wave function collapse mechanism for final point determination
- Entropy management for specification clarity
- Owner-based authorization for story and criteria management

**dependency-teleporter.clar** (337 lines)
- Team registration with configurable blocker capacity
- Dependency/blocker management with severity tracking
- Manual and automatic dependency teleportation between teams
- Time-based rotation system (configurable, default 144 blocks)
- Complete teleportation history tracking

### Core Features

#### Acceptance Criteria Nebulizer
- `create-story`: Initialize stories with min/max point ranges (1-13 scale)
- `add-criteria`: Define acceptance criteria with completion probability
- `redefine-criteria`: Update criteria with entropy tracking
- `observe-story`: Collapse superposition to determine final story points
- `adjust-probability`: Modify estimation probability during sprint

#### Dependency Teleporter
- `register-team`: Create teams with custom blocker capacity
- `register-dependency`: Track blockers with severity and descriptions
- `teleport-dependency`: Manually reassign blockers between teams
- `rotate-all-dependencies`: Trigger automatic rotation cycle
- `resolve-dependency`: Mark blockers as complete

## Technical Details

### Data Structures

**Story Map**
- Tracks min/max points, current probability, collapse state
- Sprint association and timestamp tracking
- Owner principal for authorization

**Criteria Map**
- Completion probability (0-100)
- Redefinition count and entropy level
- Active status and last update timestamp

**Dependencies Map**
- Blocker/blocked task relationships
- Team assignment with rotation history
- Severity levels and descriptive context

**Teams Map**
- Active blocker count and capacity limits
- Total resolved count for metrics
- Team lead authorization

### Security

- Owner-only access for story and criteria management
- Team lead authorization for capacity and status changes
- Dependency creator rights for resolution
- Admin-only rotation frequency updates

### Validation

All contracts pass `clarinet check` with proper:
- Error handling for invalid states
- Authorization checks on sensitive operations
- Boundary validation for numeric inputs
- State consistency enforcement

## Why This Matters

**Flexibility**: Stories maintain multiple point estimates until sprint end
**Fairness**: Automated blocker rotation prevents team burnout
**Transparency**: Complete on-chain audit trail of all changes
**Adaptability**: Dynamic criteria adjust to evolving requirements

## Testing

Contracts validated with:
- Syntax checking via `clarinet check`
- Data structure integrity verification
- Authorization logic validation

## Future Enhancements

- Cross-sprint quantum coherence
- Machine learning for optimal blocker distribution
- Integration with external project management tools
- Multi-dimensional estimation (time/complexity/risk)

## Impact

This system revolutionizes sprint planning by:
1. Embracing uncertainty rather than fighting it
2. Distributing pain points fairly across teams
3. Providing complete historical context
4. Enabling data-driven retrospectives
