import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/risk_calculator_service.dart';
import '../models/zone_parameters.dart';
import '../models/risk_result.dart';
import '../models/risk_factors.dart';

class ModernRiskForm extends StatefulWidget {
  final Function(RiskResult, ZoneParameters) onRiskCalculated;
  final VoidCallback onCalculationStarted;
  final bool isCalculating;

  const ModernRiskForm({
    super.key,
    required this.onRiskCalculated,
    required this.onCalculationStarted,
    required this.isCalculating,
  });

  @override
  State<ModernRiskForm> createState() => _ModernRiskFormState();
}

class _ModernRiskFormState extends State<ModernRiskForm> {
  final _formKey = GlobalKey<FormState>();
  final _calculatorService = RiskCalculatorService();
  late Map<String, dynamic> _formData;
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isNavigating = false; // Flag to prevent rapid clicks
  static const int _totalSteps =
      6; // Structure, Lines, Economic, Zones, Cost-Benefit, Review

  @override
  void initState() {
    super.initState();
    _initializeFormData();
    // Calculate initial values
    // Calculations moved to post-frame callback to avoid initialization errors
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _calculateCollectionAreas() {
    try {
      // Get current form values
      double length = _formData['length']?.toDouble() ?? 0.0;
      double width = _formData['width']?.toDouble() ?? 0.0;
      double height = _formData['height']?.toDouble() ?? 0.0;
      double adjLength = _formData['adjLength']?.toDouble() ?? 0.0;
      double adjWidth = _formData['adjWidth']?.toDouble() ?? 0.0;
      double adjHeight = _formData['adjHeight']?.toDouble() ?? 0.0;
      double lengthPowerLine = _formData['lengthPowerLine']?.toDouble() ?? 0.0;
      double lengthTlcLine = _formData['lengthTlcLine']?.toDouble() ?? 0.0;

      // Create a minimal ZoneParameters object for calculations
      // We only need the dimensions for collection area calculations
      ZoneParameters tempParams = ZoneParameters(
        length: length,
        width: width,
        height: height,
        locationFactorKey: _formData['locationFactorKey']?.toString() ??
            'Isolated Structure (Within a distance of 3H)',
        lightningFlashDensity:
            _formData['lightningFlashDensity']?.toDouble() ?? 15.0,
        environmentalFactorKey:
            _formData['environmentalFactorKey']?.toString() ?? 'Suburban',
        lpsStatus: _formData['lpsStatus']?.toString() ??
            'Structure is not Protected by an LPS',
        constructionMaterial: _formData['constructionMaterial']?.toString() ??
            'Masonry, brick, concrete',
        meshWidth1: _formData['meshWidth1']?.toDouble() ?? 0.0,
        meshWidth2: _formData['meshWidth2']?.toDouble() ?? 0.0,
        equipotentialBonding:
            _formData['equipotentialBonding']?.toString() ?? 'No SPD',
        spdProtectionLevel: _formData['spdProtectionLevel']?.toString() ??
            'No coordinated SPD system',
        lengthPowerLine: lengthPowerLine,
        installationPowerLine:
            _formData['installationPowerLine']?.toString() ?? 'Overhead Line',
        lineTypePowerLine: _formData['lineTypePowerLine']?.toString() ??
            'Low-Voltage Power, TLC or data line',
        powerShielding: _formData['powerShielding']?.toString() ??
            'Unshielded overhead line',
        powerShieldingFactorKs1:
            _formData['powerShieldingFactorKs1']?.toDouble() ?? 0.0,
        spacingPowerLine: _formData['spacingPowerLine']?.toDouble() ?? 0.0,
        powerTypeCT: _formData['powerTypeCT']?.toString() ?? '',
        lengthTlcLine: lengthTlcLine,
        installationTlcLine:
            _formData['installationTlcLine']?.toString() ?? 'Overhead Line',
        lineTypeTlcLine: _formData['lineTypeTlcLine']?.toString() ??
            'Low-Voltage Power, TLC or data line',
        tlcShielding:
            _formData['tlcShielding']?.toString() ?? 'Unshielded overhead line',
        tlcShieldingFactorKs1:
            _formData['tlcShieldingFactorKs1']?.toDouble() ?? 0.0,
        spacingTlcLine: _formData['spacingTlcLine']?.toDouble() ?? 0.0,
        teleTypeCT: _formData['teleTypeCT']?.toString() ?? '',
        adjLength: adjLength,
        adjWidth: adjWidth,
        adjHeight: adjHeight,
        adjLocationFactor: _formData['adjLocationFactor']?.toString() ??
            'Isolated Structure (Within a distance of 3H)',
        reductionFactorRT: _formData['reductionFactorRT']?.toDouble() ?? 0.0,
        lossTypeLT: _formData['lossTypeLT']?.toString() ?? 'All types',
        exposureTimeTZ: _formData['exposureTimeTZ']?.toDouble() ?? 8760.0,
        exposedPersonsNZ: _formData['exposedPersonsNZ']?.toDouble() ?? 0.0,
        totalPersonsNT: _formData['totalPersonsNT']?.toDouble() ?? 0.0,
        shockProtectionPTA: _formData['shockProtectionPTA']?.toString() ??
            'No protection measures',
        shockProtectionPTU: _formData['shockProtectionPTU']?.toString() ??
            'No protection measure',
        fireProtection:
            _formData['fireProtection']?.toString() ?? 'No measures',
        fireRisk: _formData['fireRisk']?.toString() ?? 'Fire(Ordinary)',
      );

      // Calculate collection areas using the calculator service
      double ad = _calculatorService.calculateAD(tempParams);
      double am = _calculatorService.calculateAM(tempParams);
      double alp = _calculatorService.calculateALP(tempParams);
      double alt = _calculatorService.calculateALT(tempParams);
      double aip = _calculatorService.calculateAIP(tempParams);
      double ait = _calculatorService.calculateAIT(tempParams);
      double adjp = _calculatorService.calculateADJP(tempParams);
      double adjt = _calculatorService.calculateADJT(tempParams);

      // Update form data with calculated values
      _formData['collectionAreaAD'] = ad;
      _formData['collectionAreaAM'] = am;
      _formData['collectionAreaALP'] = alp;
      _formData['collectionAreaALT'] = alt;
      _formData['collectionAreaAIP'] = aip;
      _formData['collectionAreaAIT'] = ait;
      _formData['collectionAreaADJP'] = adjp;
      _formData['collectionAreaADJT'] = adjt;

      // For backward compatibility, also set ADJ as the sum of ADJP and ADJT
      _formData['collectionAreaADJ'] = adjp + adjt;
    } catch (e) {
      print('Error calculating collection areas: $e');
      // Fallback to zero if calculation fails
      _formData['collectionAreaAD'] = 0.0;
      _formData['collectionAreaAM'] = 0.0;
      _formData['collectionAreaALP'] = 0.0;
      _formData['collectionAreaALT'] = 0.0;
      _formData['collectionAreaAIP'] = 0.0;
      _formData['collectionAreaAIT'] = 0.0;
      _formData['collectionAreaADJP'] = 0.0;
      _formData['collectionAreaADJT'] = 0.0;
      _formData['collectionAreaADJ'] = 0.0;
    }

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  void _calculateTotalPersons() {
    double totalPersons = 0.0;

    // Get total number of zones
    double totalZones = _formData['totalZones']?.toDouble() ?? 0.0;

    // Sum up persons in all zones and calculate np for each zone
    for (int i = 0; i < totalZones.toInt(); i++) {
      String zoneKey = 'personsZone$i';
      double personsInZone = _formData[zoneKey]?.toDouble() ?? 0.0;
      totalPersons += personsInZone;

      // Calculate np (people in danger) for this zone
      _calculateZoneNP(i, personsInZone, totalPersons);
    }

    // Update form data
    _formData['totalPersons'] = totalPersons;

    // Recalculate risk parameters when person counts change
    _calculateRiskParameters();

    // Debug print
    print('Calculating total persons: zones=$totalZones, total=$totalPersons');

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  void _calculateZoneNP(
      int zoneIndex, double personsInZone, double totalPersons) {
    String zoneKey = 'zone$zoneIndex';

    // Initialize zoneParameters if it doesn't exist
    if (_formData['zoneParameters'] == null) {
      _formData['zoneParameters'] = <String, Map<String, dynamic>>{};
    }

    // Initialize zone parameters if they don't exist
    if (!_formData['zoneParameters'].containsKey(zoneKey)) {
      _formData['zoneParameters'][zoneKey] = {
        'rt': 'Asphalt, linoleum, wood',
        'PTA': 'No protection measures',
        'PTU': 'No protection measure',
        'rf': 'Fire(Ordinary)',
        'rp': 'No measures',
        'KS2': 1.0,
        'KS3_power':
            'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
        'PSPD_power': 'No coordinated SPD system',
        'KS3_telecom':
            'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
        'PSPD_telecom': 'No coordinated SPD system',
        'hz': 'No special risk',
        'LT': 'All types',
        'LF1': 'Industrial structure, economically used plant',
        'LO1': 'LO(Others)',
        'np': 0.0,
        'LF2': 'LF(None)',
        'LO2': 'TV, telecommunication(LO)',
        'LF3': 'None',
        'LT4': 'LT(None)',
        'LF4': 'LF(None)',
        'LO4':
            'hospital, industrial structure, office building, hotel, economically used plant',
      };
    }

    // Calculate np: Person in this zone / Total number of person
    double np = totalPersons > 0 ? personsInZone / totalPersons : 0.0;
    _formData['zoneParameters'][zoneKey]['np'] = np;
  }

  void _calculateRiskParameters() {
    // Calculate R1: Loss of Human Life
    String r1 = _calculateR1();
    _formData['R1'] = r1;

    // Calculate R2: Loss of Public Service
    String r2 = _calculateR2();
    _formData['R2'] = r2;

    // Calculate R3: Loss of Cultural Heritage
    String r3 = _calculateR3();
    _formData['R3'] = r3;

    // Calculate R4: Economic Loss
    String r4 = _calculateR4();
    _formData['R4'] = r4;

    // Calculate protection measures
    _calculateProtectionMeasures();
    _calculatePostProtectionRisks();
    _calculateAnnualSavings();

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  String _calculateR1() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    return 'Click Calculate Below';
  }

  String _calculateR2() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    return 'Click Calculate Below';
  }

  String _calculateR3() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    return 'Click Calculate Below';
  }

  String _calculateR4() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    return 'Click Calculate Below';
  }

