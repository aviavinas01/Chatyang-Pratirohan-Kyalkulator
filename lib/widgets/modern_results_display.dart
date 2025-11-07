import 'package:flutter/material.dart';
import '../models/risk_result.dart';
import '../models/zone_parameters.dart';
import '../services/modern_pdf_service.dart' as report;

class ModernResultsDisplay extends StatelessWidget {
  final RiskResult riskResult;
  final ZoneParameters zoneParameters;

  const ModernResultsDisplay({
    super.key,
    required this.riskResult,
    required this.zoneParameters,
  });

  @override
  Widget build(BuildContext context) {
    return _ModernResultsDisplayContent(
      key: ValueKey(
          'results_6tabs_${riskResult.r1}_${riskResult.r2}_${riskResult.r3}_${riskResult.r4}_${riskResult.nd}'),
      riskResult: riskResult,
      zoneParameters: zoneParameters,
    );
  }
}

class _ModernResultsDisplayContent extends StatefulWidget {
  final RiskResult riskResult;
  final ZoneParameters zoneParameters;

  const _ModernResultsDisplayContent({
    super.key,
    required this.riskResult,
    required this.zoneParameters,
  });

  @override
  State<_ModernResultsDisplayContent> createState() =>
      _ModernResultsDisplayContentState();
}

