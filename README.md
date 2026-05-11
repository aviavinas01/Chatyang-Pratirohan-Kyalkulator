# Lightning Risk Assessment Calculator

A professional-grade Flutter application for lightning risk assessment in full compliance with **IEC 62305-2** international standards. Built for engineers and safety professionals who need accurate, auditable calculations and exportable reports.

---

## Overview

This application implements the complete risk assessment methodology defined in IEC 62305-2, covering collection area calculations, dangerous event probabilities, risk component analysis, and total risk evaluation across all four risk types (R1–R4). All calculations run locally with no external dependencies.

---

## Features

- Full IEC 62305-2 compliance
- Comprehensive risk assessment: R1, R2, R3, R4
- Professional PDF report generation
- Automatic protection level determination
- Responsive layout for mobile, tablet, and desktop
- Detailed calculation breakdown with intermediate values
- Collection area and risk component analysis

---

## Architecture

The project follows Clean Architecture with strict separation of concerns across four layers:

```
lib/
├── core/           # Constants, utilities, helpers
├── data/           # Data models
├── domain/         # Business logic (calculators, services)
└── presentation/   # UI components (screens, widgets)
```

For detailed architecture documentation, refer to [REFACTORING_GUIDE.md](REFACTORING_GUIDE.md).

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0 <4.0.0`
- Dart SDK
- Android Studio or VS Code
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/aviavinas01/lightning-risk-assessment-calculator.git
cd lightning-risk-assessment-calculator

# Install dependencies
flutter pub get

# Run the application
flutter run
```

### Production Builds

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release

# Windows
flutter build windows --release

# Web
flutter build web --release
```

---

## Usage

### Workflow

1. **Structure Parameters** — Enter dimensions (L × W × H), location factor, construction material, and lightning flash density (NG).
2. **Protection Systems** — Configure LPS class, SPD protection level, and shielding.
3. **Line Parameters** — Define power and telecom line configuration, installation type, and shielding.
4. **Safety Parameters** — Set fire protection measures, touch voltage protection, and floor surface material.
5. **Risk Calculation** — View real-time results with full risk component breakdown.
6. **Export** — Generate and share a PDF report.

### Example

```dart
import 'package:lightning_risk_assessment/domain/services/risk_calculator_service.dart';
import 'package:lightning_risk_assessment/data/models/zone_parameters.dart';

final params = ZoneParameters(
  length: 15.0,
  width: 20.0,
  height: 6.0,
  locationFactorKey: 'Isolated Structure (Within a distance of 3H)',
  lightningFlashDensity: 8.0,
  environmentalFactorKey: 'Rural',
  // ... additional parameters
);

final service = RiskCalculatorService();
final result = await service.calculateRisk(params);

