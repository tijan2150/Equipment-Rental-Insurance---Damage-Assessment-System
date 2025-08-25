# Equipment Rental Insurance & Damage Assessment System

A comprehensive Clarity smart contract system for managing equipment rental insurance, damage assessment, and claim processing.

## System Overview

This system provides a complete solution for equipment rental insurance management, including:

- **Equipment Registry**: Track equipment condition, specifications, and maintenance history
- **Insurance Policies**: Manage coverage terms, premiums, and policy lifecycle
- **Rental Agreements**: Coordinate rental terms with insurance coverage
- **Damage Assessment**: Document and evaluate equipment damage with cost estimation
- **Claims Processing**: Handle insurance claims from damage assessment through payment

## Architecture

The system consists of five interconnected smart contracts:

### 1. Equipment Registry (`equipment-registry.clar`)
- Equipment registration and specification management
- Condition tracking and maintenance history
- Equipment valuation and depreciation

### 2. Insurance Manager (`insurance-manager.clar`)
- Policy creation and management
- Premium calculation and collection
- Coverage verification and limits

### 3. Rental Coordinator (`rental-coordinator.clar`)
- Rental agreement creation and management
- Integration with insurance coverage
- Rental status tracking

### 4. Damage Assessor (`damage-assessor.clar`)
- Damage documentation and assessment
- Repair cost estimation
- Damage severity classification

### 5. Claims Processor (`claims-processor.clar`)
- Insurance claim creation and processing
- Payment coordination and disbursement
- Claim status tracking and resolution

## Key Features

- **Preventive Maintenance Tracking**: Monitor equipment maintenance schedules to reduce risk
- **Automated Risk Assessment**: Calculate insurance premiums based on equipment condition and history
- **Transparent Damage Assessment**: Immutable damage documentation with cost estimates
- **Streamlined Claims Processing**: Automated claim validation and payment processing
- **Coverage Verification**: Real-time insurance coverage validation for rentals

## Data Types

- **Equipment**: ID, type, condition, value, maintenance history
- **Insurance Policy**: ID, coverage amount, premium, terms, status
- **Rental Agreement**: ID, equipment, renter, duration, insurance policy
- **Damage Report**: ID, equipment, severity, description, estimated cost
- **Insurance Claim**: ID, policy, damage report, amount, status

## Error Codes

- `ERR-NOT-AUTHORIZED (u100)`: Unauthorized access attempt
- `ERR-EQUIPMENT-NOT-FOUND (u101)`: Equipment does not exist
- `ERR-POLICY-NOT-FOUND (u102)`: Insurance policy does not exist
- `ERR-INVALID-INPUT (u103)`: Invalid input parameters
- `ERR-INSUFFICIENT-COVERAGE (u104)`: Insurance coverage insufficient
- `ERR-CLAIM-ALREADY-EXISTS (u105)`: Claim already filed for this damage
- `ERR-INVALID-STATUS (u106)`: Invalid status transition
- `ERR-PAYMENT-FAILED (u107)`: Payment processing failed

## Usage

1. **Register Equipment**: Add equipment to the registry with specifications and initial condition
2. **Create Insurance Policy**: Set up coverage terms and premium structure
3. **Create Rental Agreement**: Link equipment rental with insurance coverage
4. **Document Damage**: Record any equipment damage with detailed assessment
5. **Process Claims**: File and process insurance claims for covered damage

## Testing

The system includes comprehensive tests using Vitest covering:
- Equipment registration and management
- Insurance policy lifecycle
- Rental agreement coordination
- Damage assessment workflows
- Claims processing scenarios

## Security Considerations

- All functions include proper authorization checks
- Input validation prevents invalid state transitions
- Immutable damage documentation ensures transparency
- Coverage limits prevent over-insurance claims
  </Md>
