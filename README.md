# 🌱 Fair Trade Verification System

A comprehensive blockchain-based solution for tracing and verifying ethical practices in global supply chains using Stacks blockchain and Clarity smart contracts.

## 🚀 Overview

The Fair Trade Verification System enables:
- ✅ Producer registration and product tracking
- 🔍 Third-party verification of ethical practices
- 📜 Certification management and validation
- 💰 Fee-based verification incentives
- 📊 Reputation scoring for producers

## 🏗️ Contract Features

### Core Functionality
- **Producer Registration**: Register producers with location and contact details
- **Product Tracking**: Add products with origin, harvest date, and pricing
- **Verification System**: Pay-to-verify model with scoring mechanism
- **Certification Management**: Issue, track, and revoke certifications
- **Reputation System**: Dynamic scoring based on verifications

### Supported Certifications
- 🌱 Fair Trade Certified
- 🌿 Organic Certified  
- 🌍 Carbon Neutral

## 📋 Usage Instructions

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing

### Setup
```bash
# Clone the repository
git clone <your-repo-url>
cd Fair-Trade-Verification-System

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### 👩‍🌾 Producer Registration
```clarity
;; Register as a producer
(contract-call? .Fair-Trade-Verification-sys register-producer "Green Farm Co" "Costa Rica, Central Valley")
```

### 📦 Product Registration
```clarity
;; Register a new product
(contract-call? .Fair-Trade-Verification-sys register-product 
  "COFFEE-001" 
  "Premium Arabica" 
  "Coffee" 
  "Costa Rica" 
  u1640995200 ;; harvest date
  u50000 ;; price per unit in microSTX
  u1000 ;; units available
)
```

### 🔍 Product Verification
```clarity
;; Verify a product (requires verification fee)
(contract-call? .Fair-Trade-Verification-sys verify-product 
  "COFFEE-001" 
  "fair-trade" 
  u85 ;; score (>= 80 triggers certification)
  "Excellent working conditions and fair wages confirmed"
)
```

### 📜 Certification Management
```clarity
;; Add certification
(contract-call? .Fair-Trade-Verification-sys add-certification 
  "CERT-001" 
  "COFFEE-001" 
  "fair-trade" 
  u1672531200 ;; expiry date
  0x1234567890abcdef ;; verification hash
)
```

## 🔍 Read-Only Functions

### Check Producer Status
```clarity
(contract-call? .Fair-Trade-Verification-sys get-producer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Get Product Details
```clarity
(contract-call? .Fair-Trade-Verification-sys get-product "COFFEE-001")
```

### Check Verification Status
```clarity
(contract-call? .Fair-Trade-Verification-sys is-product-verified "COFFEE-001")
```

### Get Producer Reputation
```clarity
(contract-call? .Fair-Trade-Verification-sys get-producer-reputation 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## 💰 Fee Structure

- **Verification Fee**: 1 STX (1,000,000 microSTX) per verification
- **Automatic Certification**: Products scoring ≥ 80 get automatically certified
- **Fee Collection**: Contract owner can withdraw collected fees

## 🎯 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 1001 | `err-not-authorized` | Unauthorized operation |
| 1002 | `err-product-not-found` | Product doesn't exist |
| 1003 | `err-invalid-producer` | Producer not registered or invalid |
| 1004 | `err-already-verified` | Product already verified |
| 1005 | `err-invalid-certification` | Invalid certification |
| 1006 | `err-expired-certification` | Certification has expired |
| 1007 | `err-insufficient-balance` | Insufficient STX balance |

## 🧪 Testing

Run the test suite:
```bash
clarinet test
```

## 🔧 Development

### Contract Structure
- **Constants**: Error codes and contract owner
- **Data Variables**: Global state (fees, totals, balances)
- **Maps**: Producers, products, certifications, verifications
- **Public Functions**: Core contract interactions
- **Read-Only Functions**: Data queries
- **Private Functions**: Internal utilities

### Key Design Patterns
- ✅ Access control with owner-only functions
- 💰 Fee-based verification model
- 🏆 Reputation system with scoring
- 📊 Automatic certification based on verification scores

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Run `clarinet check` to validate
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## 🌟 Roadmap

- [ ] Multi-language support for product descriptions
- [ ] Integration with IoT devices for automated tracking
- [ ] NFT representation of certificates
- [ ] Cross-chain compatibility
- [ ] Mobile app integration

---

Built with ❤️ for ethical trade and transparency
