PeaceProof is a blockchain-based immutable reporting infrastructure designed to document and preserve evidence of human rights violations and conflict incidents. By leveraging the permanence and transparency of blockchain technology, PeaceProof creates an uncensorable archive where journalists, activists, humanitarian organizations, and witnesses can submit verified incident reports that cannot be altered or deleted.

## Purpose

In conflict zones and regions where human rights are threatened, documentation is critical for accountability, justice, and historical record. Traditional reporting mechanisms are vulnerable to:

- Censorship and manipulation
- Data loss through infrastructure destruction
- Political pressure to alter or delete records
- Lack of transparency in verification processes

PeaceProof addresses these challenges by providing:

- **Immutability**: Once submitted, reports cannot be modified or erased
- **Transparency**: All verification and status updates are publicly auditable
- **Decentralization**: No single authority controls the data
- **Permanence**: Evidence survives beyond temporary political regimes

## Features

### Report Submission
- Witnesses and organizations can submit detailed incident reports
- Each report includes location coordinates, timestamps, severity levels, and evidence hashes
- Reports are assigned unique IDs and permanently recorded

### Verification System
- Designated verifiers can authenticate and validate submitted reports
- Multi-stage verification process ensures credibility
- Verification status is transparently tracked on-chain

### Category Classification
- Reports are organized by violation type (violence, displacement, censorship, etc.)
- Severity levels help prioritize urgent situations
- Geographic data enables spatial analysis of patterns

### Evidence Integrity
- IPFS hashes link to supporting media and documentation
- Original evidence remains tamper-proof
- Chain of custody preserved for legal proceedings

### Access Control
- Reporter anonymity protection through optional identification
- Verifier authorization system prevents abuse
- Transparent governance for system updates

## Use Cases

- **International Organizations**: Document systematic violations for tribunals and UN reporting
- **Investigative Journalists**: Build verifiable databases for investigative stories
- **Human Rights NGOs**: Create permanent records for advocacy and litigation
- **Academic Research**: Analyze conflict patterns with reliable longitudinal data
- **Legal Proceedings**: Provide authenticated evidence chains for prosecutions

## Technical Architecture

PeaceProof is implemented as a Clarity smart contract on the Stacks blockchain, ensuring Bitcoin-level security and finality. The system maintains:

- Report registry with full incident metadata
- Verification tracking and status management  
- Statistical aggregation for analysis
- Authorization controls for system integrity

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
git clone <repository-url>
cd peace-proof
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
clarinet test
```

### Deployment

Deploy to testnet:
```bash
clarinet deploy --testnet
```

## Contract Functions

### Public Functions
- `submit-report`: Create new incident report
- `verify-report`: Verify existing report (verifiers only)
- `update-report-status`: Change report status
- `add-verifier`: Authorize new verifier (contract owner only)
- `remove-verifier`: Revoke verifier authorization
- `increment-evidence-count`: Add evidence to existing report

### Read-Only Functions
- `get-report`: Retrieve full report details
- `get-report-count`: Total number of reports
- `get-reports-by-category`: Filter by violation type
- `get-reports-by-severity`: Filter by severity level
- `get-reports-by-location`: Geographic filtering
- `is-verifier`: Check authorization status
- `get-verifier-stats`: Retrieve verifier activity

## Data Privacy

PeaceProof balances transparency with protection:
- Witness identities can be anonymized
- Sensitive evidence stored off-chain via IPFS
- Only metadata and hashes recorded on-chain
- Geographic precision adjustable for safety

## Contributing

Contributions are welcome from developers, human rights experts, and security researchers. Please review contribution guidelines before submitting pull requests.

## License

MIT License - Open source for maximum accessibility and trust

## Contact

For security concerns or partnership inquiries, contact the maintainers through established channels.

---

*Built with Clarity on Stacks - Secured by Bitcoin*
