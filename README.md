# Workplace Injury Claims Administration

A blockchain-based workers compensation platform for managing injury reporting, medical treatment authorization, disability benefit calculations, and comprehensive claim resolution tracking.

## Overview

This system provides a decentralized solution for administering workplace injury claims with full transparency and immutability. It enables employers, employees, medical providers, and administrators to interact seamlessly throughout the entire workers compensation lifecycle.

## Features

### Injury Claim Management
- Submit and track workplace injury reports with detailed incident information
- Record injury classifications, body parts affected, and severity levels
- Maintain complete claim history with immutable timestamps
- Track claim status from initial report through final resolution

### Medical Treatment Authorization
- Request and approve medical treatment for injured workers
- Track authorized treatment providers and service types
- Monitor treatment costs and reimbursement status
- Maintain records of medical reports and treatment outcomes

### Benefit Calculations
- Calculate temporary disability benefits based on wage data
- Compute permanent disability ratings and corresponding benefits
- Track benefit payment schedules and distributions
- Handle benefit adjustments based on medical progress

### Return-to-Work Coordination
- Document modified duty assignments and restrictions
- Track work capacity assessments and rehabilitation progress
- Coordinate with employers on accommodation requirements
- Monitor successful return-to-work outcomes

### Claim Resolution Tracking
- Record claim settlements and closure details
- Track litigation status for disputed claims
- Maintain audit trails for all claim activities
- Generate compliance reports for regulatory requirements

## Smart Contract Architecture

### Core Functions

**Claim Submission**
- `submit-claim`: File new workplace injury claim
- `update-claim-status`: Modify claim processing status
- `add-claim-notes`: Append documentation to claims

**Treatment Authorization**
- `authorize-treatment`: Approve medical services
- `submit-treatment-report`: Record treatment outcomes
- `update-treatment-cost`: Track medical expenses

**Benefit Management**
- `calculate-temp-disability`: Compute temporary disability payments
- `calculate-perm-disability`: Compute permanent disability awards
- `record-payment`: Log benefit distributions

**Work Status**
- `document-work-restrictions`: Record medical limitations
- `update-return-to-work`: Track work resumption progress
- `close-claim`: Finalize resolved claims

### Data Structures

**Claim Record**
- Employee and employer identification
- Injury date, location, and description
- Body parts affected and injury severity
- Current claim status and resolution details

**Treatment Authorization**
- Provider information and service types
- Authorization dates and cost limits
- Treatment outcomes and medical reports

**Benefit Calculations**
- Wage information and disability ratings
- Benefit amounts and payment schedules
- Total compensation paid

**Work Status**
- Restrictions and accommodations
- Modified duty assignments
- Return-to-work dates and outcomes

## Technical Requirements

- Clarinet CLI for development and testing
- Stacks blockchain for deployment
- STX tokens for transaction fees

## Installation

```bash
# Clone the repository
git clone <repository-url>
cd Workplace-injury-claims-administration

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Usage

### Development

```bash
# Create new contract
clarinet contract new <contract-name>

# Check contracts
clarinet check

# Run console
clarinet console
```

### Testing

```bash
# Run all tests
npm test

# Run specific test
npm test -- <test-file>
```

## Security Considerations

- Only authorized administrators can modify claim statuses
- Treatment authorizations require proper medical provider credentials
- Benefit calculations are transparent and verifiable
- All claim modifications maintain complete audit trails
- Privacy protections for sensitive medical information

## Compliance

This system is designed to support compliance with:
- State workers compensation regulations
- HIPAA privacy requirements
- OSHA injury reporting standards
- Insurance industry standards

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For questions or issues, please open a GitHub issue or contact the development team.