class _ModernResultsDisplayContentState
    extends State<_ModernResultsDisplayContent> {
  bool _isGeneratingPDF = false;

  Future<void> _generatePDF() async {
    // Prompt for client name
    final clientName = await _showClientNameDialog();
    if (clientName == null || clientName.trim().isEmpty) {
      // User cancelled or entered empty name
      return;
    }

    setState(() {
      _isGeneratingPDF = true;
    });

    try {
      final pdfService = report.ModernPDFService();
      await pdfService.generateModernReport(
          widget.riskResult, widget.zoneParameters, clientName.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('PDF report generated successfully'),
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
                  child: Text('PDF generation failed: ${e.toString()}'),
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
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingPDF = false;
        });
      }
    }
  }

  Future<String?> _showClientNameDialog() async {
    final TextEditingController controller = TextEditingController();
    
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.person_add,
                        color: Color(0xFF2196F3),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Enter Client Name',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'This will be used in the PDF filename',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Input field
                TextField(
                  controller: controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'Client Name',
                    labelStyle: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    hintText: 'e.g., ABC Company, John Smith',
                    hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
                    prefixIcon: const Icon(Icons.business, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF2196F3), width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    isDense: true,
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      Navigator.of(context).pop(value.trim());
                    }
                  },
                ),
                const SizedBox(height: 24),
                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          Navigator.of(context).pop(controller.text.trim());
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Risk Summary Card (Always visible)
          _buildRiskSummaryCard(),

          const SizedBox(height: 10),

          // Collection and Events in two columns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildCollectionAreasCard(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDangerousEventsCard(),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Risk and Protection in two columns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildRiskAnalysisCard(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildAfterProtectionCard(),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Cost in one column (full width)
          _buildCostBenefitCard(),

          const SizedBox(height: 10),

          // Export PDF Button - Centered and Professional
          Center(
            child: ElevatedButton.icon(
              onPressed: _isGeneratingPDF ? null : _generatePDF,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
                minimumSize: const Size(200, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
              ),
              icon: _isGeneratingPDF
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.picture_as_pdf, size: 22),
              label: Text(
                _isGeneratingPDF ? 'Generating PDF...' : 'Export PDF Report',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Disclaimer
          _buildDisclaimerCard(),
        ],
      ),
    );
  }

  Widget _buildRiskSummaryCard() {
    final r1 = widget.riskResult.r1;
    final r2 = widget.riskResult.r2;
    final r3 = widget.riskResult.r3;
    final r4 = widget.riskResult.r4;
    final rt1 = widget.riskResult.tolerableR1;

    final isProtectionRequired = r1 > rt1;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isProtectionRequired
              ? Colors.red.withOpacity(0.3)
              : const Color(0xFF4CAF50).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isProtectionRequired
              ? Colors.red.withOpacity(0.05)
              : const Color(0xFF4CAF50).withOpacity(0.05),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isProtectionRequired
                        ? Colors.red.withOpacity(0.1)
                        : const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isProtectionRequired ? Icons.warning : Icons.check_circle,
                    color: isProtectionRequired
                        ? Colors.red[700]
                        : const Color(0xFF4CAF50),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Risk Assessment Results',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Colors.grey[800],
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isProtectionRequired
                            ? 'Protection Required'
                            : 'Protection Not Required',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isProtectionRequired
                                  ? Colors.red[700]
                                  : const Color(0xFF4CAF50),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Recommended: ${widget.riskResult.protectionLevel}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildRiskMetric('R1 (Human Life)', r1, rt1),
                _buildRiskMetric('R2 (Public Service)', r2, 1e-3),
                _buildRiskMetric('R3 (Cultural Heritage)', r3, 1e-4),
                _buildRiskMetric('R4 (Economic Loss)', r4, 1e-3),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskMetric(String label, double value, double threshold) {
    final exceedsThreshold = value > threshold;

    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: exceedsThreshold
              ? Colors.red.withOpacity(0.3)
              : const Color(0xFF4CAF50).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                exceedsThreshold ? Icons.warning_amber : Icons.check_circle,
                color: exceedsThreshold ? Colors.red[700] : const Color(0xFF4CAF50),
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value.toStringAsExponential(2),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: exceedsThreshold ? Colors.red[700] : const Color(0xFF4CAF50),
                ),
          ),
          const SizedBox(height: 2),
          Text(
            'Tolerable: ${threshold.toStringAsExponential(0)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                  fontSize: 10,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionAreasCard() {
    return _buildSectionCard(
      'Collection Areas',
      Icons.calculate,
      Colors.blue,
      [
        _buildDataRow(
            'AD - Collection area for flashes to the structure',
            'AD',
            '${widget.riskResult.collectionAreas['AD']?.toStringAsFixed(2)} m²'),
        _buildDataRow(
            'AM - Collection area for flashes near the structure',
            'AM',
            '${widget.riskResult.collectionAreas['AM']?.toStringAsFixed(2)} m²'),
        const Divider(),
        _buildDataRow('AL(P) - Collection area for power line', 'AL(P)',
            '${widget.riskResult.collectionAreas['ALP']?.toStringAsFixed(2)} m²'),
        _buildDataRow('AL(T) - Collection area for telecom line', 'AL(T)',
            '${widget.riskResult.collectionAreas['ALT']?.toStringAsFixed(2)} m²'),
        const Divider(),
        _buildDataRow(
            'AI(P) - Collection area for power line ground flashes',
            'AI(P)',
            '${widget.riskResult.collectionAreas['AIP']?.toStringAsFixed(2)} m²'),
        _buildDataRow(
            'AI(T) - Collection area for telecom line ground flashes',
            'AI(T)',
            '${widget.riskResult.collectionAreas['AIT']?.toStringAsFixed(2)} m²'),
        const Divider(),
        _buildDataRow(
            'ADJ(P) - Adjacent structure collection area (Power)',
            'ADJ(P)',
            '${widget.riskResult.collectionAreas['ADJP']?.toStringAsFixed(2)} m²'),
        _buildDataRow(
            'ADJ(T) - Adjacent structure collection area (Telecom)',
            'ADJ(T)',
            '${widget.riskResult.collectionAreas['ADJT']?.toStringAsFixed(2)} m²'),
      ],
    );
  }

  Widget _buildDangerousEventsCard() {
    return _buildSectionCard(
      'Annual Number of Dangerous Events',
      Icons.flash_on,
      Colors.orange,
      [
        _buildDataRow('ND - Flashes to the structure', 'ND',
            widget.riskResult.nd.toStringAsFixed(4)),
        _buildDataRow('NM - Flashes near the structure', 'NM',
            widget.riskResult.nm.toStringAsFixed(4)),
        const Divider(),
        _buildDataRow('NL(P) - Flashes to power line', 'NL(P)',
            widget.riskResult.nl_p.toStringAsFixed(4)),
        _buildDataRow('NL(T) - Flashes to telecom line', 'NL(T)',
            widget.riskResult.nl_t.toStringAsFixed(4)),
        const Divider(),
        _buildDataRow('NI(P/T) - Flashes near lines', 'NI',
            widget.riskResult.ni.toStringAsFixed(4)),
        const Divider(),
        _buildDataRow('NDJ(P) - Flashes to adjacent structure (Power)',
            'NDJ(P)', widget.riskResult.ndj_p.toStringAsFixed(4)),
        _buildDataRow('NDJ(T) - Flashes to adjacent structure (Telecom)',
            'NDJ(T)', widget.riskResult.ndj_t.toStringAsFixed(4)),
      ],
    );
  }

  Widget _buildRiskAnalysisCard() {
    return _buildSectionCard(
      'Risk Before Protection',
      Icons.assessment,
      Colors.red,
      [
        _buildDataRow('R1 - Risk of Loss of Human Life', 'R1',
            '${widget.riskResult.r1.toStringAsExponential(2)} (Tolerable: ${widget.riskResult.tolerableR1.toStringAsExponential(0)})'),
        _buildDataRow('R2 - Risk of Loss of Public Service', 'R2',
            '${widget.riskResult.r2.toStringAsExponential(2)} (Tolerable: 1.00E-3)'),
        _buildDataRow('R3 - Risk of Loss of Cultural Heritage', 'R3',
            '${widget.riskResult.r3.toStringAsExponential(2)} (Tolerable: 1.00E-4)'),
        _buildDataRow('R4 - Risk of Economic Loss', 'R4',
            '${widget.riskResult.r4.toStringAsExponential(2)} (Tolerable: 1.00E-3)'),
        const Divider(),
        _buildDataRow(
            'Protection Required?',
            '',
            widget.riskResult.r1 > widget.riskResult.tolerableR1
                ? 'YES'
                : 'NO'),
        _buildDataRow('Recommended Protection Level', '',
            widget.riskResult.protectionLevel),
      ],
    );
  }

  Widget _buildAfterProtectionCard() {
    return _buildSectionCard(
      'Risk After Protection Measures',
      Icons.shield,
      Colors.green,
      [
        _buildDataRow('R1 (After) - Risk of Loss of Human Life', 'R1',
            '${widget.riskResult.r1AfterProtection.toStringAsExponential(2)}'),
        _buildDataRow('R2 (After) - Risk of Loss of Public Service', 'R2',
            '${widget.riskResult.r2AfterProtection.toStringAsExponential(2)}'),
        _buildDataRow(
            'R3 (After) - Risk of Loss of Cultural Heritage',
            'R3',
            '${widget.riskResult.r3AfterProtection.toStringAsExponential(2)}'),
        _buildDataRow('R4 (After) - Risk of Economic Loss', 'R4',
            '${widget.riskResult.r4AfterProtection.toStringAsExponential(2)}'),
        const Divider(),
        _buildDataRow('R1 Reduction', '',
            '${((1 - widget.riskResult.r1AfterProtection / widget.riskResult.r1) * 100).toStringAsFixed(1)}%'),
        _buildDataRow('R2 Reduction', '',
            '${((1 - widget.riskResult.r2AfterProtection / widget.riskResult.r2) * 100).toStringAsFixed(1)}%'),
        _buildDataRow('R4 Reduction', '',
            '${((1 - widget.riskResult.r4AfterProtection / widget.riskResult.r4) * 100).toStringAsFixed(1)}%'),
      ],
    );
  }

  Widget _buildCostBenefitCard() {
    return _buildSectionCard(
      'Cost-Benefit Analysis',
      Icons.attach_money,
      Colors.amber,
      [
        _buildDataRow('Total Cost of Structure', 'Ctotal',
            '\$${widget.riskResult.totalCostOfStructure.toStringAsFixed(2)} million USD'),
        const Divider(),
        _buildDataRow('CL - Cost of Loss Before Protection', 'CL',
            '\$${widget.riskResult.costOfLossBeforeProtection.toStringAsFixed(4)} million USD'),
        _buildDataRow('CRL - Cost of Loss After Protection', 'CRL',
            '\$${widget.riskResult.costOfLossAfterProtection.toStringAsFixed(4)} million USD'),
        _buildDataRow('CPM - Annual Cost of Protection Measures', 'CPM',
            '\$${widget.riskResult.annualCostOfProtection.toStringAsFixed(4)} million USD'),
        const Divider(),
        _buildDataRow('SM - Annual Savings (CL - CPM - CRL)', 'SM',
            '\$${widget.riskResult.annualSavings.toStringAsFixed(4)} million USD'),
        const Divider(),
        _buildDataRow('Is Protection Economical?', '',
            widget.riskResult.isProtectionEconomical ? 'YES' : 'NO'),
      ],
    );
  }

  // Removed _buildZoneParametersTab() - zones tab eliminated

  Widget _buildSectionCard(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Row(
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
                            fontSize: 15,
                            color: color,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: children),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String parameter, String symbol, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              parameter,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                    fontSize: 13,
                  ),
            ),
          ),
          if (symbol.isNotEmpty) ...[
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                symbol,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2196F3),
                      fontSize: 12,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            flex: 4,
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[900],
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: const Color(0xFF2196F3).withOpacity(0.2), width: 1),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFF2196F3).withOpacity(0.05),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2196F3).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.info_outline, color: Color(0xFF2196F3), size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  'Disclaimer',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: const Color(0xFF2196F3),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'The IEC lightning risk assessment calculator is intended to assist in the analysis of various criteria to determine the risk of loss due to lightning. It is not possible to cover each special design element that may render a structure more or less susceptible to lightning damage. In special cases, personal and economic factors may be very important and should be considered in addition to the assessment obtained by use of this tool. It is intended that this tool be used in conjunction with the written standard IEC62305-2.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                    fontSize: 12,
                    height: 1.4,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