  void _calculateProtectionMeasures() {
    // Calculate Protection Measure (Physical Damage) - PB
    String pb = _calculatePB();
    _formData['PB'] = pb;

    // Calculate Protection Measure (Lightning Equipotential Bonding) - PEB
    String peb = _calculatePEB();
    _formData['PEB'] = peb;

    // Calculate Coordinated Surge Protection (Power) - PSPD(P)
    String pspdP = _calculatePSPDPower();
    _formData['PSPD_P'] = pspdP;

    // Calculate Coordinated Surge Protection (Telecom) - PSPD(T)
    String pspdT = _calculatePSPDTelecom();
    _formData['PSPD_T'] = pspdT;

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  String _calculatePB() {
    // Determine LPS class based on risk level and structure type
    // Skip calculation if R1 is not yet calculated
    dynamic r1Value = _formData['R1'];
    if (r1Value is String) {
      return 'Structure is Protected by an LPS Class (IV)'; // Default
    }
    double r1 = r1Value?.toDouble() ?? 0.0;

    if (r1 > 1e-4) {
      return 'Structure is Protected by an LPS Class I';
    } else if (r1 > 1e-5) {
      return 'Structure is Protected by an LPS Class II';
    } else if (r1 > 1e-6) {
      return 'Structure is Protected by an LPS Class III';
    } else {
      return 'Structure is Protected by an LPS Class IV';
    }
  }

  String _calculatePEB() {
    // Determine equipotential bonding level based on risk
    // Skip calculation if R1 is not yet calculated
    dynamic r1Value = _formData['R1'];
    if (r1Value is String) {
      return 'III-IV'; // Default
    }
    double r1 = r1Value?.toDouble() ?? 0.0;

    if (r1 > 1e-4) {
      return 'I';
    } else if (r1 > 1e-5) {
      return 'II';
    } else if (r1 > 1e-6) {
      return 'III';
    } else {
      return 'III-IV';
    }
  }

  String _calculatePSPDPower() {
    // Determine power surge protection based on risk and existing protection
    // Skip calculation if R1 is not yet calculated
    dynamic r1Value = _formData['R1'];
    if (r1Value is String) {
      return 'No coordinated SPD system'; // Default
    }
    double r1 = r1Value?.toDouble() ?? 0.0;
    String pb = _formData['PB']?.toString() ?? '';

    if (r1 > 1e-5 && pb.contains('Class I')) {
      return 'I';
    } else if (r1 > 1e-6 && pb.contains('Class II')) {
      return 'II';
    } else if (r1 > 1e-7 && pb.contains('Class III')) {
      return 'III-IV';
    } else {
      return 'No coordinated SPD system';
    }
  }

  String _calculatePSPDTelecom() {
    // Determine telecom surge protection based on risk and existing protection
    // Skip calculation if R1 is not yet calculated
    dynamic r1Value = _formData['R1'];
    if (r1Value is String) {
      return 'No coordinated SPD system'; // Default
    }
    double r1 = r1Value?.toDouble() ?? 0.0;
    String pb = _formData['PB']?.toString() ?? '';

    if (r1 > 1e-5 && pb.contains('Class I')) {
      return 'I';
    } else if (r1 > 1e-6 && pb.contains('Class II')) {
      return 'II';
    } else if (r1 > 1e-7 && pb.contains('Class III')) {
      return 'III-IV';
    } else {
      return 'No coordinated SPD system';
    }
  }

  void _calculatePostProtectionRisks() {
    // Calculate R1 after protection
    String r1Post = _calculateR1PostProtection();
    _formData['R1_post'] = r1Post;

    // Calculate R2 after protection
    String r2Post = _calculateR2PostProtection();
    _formData['R2_post'] = r2Post;

    // Calculate R3 after protection
    String r3Post = _calculateR3PostProtection();
    _formData['R3_post'] = r3Post;

    // Calculate R4 after protection
    String r4Post = _calculateR4PostProtection();
    _formData['R4_post'] = r4Post;

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  void _calculateAnnualSavings() {
    // Calculate Annual Savings [SM = CL - (CPM + CRL)]
    String annualSavings = _calculateAnnualSavingsFormula();
    _formData['annual_savings'] = annualSavings;

    // Calculate Investment on Protective measures
    String investment = _calculateInvestment();
    _formData['investment'] = investment;

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  String _calculateR1PostProtection() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    return 'Click Calculate Below';
  }

  String _calculateR2PostProtection() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    return 'Click Calculate Below';
  }

  String _calculateR3PostProtection() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    return 'Click Calculate Below';
  }

