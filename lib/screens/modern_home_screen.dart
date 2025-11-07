import 'package:flutter/material.dart';
import '../widgets/modern_risk_form.dart';
import '../widgets/modern_results_display.dart';
import '../models/risk_result.dart';
import '../models/zone_parameters.dart';

class ModernHomeScreen extends StatefulWidget {
  const ModernHomeScreen({super.key});

  @override
  State<ModernHomeScreen> createState() => _ModernHomeScreenState();
}

class _ModernHomeScreenState extends State<ModernHomeScreen>
    with TickerProviderStateMixin {
  RiskResult? riskResult;
  ZoneParameters? zoneParameters;
  bool isCalculating = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Rebuild when tab changes to update IndexedStack index
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void onRiskCalculated(RiskResult result, ZoneParameters zone) {
    setState(() {
      riskResult = result;
      zoneParameters = zone;
      isCalculating = false;
    });
    // Auto-switch to results tab
    _tabController.animateTo(1);
  }

  void onCalculationStarted() {
    setState(() {
      isCalculating = true;
      riskResult = null;
      zoneParameters = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF2196F3), // Blue
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.flash_on,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Lightning Risk Assessment',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'IEC 62305-2 Calculator',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.7),
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.normal,
          ),
          tabs: const [
            Tab(
              icon: Icon(Icons.calculate, size: 20),
              text: 'Assessment',
              height: 48,
            ),
            Tab(
              icon: Icon(Icons.assessment, size: 20),
              text: 'Results',
              height: 48,
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tabController.index,
        children: [
          // Tab 1: Risk Assessment Form
          _FormTab(
            key: const ValueKey('risk_form'),
            onRiskCalculated: onRiskCalculated,
            onCalculationStarted: onCalculationStarted,
            isCalculating: isCalculating,
          ),

          // Tab 2: Results & Report
          riskResult != null && zoneParameters != null
              ? ModernResultsDisplay(
                  riskResult: riskResult!,
                  zoneParameters: zoneParameters!,
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.assessment_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Results Yet',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.grey[600],
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Complete the risk assessment to view results',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[500],
                            ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => _tabController.animateTo(0),
                        icon: const Icon(Icons.calculate),
                        label: const Text('Start Assessment'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }
}

// Wrapper widget to preserve form state when switching tabs
class _FormTab extends StatefulWidget {
  final Function(RiskResult, ZoneParameters) onRiskCalculated;
  final VoidCallback onCalculationStarted;
  final bool isCalculating;

  const _FormTab({
    super.key,
    required this.onRiskCalculated,
    required this.onCalculationStarted,
    required this.isCalculating,
  });

  @override
  State<_FormTab> createState() => _FormTabState();
}

class _FormTabState extends State<_FormTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return ModernRiskForm(
      onRiskCalculated: widget.onRiskCalculated,
      onCalculationStarted: widget.onCalculationStarted,
      isCalculating: widget.isCalculating,
    );
  }
}