print('R1 (Loss of human life): ${result.formattedR1}');
print('Protection required: ${result.protectionRequired}');
print('Protection level: ${result.protectionLevel}');
```

---

## IEC 62305-2 Implementation

### Collection Areas

| Symbol | Description |
|--------|-------------|
| AD | Flashes to structure |
| AM | Flashes near structure |
| AL | Flashes to incoming lines |
| AI | Flashes near incoming lines |
| ADJ | Flashes to adjacent structure |

### Number of Dangerous Events

| Symbol | Description |
|--------|-------------|
| ND | Flashes to structure |
| NM | Flashes near structure |
| NL | Flashes to lines |
| NI | Flashes near lines |
| NDJ | Flashes to adjacent structure |

### Probability of Damage

| Symbol | Description |
|--------|-------------|
| PA | Injury to living beings (structure) |
| PB | Physical damage (structure) |
| PC | System failure (structure) |
| PM | System failure (near structure) |
| PU | Injury to living beings (lines) |
| PV | Physical damage (lines) |
| PW | System failure (lines) |
| PZ | System failure (near lines) |

### Risk Components

| Symbol | Description |
|--------|-------------|
| RA | Risk of injury (structure) |
| RB | Risk of physical damage (structure) |
| RC | Risk of system failure (structure) |
| RM | Risk of system failure (near structure) |
| RU | Risk of injury (lines) |
| RV | Risk of physical damage (lines) |
| RW | Risk of system failure (lines) |
| RZ | Risk of system failure (near lines) |

### Total Risks

| Symbol | Description |
|--------|-------------|
| R1 | Loss of human life |
| R2 | Loss of service to public |
| R3 | Loss of cultural heritage |
| R4 | Economic loss |

---

## Code Organization

### Core Layer (`lib/core/`)

- `iec_standards/` — IEC 62305-2 standard factors and thresholds
- `app_constants.dart` — Application-level constants
- `calculation_constants.dart` — Calibration and precision factors
- `calculation_helpers.dart` — Reusable calculation functions
- `validators.dart` — Input validation
- `formatters.dart` — Data formatting utilities

### Data Layer (`lib/data/`)

- `zone_parameters.dart` — Input parameters model
- `risk_result.dart` — Calculation results model

### Domain Layer (`lib/domain/`)

- `collection_area_calculator.dart` — Collection area calculations
- `dangerous_events_calculator.dart` — Dangerous events calculations
- `probability_calculator.dart` — Probability calculations
- `risk_component_calculator.dart` — Risk component calculations
- `risk_calculator_service.dart` — Main orchestration service
- `pdf_generator_service.dart` — PDF export service

### Presentation Layer (`lib/presentation/`)

- `home_screen.dart` — Main tabbed application screen
- `forms/risk_assessment_form.dart` — Input form
- `results/results_display.dart` — Results display
- `common/` — Reusable UI components

---

## Testing

```bash
# Run all tests
flutter test

# Run a specific test file
flutter test test/calculator_test.dart

# Run with coverage
flutter test --coverage
```

### Test Structure

```
test/
├── unit/
│   ├── calculators/        # Calculator unit tests
│   ├── services/           # Service unit tests
│   └── utils/              # Utility function tests
├── widget/                 # Widget tests
└── integration/            # Integration tests
```

---

## Performance

| Metric | Target |
|--------|--------|
| Complete assessment | < 500 ms |
| Memory usage | < 100 MB |
| Application startup | < 2 s |
| PDF generation | < 3 s |

---

## Data Privacy

All calculations are performed locally on-device. No data is transmitted to external servers, and there is no user tracking or analytics. The application is fully functional offline.

---

## Known Limitations

- R2, R3, and R4 calculations are currently placeholders — planned for v2.1.
- Multi-zone assessment is not yet implemented — planned for v2.2.

---

## Contributing

1. Fork the repository.
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Follow the coding standards in [REFACTORING_GUIDE.md](REFACTORING_GUIDE.md).
4. Write unit tests for any new business logic.
5. Commit your changes: `git commit -m 'Add your feature'`
6. Push and open a Pull Request.

### Coding Standards

- Follow the official Dart/Flutter style guide.
- Use descriptive, unambiguous variable names.
- Document all public APIs.
- Keep functions small and single-purpose.
- Use `const` constructors wherever possible.

---

## Changelog

### v2.0.0 — October 2025
- Complete code refactoring for long-term maintainability
- Modular calculator architecture
- Comprehensive documentation
- Performance optimizations
- Expanded test coverage

### v1.0.0
- Initial release
- IEC 62305-2 calculation engine
- PDF report generation
- Mobile and desktop support

---

## Support

| Channel | Details |
|---------|---------|
| Email | [EMAIL_ADDRESS] |
| Bug Reports | [GitHub Issues](https://github.com/aviavinas01/lightning-risk-assessment-calculator/issues) |
| Documentation | [Project Wiki](https://github.com/aviavinas01/lightning-risk-assessment-calculator/wiki) |

---

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

---

## References

1. IEC 62305-2:2010 — Protection against lightning: Risk management
2. IEC 62305-1:2010 — Protection against lightning: General principles
3. IEC 62305-3:2010 — Protection against lightning: Physical damage to structures and life hazard
4. IEC 62305-4:2010 — Protection against lightning: Electrical and electronic systems within structures