  String _calculateR4PostProtection() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    return 'Click Calculate Below';
  }

  String _calculateAnnualSavingsFormula() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    // Proper formula: SM = CL - (CPM + CRL)
    return 'Click Calculate Below';
  }

  String _calculateInvestment() {
    // Placeholder - actual value calculated after clicking "Calculate Risk Assessment"
    // Based on: SM > 0 ? "Economical" : "Not Economical"
    return 'Click Calculate Below';
  }

  void _calculateAnimalValues() {
    // Calculate ca, cb, cc, cs based on isAnyValueofAnimals selection
    String animalValue = _formData['isAnyValueofAnimals']?.toString() ?? 'No';

    if (animalValue == 'Yes') {
      // If animals have economic value, set all to "Yes"
      _formData['ca'] = 'Yes';
      _formData['cb'] = 'Yes';
      _formData['cc'] = 'Yes';
      _formData['cs'] = 'Yes';
    } else {
      // If no animal value, set all to "No"
      _formData['ca'] = 'No';
      _formData['cb'] = 'No';
      _formData['cc'] = 'No';
      _formData['cs'] = 'No';
    }

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  void _calculateCulturalHeritageZ1() {
    // Calculate cZ1 based on cZ0 selection using lookup table
    String cZ0 = _formData['cZ0']?.toString() ?? '10';

    // Lookup table for cZ0 to cZ1 mapping
    Map<String, double> cZ0ToZ1Lookup = {
      '10': 90.0,
      '0': 0.0,
      '20': 80.0,
      '30': 70.0,
      '40': 60.0,
      '50': 50.0,
      '60': 40.0,
      '70': 30.0,
      '80': 20.0,
      '90': 10.0,
      '100': 0.0,
    };

    // Set cZ1 based on cZ0 selection
    _formData['cZ1'] = cZ0ToZ1Lookup[cZ0] ?? 90.0;

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  void _calculateShieldingFactors() {
    // Calculate Ks1 based on wm1 (Mesh width)
    double wm1 = _formData['meshWidth1']?.toDouble() ?? 0.0;
    double ks1 = (wm1 == 0) ? 1.0 : wm1 * 0.12;
    _formData['shieldingFactorKs1'] = ks1;

    // Calculate Ks2 based on wm2 (Internal shield width)
    double wm2 = _formData['meshWidth2']?.toDouble() ?? 0.0;
    double ks2 = (wm2 == 0) ? 1.0 : wm2 * 0.12;
    _formData['shieldingFactorKs2'] = ks2;

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  void _initializeFormData() {
    _formData = {
      // Structure Dimensions - From your sample data
      'length': 60.0, // L = 60m
      'width': 22.0, // W = 22m
      'height': 8.4, // H = 8.4m
      'locationFactorKey':
          'Isolated Structure (Within a distance of 3H)', // CD = 1
      'isComplexStructure': 'No', // No
      'collectionAreaAD': 7447.84, // AD = 7447.84 (pre-calculated)

      // Adjacent Structure Dimensions
      'adjLength': 0.0, // LDJ = 0
      'adjWidth': 0.0, // WDJ = 0
      'adjHeight': 0.0, // HDJ = 0
      'adjLocationFactor':
          'Isolated Structure (Within a distance of 3H)', // CDJ = 1
      'collectionAreaADJ': 0.0, // ADJ = 0 (N/A)

      // Environmental Influences and Structure Attributes
      'lightningFlashDensity': 15.0, // NG = 15
      'constructionMaterial':
          'Masonry, brick, concrete', // PS = 1.0 (most conservative)
      'lpsStatus': 'Structure is not Protected by an LPS', // PB = 1
      'meshWidth1': 0.0, // wm1 = 0
      'meshWidth2': 0.0, // wm2 = 0
      'shieldingFactorKs1': 1.0, // Ks1 = 1
      'shieldingFactorKs2': 1.0, // Ks2 = 1
      'equipotentialBonding': 'No SPD', // PEB = 1
      'buildingProvidesServices': 'No', // No
      'buildingHasCulturalValue': 'No', // No

      // Power Line Parameters
      'lengthPowerLine': 1000.0, // LL = 1000
      'installationPowerLine': 'Overhead Line', // CI = 1
      'lineTypePowerLine': 'Low-Voltage Power, TLC or data line', // CT = 1
      'environmentalFactorKey': 'Suburban', // CE = 0.5
      'powerShielding': 'Unshielded overhead line', // CLD = 1
      'powerCLI': 'Unshielded overhead line', // CLI = 1
      'powerUW': '1.5', // UW = 1.5
      'powerPLD': 'Overhead/Buried, Unshielded/shielded(not bonded)', // PLD
      'powerPLI': '1.5', // PLI = 1.5
      'powerKS4': 0.667, // KS4 = 0.667
      'powerKS3':
          'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)', // KS3

      // Telecommunication Line Parameters
      'lengthTlcLine': 1000.0, // LL = 1000
      'installationTlcLine': 'Overhead Line', // CI = 1
      'lineTypeTlcLine': 'Low-Voltage Power, TLC or data line', // CT = 1
      'tlcShielding': 'Unshielded overhead line', // CLD = 1
      'tlcCLI': 'Unshielded overhead line', // CLI = 1
      'tlcUW': '1.5', // UW = 1.5
      'tlcPLD': 'Overhead/Buried, Unshielded/shielded(not bonded)', // PLD
      'tlcPLI': '1.5', // PLI = 1.5
      'tlcKS4': 0.667, // KS4 = 0.667
      'tlcKS3':
          'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)', // KS3

      // Economic Valuation
      'buildingType': 'Medium Scale Industry',
      'totalCostOfStructure': 'Medium Scale Industry',
      'isAnyEconomicValue': 'Yes',
      'isAnyValueofAnimals': 'No',
      'ca': '0', // No animals (0%)
      'cb': '75', // Building value (75%)
      'cc': '10', // Content value (10%)
      'cs': '15', // Internal systems value (15%)

      // Cultural Heritage Value
      'cZ0': '10', // 10%
      'cZ1': 90.0, // 90% (auto-calculated)
      'ct': 100.0, // Total value = 100
      'X':
          0.006, // Building-specific factor: 0.6% probability (for full year exposure TZ=8760)
      'powerLinePresent': 'Yes',
      'telecomPresent': 'Yes',
      'lifeSupportDevice': 'No',

      // Zone Definitions
      'totalZones': 2.0,
      'personsZone0': 0.0,
      'personsZone1': 30.0,
      'totalPersons': 30.0,

      // Exposure Time
      'exposureTimeTZ': 8760.0, // Default: Full year (use 3650 for work hours)

      // Cost-Benefit Analysis Parameters (Professor's validated values)
      'buildingCostMillions': 200.0, // Total cost of structure in millions
      'protectionCostMillions': 4.0, // Cost of protective measures in millions
      'interestRate': 0.12, // 12% interest rate
      'amortizationRate': 0.05, // 5% amortization rate
      'maintenanceRate': 0.03, // 3% maintenance rate

      // Zone Parameters
      'zoneParameters': {
        'zone0': {
          'rt': 'Agricultural, concrete',
          'PTA': 'No protection measures',
          'PTU': 'No protection measure',
          'rf': 'Fire(Ordinary)',
          'rp': 'No measures',
          'KS2': 1.0,
          'KS3_power':
              'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
          'PSPD_power': 'No coordinated SPD system',
          'KS3_telecom':
              'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
          'PSPD_telecom': 'No coordinated SPD system',
          'hz': 'No special risk',
          'LT': 'All types',
          'LF1': 'Hospital, Hotel, School, Public Building',
          'LO1': 'LO(Others)',
          'LF2': 'LF(None)',
          'LO2': 'LO(None)',
          'LF3': 'None',
          'LT4': 'LT(None)',
          'LF4': 'LF(Others)',
          'LO4': 'LO(Others)',
          'np': 0.0, // Will be calculated
        },
        'zone1': {
          'rt': 'Asphalt, linoleum, wood',
          'PTA': 'No protection measures',
          'PTU': 'No protection measure',
          'rf': 'Fire(Ordinary)',
          'rp': 'No measures',
          'KS2': 1.0,
          'KS3_power':
              'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
          'PSPD_power': 'No coordinated SPD system',
          'KS3_telecom':
              'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
          'PSPD_telecom': 'No coordinated SPD system',
          'hz': 'No special risk',
          'LT': 'All types',
          'LF1': 'Hospital, Hotel, School, Public Building',
          'LO1': 'LO(Others)',
          'LF2': 'TV, telecommunication',
          'LO2': 'TV, telecommunication',
          'LF3': 'None',
          'LT4': 'Others',
          'LF4':
              'hotel, school, office building, church, entertainment facility, economically used plant',
          'LO4':
              'hospital, industrial structure, office building, hotel, economically used plant',
          'np': 1.0, // Will be calculated
        },
      },

      // Calculated Risk Parameters (will be calculated after submission)
      'R1': 'Click Calculate Below',
      'R2': 'Click Calculate Below',
      'R3': 'Click Calculate Below',
      'R4': 'Click Calculate Below',

      // Required Level Of Protection
      'PB': 'Structure is Protected by an LPS Class (IV)',
      'PEB': 'III-IV',
      'PSPD_P': 'No coordinated SPD system',
      'PSPD_T': 'No coordinated SPD system',

      // Calculated Risk after Protection Level Consideration
      'R1_post': 'Click Calculate Below',
      'R2_post': 'Click Calculate Below',
      'R3_post': 'Click Calculate Below',
      'R4_post': 'Click Calculate Below',

      // Annual Savings
      'investment': 'Click Calculate Below',
      'annualSavings': 'Click Calculate Below',
    };

    // Calculate initial values after a short delay to ensure all data is loaded - Fixed dropdown values
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateCollectionAreas();
      _calculateTotalPersons();
      _calculateAnimalValues();
      _calculateCulturalHeritageZ1();
      _calculateShieldingFactors();
      _calculateRiskParameters();
      _calculateProtectionMeasures();
      _calculatePostProtectionRisks();
      _calculateAnnualSavings();
    });
  }

  void _calculateRisk() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _formKey.currentState!.save();
    widget.onCalculationStarted();

    try {
      final zone = ZoneParameters.fromMap(_formData);
      final result = await _calculatorService.calculateRisk(zone);
      widget.onRiskCalculated(result, zone);

      // Haptic feedback
      HapticFeedback.lightImpact();

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Risk calculation completed successfully'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Calculation failed: ${e.toString()}'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  void _nextStep() {
    if (_isNavigating) return; // Prevent rapid clicks

    if (_currentStep < _totalSteps - 1) {
      if (_validateCurrentStep()) {
        setState(() {
          _isNavigating = true;
        });

        final nextStep = _currentStep + 1;
        _pageController
            .animateToPage(
          nextStep,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        )
            .then((_) {
          // Re-enable navigation after animation completes
          if (mounted) {
            setState(() {
              _isNavigating = false;
            });
          }
        });
        // State will be updated via onPageChanged callback
      }
    }
  }

  void _previousStep() {
    if (_isNavigating) return; // Prevent rapid clicks

    if (_currentStep > 0) {
      setState(() {
        _isNavigating = true;
      });

      final prevStep = _currentStep - 1;
      _pageController
          .animateToPage(
        prevStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      )
          .then((_) {
        // Re-enable navigation after animation completes
        if (mounted) {
          setState(() {
            _isNavigating = false;
          });
        }
      });
      // State will be updated via onPageChanged callback
    }
  }

  void _onPageChanged(int page) {
    if (page != _currentStep) {
      setState(() {
        _currentStep = page;
      });
    }
  }

  bool _validateCurrentStep() {
    // Validate only the current step's fields
    switch (_currentStep) {
      case 0: // Structure & Environment
        return _validateStructureStep();
      case 1: // Power & Telecom Lines
        return _validateLinesStep();
      case 2: // Economic & Cultural
        return _validateEconomicStep();
      case 3: // Zones
        return _validateZonesStep();
      case 4: // Cost-Benefit
        return _validateCostBenefitStep();
      case 5: // Review
        return true; // Review page doesn't need validation
      default:
        return true;
    }
  }

  bool _validateStructureStep() {
    if ((_formData['length']?.toDouble() ?? 0.0) <= 0) {
      _showError('Please enter a valid length');
      return false;
    }
    if ((_formData['width']?.toDouble() ?? 0.0) <= 0) {
      _showError('Please enter a valid width');
      return false;
    }
    if ((_formData['height']?.toDouble() ?? 0.0) <= 0) {
      _showError('Please enter a valid height');
      return false;
    }
    if ((_formData['lightningFlashDensity']?.toDouble() ?? 0.0) <= 0) {
      _showError('Please enter a valid lightning flash density');
      return false;
    }
    return true;
  }

  bool _validateLinesStep() {
    // Lines are optional, so no validation needed
    return true;
  }

  bool _validateEconomicStep() {
    // Economic fields are mostly optional
    return true;
  }

  bool _validateZonesStep() {
    final totalZones = (_formData['totalZones']?.toDouble() ?? 0.0).toInt();
    if (totalZones <= 0) {
      _showError('Please enter at least 1 zone');
      return false;
    }
    // Validate persons in each zone
    for (int i = 0; i < totalZones; i++) {
      final persons = _formData['personsZone$i']?.toDouble() ?? 0.0;
      if (persons < 0) {
        _showError('Please enter valid number of persons for Zone $i');
        return false;
      }
    }
    return true;
  }

  bool _validateCostBenefitStep() {
    if ((_formData['buildingCostMillions']?.toDouble() ?? 0.0) <= 0) {
      _showError('Please enter a valid building cost');
      return false;
    }
    if ((_formData['protectionCostMillions']?.toDouble() ?? 0.0) <= 0) {
      _showError('Please enter a valid protection cost');
      return false;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Step indicator
            _buildStepIndicator(),
            const SizedBox(height: 16),
            // Form content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: _onPageChanged,
                children: [
                  _buildStep1Structure(), // Step 1: Structure & Environment
                  _buildStep2Lines(), // Step 2: Power & Telecom Lines
                  _buildStep3Economic(), // Step 3: Economic & Cultural
                  _buildStep4Zones(), // Step 4: Zones
                  _buildStep5CostBenefit(), // Step 5: Cost-Benefit
                  _buildStep6Review(), // Step 6: Review
                ],
              ),
            ),
            // Navigation buttons
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_totalSteps, (index) {
          final isActive = index == _currentStep;
          final isCompleted = index < _currentStep;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: isCompleted || isActive
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCompleted || isActive
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: isActive ? Colors.white : Colors.grey[600],
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                  ),
                ),
                if (index < _totalSteps - 1)
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            ElevatedButton.icon(
              onPressed: _isNavigating ? null : _previousStep,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Previous', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                elevation: 0,
              ),
            )
          else
            const SizedBox.shrink(),
          if (_currentStep < _totalSteps - 1)
            ElevatedButton.icon(
              onPressed: _isNavigating ? null : _nextStep,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Next', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                elevation: 0,
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondary
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ElevatedButton.icon(
                onPressed: widget.isCalculating ? null : _calculateRisk,
                icon: widget.isCalculating
                    ? _buildLoadingAnimation()
                    : const Icon(Icons.calculate,
                        color: Colors.white, size: 18),
                label: Text(
                  widget.isCalculating ? 'Calculating...' : 'Calculate Risk',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Step 1: Structure & Environment
  Widget _buildStep1Structure() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildModernSection(
            'Structure Dimensions',
            Icons.business,
            const Color(0xFF2196F3), // Blue
            [
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 600) {
                    // Mobile: Stack vertically
                    return Column(
                      children: [
                        _buildNumberField(
                            'Length (m)', 'length', Icons.straighten),
                        const SizedBox(height: 10),
                        _buildNumberField(
                            'Width (m)', 'width', Icons.straighten),
                      ],
                    );
                  } else {
                    // Desktop: Side by side
                    return Row(
                      children: [
                        Expanded(
                            child: _buildNumberField(
                                'Length (m)', 'length', Icons.straighten)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _buildNumberField(
                                'Width (m)', 'width', Icons.straighten)),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              _buildNumberField('Height (m)', 'height', Icons.height),
              const SizedBox(height: 10),
              _buildDropdownField(
                'Construction Material (Type of Structure)',
                'constructionMaterial',
                Icons.construction,
                [
                  'Masonry, brick, concrete',
                  'Metal',
                  'Wood, reinforced concrete',
                ],
              ),
              const SizedBox(height: 10),
              _buildBooleanDropdownField('Is it a Complex Structure?',
                  'isComplexStructure', Icons.business_center),
              const SizedBox(height: 10),
              _buildReadOnlyField('Collection Area (m²)', 'collectionAreaAD',
                  Icons.calculate, 'Auto-calculated'),
            ],
          ),
          const SizedBox(height: 10),
          _buildModernSection(
            'Adjacent Structure Dimensions (If Any)',
            Icons.business,
            const Color(0xFF2196F3), // Blue
            [
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 600) {
                    // Mobile: Stack vertically
                    return Column(
                      children: [
                        _buildNumberField('Adjacent Structure Length (m)',
                            'adjLength', Icons.straighten),
                        const SizedBox(height: 10),
                        _buildNumberField('Adjacent Structure Width (m)',
                            'adjWidth', Icons.straighten),
                      ],
                    );
                  } else {
                    // Desktop: Side by side
                    return Row(
                      children: [
                        Expanded(
                            child: _buildNumberField(
                                'Adjacent Structure Length (m)',
                                'adjLength',
                                Icons.straighten)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _buildNumberField(
                                'Adjacent Structure Width (m)',
                                'adjWidth',
                                Icons.straighten)),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              _buildNumberField(
                  'Adjacent Structure Height (m)', 'adjHeight', Icons.height),
              const SizedBox(height: 10),
              _buildReadOnlyField('Collection Area of Adjacent Structure (m²)',
                  'collectionAreaADJ', Icons.calculate, 'Auto-calculated'),
            ],
          ),
          const SizedBox(height: 10),
          _buildModernSection(
            'Environmental Influences and Structure Attributes',
            Icons.cloud,
            const Color(0xFF4CAF50), // Green
            [
              _buildDropdownField('Location Factor', 'locationFactorKey',
                  Icons.location_on, locationFactorCD.keys.toList()),
              const SizedBox(height: 10),
              _buildNumberField('Lightning Flash Density',
                  'lightningFlashDensity', Icons.flash_on),
              const SizedBox(height: 10),
              _buildDropdownField('LPS Status', 'lpsStatus', Icons.shield,
                  protectionPhysicalDamage.keys.toList()),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 600) {
                    // Mobile: Stack vertically
                    return Column(
                      children: [
                        _buildNumberField(
                            'Mesh width (m)', 'meshWidth1', Icons.grid_on),
                        const SizedBox(height: 10),
                        _buildNumberField('Internal shield width (m)',
                            'meshWidth2', Icons.shield_outlined),
                      ],
                    );
                  } else {
                    // Desktop: Side by side
                    return Row(
                      children: [
                        Expanded(
                            child: _buildNumberField(
                                'Mesh width (m)', 'meshWidth1', Icons.grid_on)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _buildNumberField(
                                'Internal shield width (m)',
                                'meshWidth2',
                                Icons.shield_outlined)),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 600) {
                    // Mobile: Stack vertically
                    return Column(
                      children: [
                        _buildReadOnlyField(
                            'Shielding Factor Ks1',
                            'shieldingFactorKs1',
                            Icons.electrical_services,
                            'Auto-calculated: IF(wm1=0, 1, wm1*0.12)'),
                        const SizedBox(height: 10),
                        _buildReadOnlyField(
                            'Shielding Factor Ks2',
                            'shieldingFactorKs2',
                            Icons.electrical_services,
                            'Auto-calculated: IF(wm2=0, 1, wm2*0.12)'),
                      ],
                    );
                  } else {
                    // Desktop: Side by side
                    return Row(
                      children: [
                        Expanded(
                            child: _buildReadOnlyField(
                                'Shielding Factor Ks1',
                                'shieldingFactorKs1',
                                Icons.electrical_services,
                                'Auto-calculated: IF(wm1=0, 1, wm1*0.12)')),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _buildReadOnlyField(
                                'Shielding Factor Ks2',
                                'shieldingFactorKs2',
                                Icons.electrical_services,
                                'Auto-calculated: IF(wm2=0, 1, wm2*0.12)')),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Equipotential Bonding',
                  'equipotentialBonding',
                  Icons.link,
                  equipotentialBondingPEB.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Location Factor of Adjacent Structure',
                  'adjLocationFactor',
                  Icons.location_city,
                  locationFactorCD.keys.toList()),
              const SizedBox(height: 10),
              _buildBooleanDropdownField(
                  'Does this Building provide services to the public?',
                  'buildingProvidesServices',
                  Icons.public),
              const SizedBox(height: 10),
              _buildBooleanDropdownField(
                  'Does this building have cultural value?',
                  'buildingHasCulturalValue',
                  Icons.museum),
            ],
          ),
        ],
      ),
    );
  }

  // Step 2: Power & Telecom Lines
  Widget _buildStep2Lines() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildModernSection(
            'Power Line Parameters',
            Icons.electrical_services,
            const Color(0xFF2196F3), // Blue
            [
              _buildNumberField(
                  'Length of Line (m)', 'lengthPowerLine', Icons.timeline),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Type of Installation',
                  'installationPowerLine',
                  Icons.power,
                  installationFactorCI.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField('Line Type', 'lineTypePowerLine', Icons.cable,
                  lineTypeFactorCT.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Environmental Factor',
                  'environmentalFactorKey',
                  Icons.nature,
                  environmentalFactorCE.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Shielding, Earthing & Insulation (CLD)',
                  'powerShielding',
                  Icons.shield_outlined,
                  lineShieldingCLD.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Shielding, Earthing & Insulation (CLI)',
                  'powerCLI',
                  Icons.shield_outlined,
                  lineShieldingCLD.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField('Withstand voltage of internal system (UW)',
                  'powerUW', Icons.bolt, ['1.5', '1', '2.5', '4', '6']),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Line Shielding (PLD)', 'powerPLD', Icons.shield, [
                'Overhead',
                'Buried, Unshielded/shielded(not bonded)',
                'Overhead/Buried, Unshielded/shielded(not bonded)',
                'Shielded overhead or buried line (5W/km<RS<20W/km)',
                'Shielded overhead or buried line (1W/km<RS<5W/km)',
                'Shielded overhead or buried line (RS<1W/km)'
              ]),
              const SizedBox(height: 10),
              _buildDropdownField('Shielding Near Line (PLI)', 'powerPLI',
                  Icons.shield, ['1.5', '1', '2.5', '4', '6']),
              const SizedBox(height: 10),
              _buildNumberField(
                  'Impulse withstand voltage (resistibility) (KS4)',
                  'powerKS4',
                  Icons.electrical_services),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Internal wiring: Routing and Shielding (KS3)',
                  'powerKS3',
                  Icons.cable, [
                'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
                'Unshielded Cable - routing precaution to avoid large loops (loop surface 10m2)',
                'Unshielded Cable - routing precaution to avoid loops (loop surface 0.5 m2)',
                'Shielded cables and cables running in metal conduits (connected to same bonding bar)'
              ]),
            ],
          ),
          const SizedBox(height: 10),
          _buildModernSection(
            'Telecommunication Line Parameters',
            Icons.wifi,
            const Color(0xFF4CAF50), // Green
            [
              _buildNumberField(
                  'Length of Line (m)', 'lengthTlcLine', Icons.timeline),
              const SizedBox(height: 10),
              _buildDropdownField('Type of Installation', 'installationTlcLine',
                  Icons.power, installationFactorCI.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField('Line Type', 'lineTypeTlcLine', Icons.cable,
                  lineTypeFactorCT.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Environmental Factor',
                  'environmentalFactorKey',
                  Icons.nature,
                  environmentalFactorCE.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Shielding, Earthing & Insulation (CLD)',
                  'tlcShielding',
                  Icons.shield_outlined,
                  lineShieldingCLD.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Shielding, Earthing & Insulation (CLI)',
                  'tlcCLI',
                  Icons.shield_outlined,
                  lineShieldingCLD.keys.toList()),
              const SizedBox(height: 10),
              _buildDropdownField('Withstand voltage of internal system (UW)',
                  'tlcUW', Icons.bolt, ['1.5', '1', '2.5', '4', '6']),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Line Shielding (PLD)', 'tlcPLD', Icons.shield, [
                'Overhead',
                'Buried, Unshielded/shielded(not bonded)',
                'Overhead/Buried, Unshielded/shielded(not bonded)',
                'Shielded overhead or buried line (5W/km<RS<20W/km)',
                'Shielded overhead or buried line (1W/km<RS<5W/km)',
                'Shielded overhead or buried line (RS<1W/km)'
              ]),
              const SizedBox(height: 10),
              _buildDropdownField('Shielding Near Line (PLI)', 'tlcPLI',
                  Icons.shield, ['1.5', '1', '2.5', '4', '6']),
              const SizedBox(height: 10),
              _buildNumberField(
                  'Impulse withstand voltage (resistibility) (KS4)',
                  'tlcKS4',
                  Icons.electrical_services),
              const SizedBox(height: 10),
              _buildDropdownField(
                  'Internal wiring: Routing and Shielding (KS3)',
                  'tlcKS3',
                  Icons.cable, [
                'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
                'Unshielded Cable - routing precaution to avoid large loops (loop surface 10m2)',
                'Unshielded Cable - routing precaution to avoid loops (loop surface 0.5 m2)',
                'Shielded cables and cables running in metal conduits (connected to same bonding bar)'
              ]),
            ],
          ),
        ],
      ),
    );
  }

  // Step 3: Economic & Cultural
  Widget _buildStep3Economic() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Economic Valuation Section 1: Total cost of Structure
          _buildModernSection(
            'Economic Valuation - Total Cost of Structure',
            Icons.business,
            const Color(0xFF2196F3), // Blue
            [
              _buildDropdownField(
                'Total cost of Structure (Building Type)',
                'totalCostOfStructure',
                Icons.business,
                [
                  'Small Scale Industry',
                  'Medium Scale Industry',
                  'Large Scale Industry',
                  'Commercial Building',
                  'Residential Building',
                  'Educational Institution',
                  'Healthcare Facility',
                  'Government Building',
                  'Religious Building',
                  'Other'
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Economic Valuation Section 2: Is There any Economic Value
          _buildModernSection(
            'Economic Valuation - Economic Value',
            Icons.attach_money,
            const Color(0xFF4CAF50), // Green
            [
              _buildDropdownField(
                'Is There any Economic Value',
                'isAnyEconomicValue',
                Icons.attach_money,
                ['Yes', 'No'],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Economic Valuation Section 3: Animals and ca, cb, cc, cs
          _buildModernSection(
            'Economic Valuation - Animals and Services',
            Icons.pets,
            const Color(0xFFFF9800), // Orange
            [
              _buildDropdownField(
                'Animal with economical value (Farm)',
                'isAnyValueofAnimals',
                Icons.pets,
                ['Yes', 'No'],
              ),
              const SizedBox(height: 10),
              _buildReadOnlyField(
                'ca',
                'ca',
                Icons.category,
                'Auto-calculated based on Animal value selection',
              ),
              const SizedBox(height: 10),
              _buildReadOnlyField(
                'cb',
                'cb',
                Icons.category,
                'Auto-calculated based on Animal value selection',
              ),
              const SizedBox(height: 10),
              _buildReadOnlyField(
                'cc',
                'cc',
                Icons.category,
                'Auto-calculated based on Animal value selection',
              ),
              const SizedBox(height: 10),
              _buildReadOnlyField(
                'cs',
                'cs',
                Icons.category,
                'Auto-calculated based on Animal value selection',
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Cultural Heritage Value Section
          _buildModernSection(
            'Cultural Heritage Value',
            Icons.museum,
            const Color(0xFF2196F3), // Blue
            [
              _buildDropdownField(
                'Value of Cultural Heritage Z0 (in Percent)',
                'cZ0',
                Icons.percent,
                [
                  '10',
                  '0',
                  '20',
                  '30',
                  '40',
                  '50',
                  '60',
                  '70',
                  '80',
                  '90',
                  '100'
                ],
              ),
              const SizedBox(height: 10),
              _buildReadOnlyField(
                'Value of Cultural Heritage Z1 (in Percent)',
                'cZ1',
                Icons.percent,
                'Auto-calculated based on Z0 selection',
              ),
              const SizedBox(height: 10),
              _buildNumberField(
                'Total Value of Building',
                'ct',
                Icons.business,
              ),
              const SizedBox(height: 10),
              _buildDropdownField(
                'Life support via device ? (Hospital)',
                'lifeSupportDevice',
                Icons.medical_services,
                ['Yes', 'No'],
              ),
              const SizedBox(height: 10),
              _buildDropdownField(
                'Animal with economical value (Farm)',
                'isAnyValueofAnimals',
                Icons.pets,
                ['Yes', 'No'],
              ),
              const SizedBox(height: 10),
              _buildNumberField(
                'For Hospital',
                'X',
                Icons.local_hospital,
              ),
              const SizedBox(height: 10),
              _buildDropdownField(
                'Is Power Line Parameters Present?',
                'powerLinePresent',
                Icons.power,
                ['Yes', 'No'],
              ),
              const SizedBox(height: 10),
              _buildDropdownField(
                'Is Telecommunication Parameters Present?',
                'telecomPresent',
                Icons.phone,
                ['Yes', 'No'],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Step 4: Zones
  Widget _buildStep4Zones() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Zone Definitions Section
          _buildModernSection(
            'Zone Definitions',
            Icons.location_on,
            const Color(0xFF4CAF50), // Green
            [
              // Exposure Time Input
              DropdownButtonFormField<double>(
                value: _formData['exposureTimeTZ']?.toDouble() ?? 8760.0,
                decoration: InputDecoration(
                  labelText: 'Exposure Time (TZ) - Hours per Year',
                  prefixIcon: Icon(Icons.access_time),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                  helperText: 'Select based on building occupancy',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 8760.0,
                    child: Text(
                        '8760 hours (Full Year - Residential, Hotels, 24/7 Facilities)'),
                  ),
                  DropdownMenuItem(
                    value: 3650.0,
                    child: Text(
                        '3650 hours (Work Hours - Offices, Schools, Commercial)'),
                  ),
                  DropdownMenuItem(
                    value: 2000.0,
                    child: Text(
                        '2000 hours (Limited Hours - Seasonal, Part-time)'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _formData['exposureTimeTZ'] = value ?? 8760.0;
                    _calculateRiskParameters();
                  });
                },
                onSaved: (value) {
                  _formData['exposureTimeTZ'] = value ?? 8760.0;
                },
              ),
              const SizedBox(height: 10),

              TextFormField(
                initialValue: _formData['totalZones']?.toString() ?? '2',
                decoration: InputDecoration(
                  labelText: 'Total No. of Zones',
                  prefixIcon: Icon(Icons.numbers),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Required';
                  final num = double.tryParse(value!);
                  if (num == null) return 'Invalid number';
                  if (num < 1) return 'Minimum 1';
                  if (num > 10) return 'Maximum 10';
                  return null;
                },
                onChanged: (value) {
                  final totalZones = double.tryParse(value) ?? 2.0;
                  _formData['totalZones'] = totalZones;

                  // Initialize new zone fields if needed
                  for (int i = 0; i < totalZones.toInt(); i++) {
                    String zoneKey = 'personsZone$i';
                    if (!_formData.containsKey(zoneKey)) {
                      _formData[zoneKey] = 0.0;
                    }
                  }

                  // Recalculate total persons
                  _calculateTotalPersons();
                },
                onSaved: (value) {
                  _formData['totalZones'] =
                      double.tryParse(value ?? '2') ?? 2.0;
                  _calculateTotalPersons();
                },
              ),
              const SizedBox(height: 10),
              // Dynamic person fields based on total zones
              // Only show zones that are actually defined (totalZones > 0)
              if ((_formData['totalZones']?.toInt() ?? 2) > 0)
                ...List.generate(
                  (_formData['totalZones']?.toInt() ?? 2)
                      .clamp(0, 10), // Limit to 10 zones max
                  (index) => Column(
                    children: [
                      TextFormField(
                        initialValue:
                            _formData['personsZone$index']?.toString() ?? '0',
                        decoration: InputDecoration(
                          labelText: 'No. of Person in Zone $index',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*')),
                        ],
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Required';
                          final num = double.tryParse(value!);
                          if (num == null) return 'Invalid number';
                          if (num < 0) return 'Minimum 0';
                          return null;
                        },
                        onChanged: (value) {
                          _formData['personsZone$index'] =
                              double.tryParse(value) ?? 0.0;
                          _calculateTotalPersons();
                        },
                        onSaved: (value) {
                          _formData['personsZone$index'] =
                              double.tryParse(value ?? '0') ?? 0.0;
                          _calculateTotalPersons();
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              // Total persons (auto-calculated, read-only)
              _buildReadOnlyField(
                'Total No. of Persons (nt)',
                'totalPersons',
                Icons.people,
                'Auto-calculated from all zones',
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Zone Parameters Sections - Dynamic based on total zones
          // Only show zones that are actually defined (totalZones > 0)
          if ((_formData['totalZones']?.toInt() ?? 2) > 0)
            ...List.generate(
              (_formData['totalZones']?.toInt() ?? 2).clamp(0, 10),
              (zoneIndex) => Column(
                children: [
                  _buildModernSection(
                    'Zone $zoneIndex Parameters',
                    Icons.location_city,
                    _getZoneColor(zoneIndex),
                    _buildZoneParameters(zoneIndex),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Step 5: Cost-Benefit
  Widget _buildStep5CostBenefit() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cost-Benefit Analysis Input Section
          _buildModernSection(
            'Cost-Benefit Analysis Parameters',
            Icons.account_balance_wallet,
            const Color(0xFFFF9800), // Orange
            [
              const Text(
                'Enter the costs for economic analysis (in millions USD/NPR):',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              _buildNumberField(
                'Total Cost of Building (millions)',
                'buildingCostMillions',
                Icons.home_work,
                min: 0.1,
                max: 10000.0,
              ),
              const SizedBox(height: 10),
              _buildNumberField(
                'Cost of Protection Measures (millions)',
                'protectionCostMillions',
                Icons.security,
                min: 0.1,
                max: 1000.0,
              ),
              const SizedBox(height: 10),
              const Text(
                'Financial Rates (as decimals, e.g., 0.12 for 12%):',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              _buildNumberField(
                'Interest Rate (i)',
                'interestRate',
                Icons.percent,
                min: 0.0,
                max: 1.0,
              ),
              const SizedBox(height: 10),
              _buildNumberField(
                'Amortization Rate (a)',
                'amortizationRate',
                Icons.trending_down,
                min: 0.0,
                max: 1.0,
              ),
              const SizedBox(height: 10),
              _buildNumberField(
                'Maintenance Rate (m)',
                'maintenanceRate',
                Icons.build,
                min: 0.0,
                max: 1.0,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Step 6: Review
  Widget _buildStep6Review() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .secondary
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.check_circle,
                        color: Theme.of(context).colorScheme.secondary,
                        size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Review Your Inputs',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Review all inputs before calculating. Results will appear in the report.',
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Step 1: Structure & Environment
          _buildReviewSection(
              'Structure Dimensions', Icons.business, const Color(0xFF2196F3), [
            _buildReviewItem('Length (L)',
                '${_formData['length']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Width (W)',
                '${_formData['width']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Height (H)',
                '${_formData['height']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Construction Material',
                _formData['constructionMaterial']?.toString() ?? 'N/A'),
            _buildReviewItem('Complex Structure',
                _formData['isComplexStructure']?.toString() ?? 'No'),
            _buildReviewItem('Collection Area (AD)',
                '${_formData['collectionAreaAD']?.toStringAsFixed(2) ?? '0.00'} m²'),
          ]),
          const SizedBox(height: 10),
          _buildReviewSection(
              'Adjacent Structure', Icons.business, const Color(0xFF2196F3), [
            _buildReviewItem('Length',
                '${_formData['adjLength']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Width',
                '${_formData['adjWidth']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Height',
                '${_formData['adjHeight']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Location Factor',
                _formData['adjLocationFactor']?.toString() ?? 'N/A'),
            _buildReviewItem('Collection Area (ADJ)',
                '${_formData['collectionAreaADJ']?.toStringAsFixed(2) ?? '0.00'} m²'),
          ]),
          const SizedBox(height: 10),
          _buildReviewSection(
              'Environmental Factors', Icons.cloud, const Color(0xFF4CAF50), [
            _buildReviewItem('Lightning Flash Density (NG)',
                '${_formData['lightningFlashDensity']?.toStringAsFixed(2) ?? '0.00'}'),
            _buildReviewItem('Location Factor (CD)',
                _formData['locationFactorKey']?.toString() ?? 'N/A'),
            _buildReviewItem(
                'LPS Status (PB)', _formData['lpsStatus']?.toString() ?? 'N/A'),
            _buildReviewItem('Environmental Factor (CE)',
                _formData['environmentalFactorKey']?.toString() ?? 'N/A'),
            _buildReviewItem('Equipotential Bonding (PEB)',
                _formData['equipotentialBonding']?.toString() ?? 'N/A'),
            _buildReviewItem('Mesh Width 1 (wm1)',
                '${_formData['meshWidth1']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Mesh Width 2 (wm2)',
                '${_formData['meshWidth2']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Shielding Factor Ks1',
                '${_formData['shieldingFactorKs1']?.toStringAsFixed(4) ?? '1.00'}'),
            _buildReviewItem('Shielding Factor Ks2',
                '${_formData['shieldingFactorKs2']?.toStringAsFixed(4) ?? '1.00'}'),
            _buildReviewItem('Building Provides Services',
                _formData['buildingProvidesServices']?.toString() ?? 'No'),
            _buildReviewItem('Building Has Cultural Value',
                _formData['buildingHasCulturalValue']?.toString() ?? 'No'),
          ]),
          const SizedBox(height: 10),
          // Step 2: Power & Telecom Lines
          _buildReviewSection('Power Line Parameters',
              Icons.electrical_services, const Color(0xFF2196F3), [
            _buildReviewItem('Length (LL)',
                '${_formData['lengthPowerLine']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Installation Type (CI)',
                _formData['installationPowerLine']?.toString() ?? 'N/A'),
            _buildReviewItem('Line Type (CT)',
                _formData['lineTypePowerLine']?.toString() ?? 'N/A'),
            _buildReviewItem('Shielding CLD',
                _formData['powerShielding']?.toString() ?? 'N/A'),
            _buildReviewItem(
                'Shielding CLI', _formData['powerCLI']?.toString() ?? 'N/A'),
            _buildReviewItem('Withstand Voltage (UW)',
                '${_formData['powerUW']?.toString() ?? 'N/A'} kV'),
            _buildReviewItem('Line Shielding (PLD)',
                _formData['powerPLD']?.toString() ?? 'N/A'),
            _buildReviewItem('Line Impedance (PLI)',
                '${_formData['powerPLI']?.toString() ?? 'N/A'}'),
            _buildReviewItem('KS4',
                '${_formData['powerKS4']?.toStringAsFixed(4) ?? '0.00'}'),
            _buildReviewItem('KS3', _formData['powerKS3']?.toString() ?? 'N/A'),
            _buildReviewItem('Collection Area AL(P)',
                '${_formData['collectionAreaALP']?.toStringAsFixed(2) ?? '0.00'} m²'),
            _buildReviewItem('Collection Area AI(P)',
                '${_formData['collectionAreaAIP']?.toStringAsFixed(2) ?? '0.00'} m²'),
          ]),
          const SizedBox(height: 10),
          _buildReviewSection(
              'Telecom Line Parameters', Icons.wifi, const Color(0xFF4CAF50), [
            _buildReviewItem('Length (LL)',
                '${_formData['lengthTlcLine']?.toStringAsFixed(2) ?? '0.00'} m'),
            _buildReviewItem('Installation Type (CI)',
                _formData['installationTlcLine']?.toString() ?? 'N/A'),
            _buildReviewItem('Line Type (CT)',
                _formData['lineTypeTlcLine']?.toString() ?? 'N/A'),
            _buildReviewItem('Shielding CLD',
                _formData['tlcShielding']?.toString() ?? 'N/A'),
            _buildReviewItem(
                'Shielding CLI', _formData['tlcCLI']?.toString() ?? 'N/A'),
            _buildReviewItem('Withstand Voltage (UW)',
                '${_formData['tlcUW']?.toString() ?? 'N/A'} kV'),
            _buildReviewItem('Line Shielding (PLD)',
                _formData['tlcPLD']?.toString() ?? 'N/A'),
            _buildReviewItem('Line Impedance (PLI)',
                '${_formData['tlcPLI']?.toString() ?? 'N/A'}'),
            _buildReviewItem(
                'KS4', '${_formData['tlcKS4']?.toStringAsFixed(4) ?? '0.00'}'),
            _buildReviewItem('KS3', _formData['tlcKS3']?.toString() ?? 'N/A'),
            _buildReviewItem('Collection Area AL(T)',
                '${_formData['collectionAreaALT']?.toStringAsFixed(2) ?? '0.00'} m²'),
            _buildReviewItem('Collection Area AI(T)',
                '${_formData['collectionAreaAIT']?.toStringAsFixed(2) ?? '0.00'} m²'),
          ]),
          const SizedBox(height: 10),
          // Step 3: Economic & Cultural
          _buildReviewSection('Economic Valuation', Icons.attach_money,
              const Color(0xFF4CAF50), [
            _buildReviewItem('Total Cost of Structure',
                _formData['totalCostOfStructure']?.toString() ?? 'N/A'),
            _buildReviewItem('Has Economic Value',
                _formData['isAnyEconomicValue']?.toString() ?? 'No'),
            _buildReviewItem(
                'Animals Value (ca)', '${_formData['ca']?.toString() ?? '0'}%'),
            _buildReviewItem('Building Value (cb)',
                '${_formData['cb']?.toString() ?? '0'}%'),
            _buildReviewItem(
                'Content Value (cc)', '${_formData['cc']?.toString() ?? '0'}%'),
            _buildReviewItem('Internal Systems (cs)',
                '${_formData['cs']?.toString() ?? '0'}%'),
            _buildReviewItem('Animals with Economic Value',
                _formData['isAnyValueofAnimals']?.toString() ?? 'No'),
            _buildReviewItem('Life Support Device',
                _formData['lifeSupportDevice']?.toString() ?? 'No'),
            _buildReviewItem('X Factor (Hospital)',
                '${_formData['X']?.toStringAsFixed(4) ?? '0.00'}'),
            _buildReviewItem('Power Line Present',
                _formData['powerLinePresent']?.toString() ?? 'No'),
            _buildReviewItem('Telecom Present',
                _formData['telecomPresent']?.toString() ?? 'No'),
          ]),
          const SizedBox(height: 10),
          _buildReviewSection(
              'Cultural Heritage', Icons.museum, const Color(0xFF2196F3), [
            _buildReviewItem('Cultural Heritage Z0',
                '${_formData['cZ0']?.toString() ?? '0'}%'),
            _buildReviewItem('Cultural Heritage Z1',
                '${_formData['cZ1']?.toStringAsFixed(2) ?? '0.00'}%'),
            _buildReviewItem('Total Value (ct)',
                '${_formData['ct']?.toStringAsFixed(2) ?? '100.00'}%'),
          ]),
          const SizedBox(height: 10),
          // Step 4: Zones
          _buildReviewSection(
              'Zone Definitions', Icons.location_on, const Color(0xFF4CAF50), [
            _buildReviewItem(
                'Total Zones', '${_formData['totalZones']?.toInt() ?? 0}'),
            _buildReviewItem('Exposure Time (TZ)',
                '${_formData['exposureTimeTZ']?.toStringAsFixed(0) ?? '8760'} hours'),
            _buildReviewItem('Total Persons (nt)',
                '${_formData['totalPersons']?.toStringAsFixed(0) ?? '0'}'),
            ...List.generate(
              (_formData['totalZones']?.toInt() ?? 0).clamp(0, 10),
              (index) => _buildReviewItem(
                'Zone $index Persons',
                '${_formData['personsZone$index']?.toStringAsFixed(0) ?? '0'}',
              ),
            ),
          ]),
          ...List.generate(
            (_formData['totalZones']?.toInt() ?? 0).clamp(0, 10),
            (zoneIndex) {
              final zoneKey = 'zone$zoneIndex';
              final zoneParams = _formData['zoneParameters']?[zoneKey] ?? {};
              return Column(
                children: [
                  const SizedBox(height: 10),
                  _buildReviewSection(
                    'Zone $zoneIndex Parameters',
                    Icons.location_city,
                    _getZoneColor(zoneIndex),
                    [
                      _buildReviewItem('Floor Surface (rt)',
                          zoneParams['rt']?.toString() ?? 'N/A'),
                      _buildReviewItem('Protection PTA',
                          zoneParams['PTA']?.toString() ?? 'N/A'),
                      _buildReviewItem('Protection PTU',
                          zoneParams['PTU']?.toString() ?? 'N/A'),
                      _buildReviewItem('Fire Risk (rf)',
                          zoneParams['rf']?.toString() ?? 'N/A'),
                      _buildReviewItem('Fire Protection (rp)',
                          zoneParams['rp']?.toString() ?? 'N/A'),
                      _buildReviewItem('Spatial Shield (KS2)',
                          '${zoneParams['KS2']?.toStringAsFixed(4) ?? '1.00'}'),
                      _buildReviewItem('Power KS3',
                          zoneParams['KS3_power']?.toString() ?? 'N/A'),
                      _buildReviewItem('Power PSPD',
                          zoneParams['PSPD_power']?.toString() ?? 'N/A'),
                      _buildReviewItem('Telecom KS3',
                          zoneParams['KS3_telecom']?.toString() ?? 'N/A'),
                      _buildReviewItem('Telecom PSPD',
                          zoneParams['PSPD_telecom']?.toString() ?? 'N/A'),
                      _buildReviewItem('Panic Risk (hz)',
                          zoneParams['hz']?.toString() ?? 'N/A'),
                      _buildReviewItem('Loss Type (LT)',
                          zoneParams['LT']?.toString() ?? 'N/A'),
                      _buildReviewItem(
                          'LF1', zoneParams['LF1']?.toString() ?? 'N/A'),
                      _buildReviewItem(
                          'LO1', zoneParams['LO1']?.toString() ?? 'N/A'),
                      _buildReviewItem('np (Persons Ratio)',
                          '${zoneParams['np']?.toStringAsFixed(4) ?? '0.00'}'),
                      _buildReviewItem(
                          'LF2', zoneParams['LF2']?.toString() ?? 'N/A'),
                      _buildReviewItem(
                          'LO2', zoneParams['LO2']?.toString() ?? 'N/A'),
                      _buildReviewItem(
                          'LF3', zoneParams['LF3']?.toString() ?? 'N/A'),
                      _buildReviewItem(
                          'LT4', zoneParams['LT4']?.toString() ?? 'N/A'),
                      _buildReviewItem(
                          'LF4', zoneParams['LF4']?.toString() ?? 'N/A'),
                      _buildReviewItem(
                          'LO4', zoneParams['LO4']?.toString() ?? 'N/A'),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          // Step 5: Cost-Benefit
          _buildReviewSection('Cost-Benefit Analysis',
              Icons.account_balance_wallet, const Color(0xFFFF9800), [
            _buildReviewItem('Building Cost (ctotal)',
                '\$${_formData['buildingCostMillions']?.toStringAsFixed(2) ?? '0.00'}M'),
            _buildReviewItem('Protection Cost (CP)',
                '\$${_formData['protectionCostMillions']?.toStringAsFixed(2) ?? '0.00'}M'),
            _buildReviewItem('Interest Rate (i)',
                '${((_formData['interestRate']?.toDouble() ?? 0.0) * 100).toStringAsFixed(1)}%'),
            _buildReviewItem('Amortization Rate (a)',
                '${((_formData['amortizationRate']?.toDouble() ?? 0.0) * 100).toStringAsFixed(1)}%'),
            _buildReviewItem('Maintenance Rate (m)',
                '${((_formData['maintenanceRate']?.toDouble() ?? 0.0) * 100).toStringAsFixed(1)}%'),
          ]),
        ],
      ),
    );
  }

  Widget _buildReviewSection(
      String title, IconData icon, Color color, List<Widget> items) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: color.withOpacity(0.2), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildReviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildModernSection(
      String title, IconData icon, Color color, List<Widget> children) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: color.withOpacity(0.2), width: 1),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                            fontSize: 15,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberField(String label, String key, IconData icon,
      {double? min, double? max}) {
    return TextFormField(
      initialValue: _formData[key]?.toString() ?? '',
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 13, color: Colors.grey[600]),
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        isDense: true,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value?.isEmpty ?? true) return 'Required';
        final num = double.tryParse(value!);
        if (num == null) return 'Invalid number';
        if (min != null && num < min) return 'Minimum $min';
        if (max != null && num > max) return 'Maximum $max';
        return null;
      },
      onChanged: (value) {
        _formData[key] = double.tryParse(value) ?? 0.0;

        // Recalculate shielding factors when mesh widths change
        if (key == 'meshWidth1' || key == 'meshWidth2') {
          _calculateShieldingFactors();
        }

        // Recalculate collection areas when structure dimensions or line lengths change
        if ([
          'length',
          'width',
          'height',
          'adjLength',
          'adjWidth',
          'adjHeight',
          'lengthPowerLine',
          'lengthTlcLine'
        ].contains(key)) {
          _calculateCollectionAreas();
        }

        // Recalculate total persons when zone-related fields change
        if (key == 'totalZones' || key.startsWith('personsZone')) {
          _calculateTotalPersons();
        }

        setState(() {});
      },
      onSaved: (value) {
        _formData[key] = double.tryParse(value ?? '0') ?? 0.0;
        // Recalculate collection areas when structure dimensions or line lengths change
        if ([
          'length',
          'width',
          'height',
          'adjLength',
          'adjWidth',
          'adjHeight',
          'lengthPowerLine',
          'lengthTlcLine'
        ].contains(key)) {
          _calculateCollectionAreas();
        }
        // Recalculate total persons when zone-related fields change
        if (key == 'totalZones' || key.startsWith('personsZone')) {
          _calculateTotalPersons();
        }
      },
    );
  }

  Widget _buildDropdownField(
      String label, String key, IconData icon, List<String> items) {
    // Ensure initial value is in the items list, otherwise use first item or null
    String? initialValue = _formData[key]?.toString();
    if (initialValue != null && !items.contains(initialValue)) {
      initialValue = items.isNotEmpty ? items.first : null;
      _formData[key] = initialValue;
    }

    return DropdownButtonFormField<String>(
      initialValue: initialValue,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 13, color: Colors.grey[600]),
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        isDense: true,
      ),
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
      isExpanded: true,
      menuMaxHeight: 300,
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
      onChanged: (value) {
        setState(() {
          _formData[key] = value;
        });

        // Trigger animal values calculation when isAnyValueofAnimals changes
        if (key == 'isAnyValueofAnimals') {
          _calculateAnimalValues();
        }

        // Trigger cultural heritage Z1 calculation when cZ0 changes
        if (key == 'cZ0') {
          _calculateCulturalHeritageZ1();
        }
      },
      onSaved: (value) {
        _formData[key] = value ?? '';
      },
    );
  }

  Widget _buildBooleanDropdownField(String label, String key, IconData icon) {
    // Ensure the value is valid for the dropdown
    String currentValue = 'No';
    if (_formData[key] == true) {
      currentValue = 'Yes';
    } else if (_formData[key] == 'Yes') {
      currentValue = 'Yes';
    } else if (_formData[key] == 'No') {
      currentValue = 'No';
    }

    return DropdownButtonFormField<String>(
      value: currentValue,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 13, color: Colors.grey[600]),
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        isDense: true,
      ),
      items: ['No', 'Yes'].map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
      isExpanded: true,
      menuMaxHeight: 300,
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
      onChanged: (value) {
        setState(() {
          _formData[key] = value == 'Yes';
        });
      },
      onSaved: (value) {
        _formData[key] = value == 'Yes';
      },
    );
  }

  Widget _buildReadOnlyField(
      String label, String key, IconData icon, String helperText) {
    dynamic currentValue = _formData[key];
    String displayValue;

    if (currentValue is double) {
      displayValue = currentValue.toStringAsFixed(2);
    } else if (currentValue is String) {
      displayValue = currentValue;
    } else {
      displayValue = '0.00';
    }

    return TextFormField(
      key: ValueKey(
          '${key}_${currentValue}'), // Force rebuild when value changes
      initialValue: displayValue,
      style: const TextStyle(fontSize: 14, color: Colors.grey),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 13, color: Colors.grey[600]),
        helperText: helperText,
        helperStyle: TextStyle(fontSize: 11, color: Colors.grey[500]),
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[100],
        suffixIcon: const Icon(Icons.lock, color: Colors.grey, size: 18),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        isDense: true,
      ),
      readOnly: true,
    );
  }

  Widget _buildLoadingAnimation() {
    return SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }

  Color _getZoneColor(int zoneIndex) {
    final colors = [
      const Color(0xFF2196F3), // Blue
      const Color(0xFF4CAF50), // Green
      const Color(0xFFFF9800), // Orange
      const Color(0xFF42A5F5), // Light Blue
      const Color(0xFF66BB6A), // Light Green
      const Color(0xFFFFB74D), // Light Orange
    ];
    return colors[zoneIndex % colors.length];
  }

  List<Widget> _buildZoneParameters(int zoneIndex) {
    String zoneKey = 'zone$zoneIndex';

    // Initialize zoneParameters if it doesn't exist
    if (_formData['zoneParameters'] == null) {
      _formData['zoneParameters'] = <String, Map<String, dynamic>>{};
    }

    // Initialize zone parameters if they don't exist
    if (!_formData['zoneParameters'].containsKey(zoneKey)) {
      _formData['zoneParameters'][zoneKey] = {
        'rt': 'Asphalt, linoleum, wood',
        'PTA': 'No protection measures',
        'PTU': 'No protection measure',
        'rf': 'Fire(Ordinary)',
        'rp': 'No measures',
        'KS2': 1.0,
        'KS3_power':
            'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
        'PSPD_power': 'No coordinated SPD system',
        'KS3_telecom':
            'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
        'PSPD_telecom': 'No coordinated SPD system',
        'hz': 'No special risk',
        'LT': 'All types',
        'LF1': 'Industrial structure, economically used plant',
        'LO1': 'LO(Others)',
        'np': 0.0,
        'LF2': 'LF(None)',
        'LO2': 'TV, telecommunication(LO)',
        'LF3': 'None',
        'LT4': 'LT(None)',
        'LF4': 'LF(None)',
        'LO4':
            'hospital, industrial structure, office building, hotel, economically used plant',
      };
    }

    return [
      // Floor surface type
      _buildZoneDropdownField(
        'Floor surface type (rt)',
        zoneKey,
        'rt',
        Icons.home,
        [
          'Asphalt, linoleum, wood',
          'Agricultural, concrete',
          'marble,ceramic',
          'Gravel, moquette, carpets',
        ],
      ),
      const SizedBox(height: 16),

      // Protection against Shock
      _buildZoneDropdownField(
        'Protection against Shock (PTA)',
        zoneKey,
        'PTA',
        Icons.shield,
        [
          'No protection measures',
          'warning notices',
          'Electrical insulation of exposed parts',
          'Effective Potential control in the ground',
          'Physical restrictions or building framework used as down conductor',
        ],
      ),
      const SizedBox(height: 16),

      // Shock Protection
      _buildZoneDropdownField(
        'Shock Protection (PTU)',
        zoneKey,
        'PTU',
        Icons.electrical_services,
        [
          'No protection measure',
          'warning notices',
          'electrical insulation',
          'physical restrictions',
        ],
      ),
      const SizedBox(height: 16),

      // Risk of fire
      _buildZoneDropdownField(
        'Risk of fire (rf)',
        zoneKey,
        'rf',
        Icons.local_fire_department,
        [
          'Fire(Ordinary)',
          'Explosion (Zone 0, 20)',
          'Explosion(Zone 1, 21)',
          'Explosion (Zone 2,22)',
          'Fire(High)',
          'Fire(Low)',
          'None',
        ],
      ),
      const SizedBox(height: 16),

      // Fire Protection
      _buildZoneDropdownField(
        'Fire Protection (rp)',
        zoneKey,
        'rp',
        Icons.fire_extinguisher,
        [
          'No measures',
          'fire extinguishers, manual alarm, hydrants, escape routes',
          'automatically operated fire extinguishing installations & alarms',
        ],
      ),
      const SizedBox(height: 16),

      // Spatial Shield
      _buildZoneNumberField(
        'Spatial Shield (KS2)',
        zoneKey,
        'KS2',
        Icons.shield_outlined,
      ),
      const SizedBox(height: 16),

      // Power (Internal Wiring)
      _buildZoneDropdownField(
        'Power (Internal Wiring) (KS3)',
        zoneKey,
        'KS3_power',
        Icons.power,
        [
          'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
          'Unshielded Cable - routing precaution to avoid large loops (loop surface 10m2)',
          'Unshielded Cable - routing precaution to avoid loops (loop surface 0.5 m2)',
          'Shielded cables and cables running in metal conduits (connected to same bonding bar)',
        ],
      ),
      const SizedBox(height: 16),

      // Power (Coordinated SPDs)
      _buildZoneDropdownField(
        'Power (Coordinated SPDs) (PSPD)',
        zoneKey,
        'PSPD_power',
        Icons.power_settings_new,
        [
          'No coordinated SPD system',
          'III-IV',
          'II',
          'I',
          'Surge Protective Devices with better protection characteristics than required for LPL I',
        ],
      ),
      const SizedBox(height: 16),

      // Telecom (Internal Wiring)
      _buildZoneDropdownField(
        'Telecom (Internal Wiring) (KS3)',
        zoneKey,
        'KS3_telecom',
        Icons.phone,
        [
          'Unshielded Cable - no routing precaution to avoid loops (loop surface 50 m2)',
          'Unshielded Cable - routing precaution to avoid large loops (loop surface 10m2)',
          'Unshielded Cable - routing precaution to avoid loops (loop surface 0.5 m2)',
          'Shielded cables and cables running in metal conduits (connected to same bonding bar)',
        ],
      ),
      const SizedBox(height: 16),

      // Telecom (Coordinated SPDs)
      _buildZoneDropdownField(
        'Telecom (Coordinated SPDs) (PSPD)',
        zoneKey,
        'PSPD_telecom',
        Icons.phone_android,
        [
          'No coordinated SPD system',
          'III-IV',
          'II',
          'I',
          'Surge Protective Devices with better protection characteristics than required for LPL I',
        ],
      ),
      const SizedBox(height: 16),

      // Internal Power systems
      _buildZoneDropdownField(
        'Internal Power systems (hz)',
        zoneKey,
        'hz',
        Icons.power_input,
        [
          'No special risk',
          'Low risk of panic(100 persons)',
          'Average level of panic (100 to 1000 persons)',
          'Difficulty of evacuation (immobile persons, hospitals)',
          'High risk of panic (more than 1000 persons)',
        ],
      ),
      const SizedBox(height: 16),

      // L1: Loss of Human Life
      _buildZoneDropdownField(
        'L1: Loss of Human Life (LT)',
        zoneKey,
        'LT',
        Icons.warning,
        [
          'All types',
          'Risk of Explosion',
        ],
      ),
      const SizedBox(height: 16),

      // LF1
      _buildZoneDropdownField(
        'LF1',
        zoneKey,
        'LF1',
        Icons.business,
        [
          'Hospital, Hotel, School, Public Building',
          'Entertainment Facility, Church, Museum',
          'Industrial structure, economically used plant',
          'LF(Others)',
        ],
      ),
      const SizedBox(height: 16),

      // LO1
      _buildZoneDropdownField(
        'LO1',
        zoneKey,
        'LO1',
        Icons.location_on,
        [
          'LO(Others)',
          'Risk of Explosion',
          'I.C.U. and Operation Theatre of a hospital',
        ],
      ),
      const SizedBox(height: 16),

      // People potentially in danger in the zone (auto-calculated)
      _buildZoneReadOnlyField(
        'People potentially in danger in the zone (np)',
        zoneKey,
        'np',
        Icons.people,
        'Auto-calculated: Person in this zone / Total number of person',
      ),
      const SizedBox(height: 16),

      // L2: Loss of Public Service
      _buildZoneDropdownField(
        'L2: Loss of Public Service (LF2)',
        zoneKey,
        'LF2',
        Icons.public,
        [
          'TV, telecommunication(LF)',
          'Gas, water, power supply(LF)',
          'LF(None)',
        ],
      ),
      const SizedBox(height: 16),

      // LO2
      _buildZoneDropdownField(
        'LO2',
        zoneKey,
        'LO2',
        Icons.location_city,
        [
          'TV, telecommunication(LO)',
          'Gas, water, power supply(LO)',
          'LO(None)',
        ],
      ),
      const SizedBox(height: 16),

      // L3: Loss of Cultural Heritage
      _buildZoneDropdownField(
        'L3: Loss of Cultural Heritage (LF3)',
        zoneKey,
        'LF3',
        Icons.museum,
        [
          'None',
        ],
      ),
      const SizedBox(height: 16),

      // L4: Economic Loss
      _buildZoneDropdownField(
        'L4: Economic Loss (LT4)',
        zoneKey,
        'LT4',
        Icons.attach_money,
        [
          'LT(None)',
        ],
      ),
      const SizedBox(height: 16),

      // LF4
      _buildZoneDropdownField(
        'LF4',
        zoneKey,
        'LF4',
        Icons.business_center,
        [
          'hotel, school, office building, church, entertainment facility, economically used plant',
          'Risk of explosion',
          'hospital, industrial structure, museum, agriculturally used plant',
          'LF(Others)',
          'LF(None)',
        ],
      ),
      const SizedBox(height: 16),

      // LO4
      _buildZoneDropdownField(
        'LO4',
        zoneKey,
        'LO4',
        Icons.location_city,
        [
          'hospital, industrial structure, office building, hotel, economically used plant',
          'school, church, entertainment facility, economically used plant',
          'museum, agriculturally used plant',
          'LO(Others)',
          'LO(None)',
        ],
      ),
    ];
  }

  Widget _buildZoneDropdownField(String label, String zoneKey, String paramKey,
      IconData icon, List<String> items) {
    // Initialize zoneParameters if it doesn't exist
    if (_formData['zoneParameters'] == null) {
      _formData['zoneParameters'] = <String, Map<String, dynamic>>{};
    }

    // Initialize zone if it doesn't exist
    if (_formData['zoneParameters'][zoneKey] == null) {
      _formData['zoneParameters'][zoneKey] = <String, dynamic>{};
    }

    // Ensure current value is in the items list, otherwise use first item
    String? currentValue =
        _formData['zoneParameters'][zoneKey]?[paramKey]?.toString();
    if (currentValue != null && !items.contains(currentValue)) {
      currentValue = items.isNotEmpty ? items.first : null;
      _formData['zoneParameters'][zoneKey]![paramKey] = currentValue;
    }

    return DropdownButtonFormField<String>(
      value: currentValue,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: (String? value) {
        if (value != null) {
          _formData['zoneParameters'][zoneKey][paramKey] = value;
          _calculateRiskParameters();
          setState(() {});
        }
      },
      onSaved: (String? value) {
        if (value != null) {
          _formData['zoneParameters'][zoneKey][paramKey] = value;
        }
      },
    );
  }

  Widget _buildZoneNumberField(
      String label, String zoneKey, String paramKey, IconData icon) {
    // Initialize zoneParameters if it doesn't exist
    if (_formData['zoneParameters'] == null) {
      _formData['zoneParameters'] = <String, Map<String, dynamic>>{};
    }

    double currentValue =
        _formData['zoneParameters'][zoneKey]?[paramKey]?.toDouble() ?? 1.0;

    return TextFormField(
      initialValue: currentValue.toString(),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value?.isEmpty ?? true) return 'Required';
        final num = double.tryParse(value!);
        if (num == null) return 'Invalid number';
        if (num < 0) return 'Minimum 0';
        return null;
      },
      onChanged: (value) {
        _formData['zoneParameters'][zoneKey][paramKey] =
            double.tryParse(value) ?? 1.0;
        _calculateRiskParameters();
        setState(() {});
      },
      onSaved: (value) {
        _formData['zoneParameters'][zoneKey][paramKey] =
            double.tryParse(value ?? '1.0') ?? 1.0;
      },
    );
  }

  Widget _buildZoneReadOnlyField(String label, String zoneKey, String paramKey,
      IconData icon, String helperText) {
    // Initialize zoneParameters if it doesn't exist
    if (_formData['zoneParameters'] == null) {
      _formData['zoneParameters'] = <String, Map<String, dynamic>>{};
    }

    double currentValue =
        _formData['zoneParameters'][zoneKey]?[paramKey]?.toDouble() ?? 0.0;

    return TextFormField(
      key: ValueKey('${zoneKey}_${paramKey}_${currentValue}'),
      initialValue: currentValue.toStringAsFixed(4),
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[100],
        suffixIcon: const Icon(Icons.lock, color: Colors.grey),
      ),
      readOnly: true,
      style: const TextStyle(color: Colors.grey),
    );
  }
}
