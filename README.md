# Maritime Vessel Port Clearance System

A blockchain-based platform for coordinating customs clearance, cargo manifests, crew documentation, and port authority approvals for maritime vessels.

## Overview

The Maritime Vessel Port Clearance System streamlines the complex process of obtaining port clearance for vessels by managing all required documentation, approvals, and compliance checks on the blockchain. This ensures transparency, immutability, and efficient coordination between shipping companies, customs authorities, port officials, and other stakeholders.

## Key Features

### Vessel Registration & Management
- Register vessels with unique identifiers
- Store vessel specifications and documentation
- Track vessel clearance status in real-time
- Maintain historical clearance records

### Customs Documentation Processing
- Submit and verify customs declarations
- Validate cargo manifests and bill of lading
- Process duty calculations and payments
- Track documentation status

### Crew Documentation Verification
- Validate crew member credentials
- Verify visa and work permit requirements
- Maintain crew list and certifications
- Track crew changes and updates

### Port Authority Coordination
- Submit clearance applications
- Manage approval workflows
- Track berth assignments and scheduling
- Coordinate with multiple port authorities

### Cargo Manifest Management
- Register cargo details and classifications
- Verify dangerous goods declarations
- Track cargo movements and transfers
- Ensure compliance with international regulations

## Smart Contract Architecture

### Core Components

1. **Vessel Registry**: Maintains vessel information and ownership
2. **Clearance Coordinator**: Manages the clearance application workflow
3. **Document Vault**: Stores hashes of critical documentation
4. **Approval System**: Handles multi-party approvals from authorities
5. **Compliance Tracker**: Monitors regulatory requirements

## Use Cases

- **Shipping Companies**: Submit clearance applications and track approval status
- **Customs Authorities**: Review and approve customs documentation
- **Port Officials**: Coordinate berth assignments and vessel movements
- **Harbor Masters**: Monitor vessel compliance and safety requirements
- **Cargo Owners**: Track cargo status through port clearance process

## Technical Details

Built on Stacks blockchain using Clarity smart contracts for:
- Immutable record keeping
- Transparent approval processes
- Automated compliance checking
- Multi-signature authorization
- Audit trail generation

## Benefits

- **Efficiency**: Reduces clearance processing time
- **Transparency**: All stakeholders can track progress in real-time
- **Security**: Blockchain-based verification prevents fraud
- **Compliance**: Automated checks ensure regulatory adherence
- **Cost Reduction**: Eliminates paperwork and manual processing

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet for testing
- Understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Maritime-vessel-port-clearance

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Contract Functions

### Public Functions
- `register-vessel`: Register a new vessel in the system
- `submit-clearance-request`: Submit port clearance application
- `submit-customs-docs`: Upload customs documentation
- `verify-crew-documents`: Validate crew credentials
- `approve-clearance`: Port authority approval function
- `update-cargo-manifest`: Update or amend cargo details

### Read-Only Functions
- `get-vessel-info`: Retrieve vessel registration details
- `get-clearance-status`: Check current clearance status
- `get-pending-approvals`: List pending approval requests
- `verify-documentation`: Check document verification status

## Security Considerations

- Role-based access control for different stakeholders
- Multi-signature requirements for critical approvals
- Document hash verification for authenticity
- Time-locked functions for regulatory compliance
- Emergency pause functionality for authorities

## Future Enhancements

- Integration with international shipping databases
- Real-time weather and maritime condition updates
- Automated risk assessment and profiling
- Machine learning for fraud detection
- Mobile application for vessel operators

## Contributing

Contributions are welcome! Please follow the standard pull request process.

## License

This project is licensed under the MIT License.

## Support

For questions and support, please open an issue in the repository.
