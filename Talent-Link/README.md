# SkillChain - Decentralized Professional Competency Verification Platform

A comprehensive blockchain-based ecosystem for transparent skill validation, peer-to-peer competency assessment, and decentralized professional certification built on the Stacks blockchain for immutable credential verification.

## Overview

SkillChain provides a decentralized platform where professionals can validate their skills through peer assessment, eliminating the need for centralized certification authorities. The platform uses blockchain technology to ensure transparency, immutability, and trust in the certification process.

## Key Features

- **Decentralized Skill Certification**: Peer-to-peer assessment system without central authorities
- **Reputation-Based Evaluation**: Dynamic reputation system that rewards accurate assessments
- **Transparent Process**: All assessments and certifications are recorded on-chain
- **Consensus Mechanism**: Multiple evaluators ensure assessment reliability
- **Domain Expertise Tracking**: Specialized reputation scores for different skill areas

## System Parameters

- **Minimum Evaluators Required**: 3 evaluators per assessment
- **Passing Score Threshold**: 70 points out of 100
- **Maximum Evaluators Allowed**: 20 evaluators per assessment
- **Consensus Variance Limit**: 15 points deviation for consensus determination
- **Reputation Rewards**: +2 points for consensus assessments, -5 points for outliers

## Core Components

### User Management
- Professional user profiles with activity status and certification history
- Global reputation tracking across all assessments
- Skill-specific domain expertise measurement

### Skill Definition System
- Comprehensive skill catalog with detailed descriptions
- Categorized skill domains for organized assessment
- Customizable passing score requirements per skill

### Assessment Workflow
- Multi-evaluator assessment sessions
- Real-time score collection and analysis
- Statistical variance calculation for consensus determination
- Automated reputation updates based on assessment quality

## Public Functions

### User Registration

#### `join-skillchain-platform()`
Registers a new user on the platform.

**Returns**: Success confirmation or error if user already exists

### Skill Management

#### `create-new-skill-definition(skill-name, skill-description, passing-score, category-type)`
Creates a new skill definition in the system (owner-only function).

**Parameters**:
- `skill-name`: Name of the skill (max 50 characters)
- `skill-description`: Detailed description (max 200 characters)
- `passing-score`: Required score for certification
- `category-type`: Skill category classification (max 50 characters)

**Access**: Contract owner only

### Assessment Functions

#### `begin-skill-assessment(skill-id)`
Initiates a new skill assessment session for the calling user.

**Parameters**:
- `skill-id`: Unique identifier of the skill to assess

**Requirements**: User must be registered and skill must exist

#### `provide-skill-evaluation(skill-id, candidate-principal, assessment-score)`
Submits an evaluation score for a candidate's skill assessment.

**Parameters**:
- `skill-id`: Skill being assessed
- `candidate-principal`: User being evaluated
- `assessment-score`: Score from 0-100

**Requirements**: 
- Evaluator must be registered
- Cannot evaluate own skills
- Maximum 20 evaluators per assessment

#### `finalize-skill-certification(skill-id)`
Completes the assessment process and determines certification outcome.

**Parameters**:
- `skill-id`: Skill assessment to finalize

**Requirements**: Minimum of 3 evaluators must have participated

## Read-Only Functions

### `get-user-profile-information(user-principal)`
Retrieves complete user profile data including reputation and assessment history.

### `get-skill-definition-details(skill-id)`
Returns detailed information about a specific skill definition.

### `get-assessment-session-status(skill-id, candidate-principal)`
Provides current status of an ongoing or completed assessment session.

### `get-current-evaluator-count(skill-id, candidate-principal)`
Returns the number of evaluators who have participated in an assessment.

### `get-user-global-reputation(user-principal)`
Retrieves a user's overall reputation score across all domains.

### `get-user-skill-specific-reputation(user-principal, skill-id)`
Returns reputation score for a specific skill domain.

### `get-comprehensive-assessment-analytics(skill-id, candidate-principal)`
Provides detailed analytics for a specific assessment session.

## Reputation System

The platform employs a sophisticated reputation mechanism:

### Global Reputation
- Increases by 2 points for assessments within consensus range
- Decreases by 5 points for outlier assessments
- Tracks total assessments given and outlier count

### Domain-Specific Reputation
- Separate reputation scores for each skill area
- Rewards consistent, accurate evaluations in specific domains
- Enables expertise-based evaluator selection

### Consensus Determination
- Assessments within 15 points of the average are considered consensus
- Statistical variance calculation identifies assessment quality
- Automatic reputation adjustments based on consensus participation

## Data Structures

### Professional User Profiles
- Active membership status
- List of certified skills (up to 20)
- Global reputation points
- Assessment participation statistics

### Skill Domain Expertise
- Domain-specific reputation scores
- Assessment count per skill area
- Consensus assessment tracking

### Assessment Sessions
- Evaluator assignments and scores
- Certification status and timing
- Statistical analysis data

## Error Handling

The contract includes comprehensive error handling with specific error codes:

- `ERR-UNAUTHORIZED-ACCESS`: Insufficient permissions
- `ERR-USER-ALREADY-EXISTS`: Duplicate registration attempt
- `ERR-USER-NOT-REGISTERED`: Action requires registration
- `ERR-INSUFFICIENT-EVALUATORS`: Not enough evaluators for completion
- `ERR-ASSESSMENT-IN-PROGRESS`: Assessment already active
- `ERR-EVALUATOR-LIMIT-EXCEEDED`: Too many evaluators assigned
- `ERR-INVALID-SCORE-RANGE`: Score outside valid range
- `ERR-SKILL-NOT-FOUND`: Referenced skill doesn't exist
- `ERR-INVALID-INPUT-DATA`: Input validation failure

## Usage Examples

### Registering as a User
```clarity
(contract-call? .skillchain join-skillchain-platform)
```

### Starting a Skill Assessment
```clarity
(contract-call? .skillchain begin-skill-assessment u1)
```

### Providing an Evaluation
```clarity
(contract-call? .skillchain provide-skill-evaluation u1 'SP123...ABC u85)
```

### Checking Assessment Status
```clarity
(contract-call? .skillchain get-assessment-session-status u1 'SP123...ABC)
```

## Security Considerations

- Only contract owner can create new skill definitions
- Users cannot evaluate their own skills
- Maximum limits prevent spam and resource exhaustion
- Input validation ensures data integrity
- Reputation system discourages malicious behavior

## Technical Requirements

- **Blockchain**: Stacks blockchain
- **Language**: Clarity smart contract language
- **Dependencies**: None (self-contained contract)