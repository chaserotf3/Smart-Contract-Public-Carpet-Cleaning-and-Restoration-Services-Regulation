# Smart Contract Public Carpet Cleaning and Restoration Services Regulation

## Overview

This system provides a comprehensive regulatory framework for carpet cleaning and restoration services through five interconnected smart contracts. The system ensures proper certification, licensing, safety compliance, and insurance coordination for professional cleaning and restoration companies.

## System Architecture

### Core Contracts

1. **Carpet Cleaning Certification Contract** (`carpet-certification.clar`)
    - Issues and manages permits for professional carpet and upholstery cleaning services
    - Tracks certification levels, expiration dates, and renewal requirements
    - Maintains service quality ratings and customer feedback

2. **Water Damage Restoration Licensing Contract** (`water-restoration-licensing.clar`)
    - Manages licenses for flood and water damage cleanup companies
    - Tracks emergency response capabilities and equipment certifications
    - Monitors response times and service completion rates

3. **Mold Remediation Oversight Contract** (`mold-remediation-oversight.clar`)
    - Regulates specialized services for mold removal and prevention
    - Ensures proper containment and removal procedures
    - Tracks health and safety compliance records

4. **Chemical Safety Compliance Contract** (`chemical-safety-compliance.clar`)
    - Ensures proper use and storage of cleaning chemicals and solvents
    - Manages safety data sheets and handling certifications
    - Monitors environmental compliance and disposal procedures

5. **Insurance Claim Coordination Contract** (`insurance-coordination.clar`)
    - Facilitates communication between restoration companies and insurance providers
    - Tracks claim processing status and documentation requirements
    - Manages approved vendor networks and payment processing

## Key Features

- **Decentralized Regulation**: No single point of failure in regulatory oversight
- **Transparent Compliance**: All certifications and violations are publicly auditable
- **Automated Renewals**: Smart contract automation for license and permit renewals
- **Quality Assurance**: Built-in rating and feedback systems
- **Emergency Response**: Priority handling for water damage and mold emergencies
- **Insurance Integration**: Streamlined claim processing and vendor verification

## Data Structures

### Certification Levels
- `BASIC`: Standard carpet cleaning services
- `ADVANCED`: Specialized upholstery and delicate fabric cleaning
- `COMMERCIAL`: Large-scale commercial cleaning operations
- `EMERGENCY`: 24/7 emergency response services

### License Types
- `WATER-DAMAGE`: General water damage restoration
- `FLOOD-RESPONSE`: Emergency flood cleanup
- `STRUCTURAL-DRYING`: Specialized structural drying services
- `CONTENT-RESTORATION`: Personal property restoration

### Compliance Statuses
- `COMPLIANT`: Meets all regulatory requirements
- `WARNING`: Minor violations requiring attention
- `SUSPENDED`: Temporary suspension pending corrections
- `REVOKED`: License/permit permanently revoked

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Basic understanding of Clarity smart contracts

### Installation
\`\`\`bash
git clone <repository-url>
cd carpet-cleaning-regulation
npm install
clarinet check
\`\`\`

### Running Tests
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Registering a Carpet Cleaning Service
\`\`\`clarity
(contract-call? .carpet-certification register-service
"Clean Pro Services"
"123 Main St"
"ADVANCED")
\`\`\`

### Applying for Water Damage License
\`\`\`clarity
(contract-call? .water-restoration-licensing apply-license
"Rapid Restore LLC"
"FLOOD-RESPONSE"
u24)
\`\`\`

### Reporting Chemical Safety Compliance
\`\`\`clarity
(contract-call? .chemical-safety-compliance update-compliance
u1001
"2024-safety-audit.pdf"
true)
\`\`\`

## Regulatory Framework

### Certification Requirements
- Proof of insurance coverage
- Employee background checks
- Equipment safety inspections
- Continuing education credits
- Customer satisfaction ratings above 4.0/5.0

### Renewal Process
- Annual renewal required for all permits and licenses
- Late renewal penalties apply after 30-day grace period
- Automatic suspension after 90 days without renewal
- Re-application required after 1 year of suspension

### Violation Handling
- Warning system for minor infractions
- Mandatory corrective action plans
- Progressive penalties for repeat violations
- Public disclosure of serious violations

## Security Considerations

- All sensitive data is hashed before storage
- Multi-signature requirements for administrative functions
- Time-locked contract upgrades with community governance
- Regular security audits and penetration testing

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
