import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/error_retry_widget.dart';
import '../../insights/adapters/driving/state/insights_notifier.dart';
import '../../insights/domain/models/prediction.dart';
import '../../../main.dart' show sl;

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  late final InsightsNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = sl<InsightsNotifier>();
    _notifier.addListener(_onNotifierChanged);
    if (_notifier.status == InsightsStatus.initial) {
      _notifier.loadPredictions();
    }
  }

  void _onNotifierChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifier.removeListener(_onNotifierChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: _notifier.status == InsightsStatus.error
            ? ErrorRetryWidget(
                message: _notifier.error.isEmpty ? 'Failed to load predictions.' : _notifier.error,
                onRetry: () => _notifier.loadPredictions(),
                icon: Icons.auto_graph_outlined,
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Predictive Insights',
                                  style: theme.textTheme.headlineMedium),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.circle,
                                      size: 8, color: AppTheme.statusOnline),
                                  const SizedBox(width: 6),
                                  Text(
                                    'AI Engine: Active • Last synchronized 2 mins ago',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.calendar_today_outlined, size: 16),
                          label: const Text('Next 30 Days'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.download_outlined, size: 16),
                          label: const Text('Export'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Main layout: KPI sidebar + chart
                    if (isDesktop)
                      _buildDesktopLayout(context)
                    else
                      _buildMobileLayout(context),

                    const SizedBox(height: 24),

                    // Highest Risk Assets section
                    _buildRiskAssetsTable(context),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI sidebar (left)
        SizedBox(
          width: 260,
          child: Column(
            children: [
              _KpiCard(
                label: 'CRITICAL RISK ASSETS',
                icon: Icons.warning_amber_outlined,
                iconColor: AppTheme.statusCritical,
                borderColor: AppTheme.statusCritical,
                value: _notifier.status == InsightsStatus.loaded
                    ? '${_notifier.criticalCount}'
                    : '—',
                delta: '+3 from last week',
                deltaPositive: false,
                subtitle: 'Require immediate inspection',
                isLoading: _notifier.status == InsightsStatus.loading,
              ),
              const SizedBox(height: 12),
              _KpiCard(
                label: 'ELEVATED RISK ASSETS',
                icon: Icons.info_outline,
                iconColor: AppTheme.statusWarning,
                borderColor: AppTheme.statusWarning,
                value: _notifier.status == InsightsStatus.loaded
                    ? '${_notifier.elevatedCount}'
                    : '—',
                delta: '-5 from last week',
                deltaPositive: true,
                subtitle: 'Schedule preventive maintenance',
                isLoading: _notifier.status == InsightsStatus.loading,
              ),
              const SizedBox(height: 12),
              _ModelAccuracyCard(
                predictions: _notifier.predictions,
                isLoading: _notifier.status == InsightsStatus.loading,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Chart (right)
        Expanded(child: _buildForecastChart(context)),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        _KpiCard(
          label: 'CRITICAL RISK ASSETS',
          icon: Icons.warning_amber_outlined,
          iconColor: AppTheme.statusCritical,
          borderColor: AppTheme.statusCritical,
          value: _notifier.status == InsightsStatus.loaded
              ? '${_notifier.criticalCount}'
              : '—',
          delta: '+3 from last week',
          deltaPositive: false,
          subtitle: 'Require immediate inspection',
          isLoading: _notifier.status == InsightsStatus.loading,
        ),
        const SizedBox(height: 12),
        _KpiCard(
          label: 'ELEVATED RISK ASSETS',
          icon: Icons.info_outline,
          iconColor: AppTheme.statusWarning,
          borderColor: AppTheme.statusWarning,
          value: _notifier.status == InsightsStatus.loaded
              ? '${_notifier.elevatedCount}'
              : '—',
          delta: '-5 from last week',
          deltaPositive: true,
          subtitle: 'Schedule preventive maintenance',
          isLoading: _notifier.status == InsightsStatus.loading,
        ),
        const SizedBox(height: 12),
        _ModelAccuracyCard(
          predictions: _notifier.predictions,
          isLoading: _notifier.status == InsightsStatus.loading,
        ),
        const SizedBox(height: 16),
        _buildForecastChart(context),
      ],
    );
  }

  Widget _buildForecastChart(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Failure Probability Forecast',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Aggregated risk curves for critical asset categories (Next 30 Days)',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: const [
                    _ChartFilterBtn(label: 'All', selected: true),
                    _ChartFilterBtn(label: 'HVAC'),
                    _ChartFilterBtn(label: 'Baggage'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 280,
              child: _FailureProbabilityChart(
                predictions: _notifier.predictions,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskAssetsTable(BuildContext context) {
    final theme = Theme.of(context);
    final highRisk = [..._notifier.predictions]
      ..sort((a, b) => b.failureProbability.compareTo(a.failureProbability));
    final top = highRisk.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Highest Risk Assets', style: theme.textTheme.titleLarge),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All Predictions',
                      style: TextStyle(color: AppTheme.primaryGreen)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_notifier.status == InsightsStatus.loading)
              const Center(child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
              ))
            else if (top.isEmpty)
              const Center(
                  child: Text('No predictions yet.',
                      style: TextStyle(color: Colors.grey)))
            else
              ...top.map((p) => _RiskAssetRow(prediction: p)),
          ],
        ),
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _KpiCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final String value;
  final String delta;
  final bool deltaPositive;
  final String subtitle;
  final bool isLoading;

  const _KpiCard({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.value,
    required this.delta,
    required this.deltaPositive,
    required this.subtitle,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey,
                      letterSpacing: 0.5),
                ),
              ),
              Icon(icon, color: iconColor, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          isLoading
              ? const SizedBox(
                  height: 32, width: 32, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(
                  value,
                  style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color),
                ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                deltaPositive ? Icons.arrow_downward : Icons.arrow_upward,
                size: 12,
                color: deltaPositive ? AppTheme.statusOnline : AppTheme.statusCritical,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  delta,
                  style: TextStyle(
                      fontSize: 12,
                      color: deltaPositive
                          ? AppTheme.statusOnline
                          : AppTheme.statusCritical),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _ModelAccuracyCard extends StatelessWidget {
  final List<Prediction> predictions;
  final bool isLoading;

  const _ModelAccuracyCard(
      {required this.predictions, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    // Simulated accuracy per category (real ML would supply these)
    const categories = [
      ('HVAC Systems', 0.96),
      ('Baggage Handling', 0.91),
      ('People Movers', 0.88),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'MODEL ACCURACY',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey,
                      letterSpacing: 0.5),
                ),
              ),
              Icon(Icons.refresh, size: 18, color: Colors.grey.shade400),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '94.2%',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...categories.map((c) => _AccuracyBar(label: c.$1, value: c.$2)),
        ],
      ),
    );
  }
}

class _AccuracyBar extends StatelessWidget {
  final String label;
  final double value;

  const _AccuracyBar({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text('${(value * 100).round()}%',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryGreen),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartFilterBtn extends StatelessWidget {
  final String label;
  final bool selected;

  const _ChartFilterBtn({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? AppTheme.primaryGreen : Colors.transparent,
        border: Border.all(
          color: selected ? AppTheme.primaryGreen : const Color(0xFFD1D5DB),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : Colors.grey,
        ),
      ),
    );
  }
}

class _FailureProbabilityChart extends StatelessWidget {
  final List<Prediction> predictions;

  const _FailureProbabilityChart({required this.predictions});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ChartPainter(
        isDark: Theme.of(context).brightness == Brightness.dark,
        predictions: predictions,
      ),
      child: Container(),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final bool isDark;
  final List<Prediction> predictions;

  _ChartPainter({required this.isDark, required this.predictions});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = isDark
          ? const Color(0xFF334155)
          : const Color(0xFFE5E7EB)
      ..strokeWidth = 1;

    final textStyle = TextStyle(
        color: isDark ? const Color(0xFF94A3B8) : Colors.grey,
        fontSize: 11);

    final padding =
        const EdgeInsets.only(left: 48, right: 16, top: 12, bottom: 32);
    final chartRect = Rect.fromLTRB(
      padding.left,
      padding.top,
      size.width - padding.right,
      size.height - padding.bottom,
    );

    // Draw horizontal grid lines and Y-axis labels
    for (int i = 0; i <= 4; i++) {
      final y = chartRect.top + (chartRect.height / 4) * i;
      canvas.drawLine(
          Offset(chartRect.left, y), Offset(chartRect.right, y), gridPaint);

      final label = '${100 - i * 25}%';
      final tp = TextPainter(
          text: TextSpan(text: label, style: textStyle),
          textDirection: ui.TextDirection.ltr)
        ..layout();
      tp.paint(canvas,
          Offset(chartRect.left - tp.width - 8, y - tp.height / 2));
    }

    // Draw X-axis labels
    final xLabels = ['Today', 'Day 7', 'Day 14', 'Day 21', 'Day 30'];
    for (int i = 0; i < xLabels.length; i++) {
      final x = chartRect.left + (chartRect.width / 4) * i;
      final tp = TextPainter(
          text: TextSpan(text: xLabels[i], style: textStyle),
          textDirection: ui.TextDirection.ltr)
        ..layout();
      tp.paint(canvas,
          Offset(x - tp.width / 2, chartRect.bottom + 8));
    }

    // Critical threshold line at 80%
    final thresholdY = chartRect.top + chartRect.height * 0.2; // 80% from top
    final thresholdPaint = Paint()
      ..color = const Color(0xFFEC4899).withValues(alpha: 0.7)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final dashWidth = 8.0, dashSpace = 4.0;
    var dx = chartRect.left;
    while (dx < chartRect.right) {
      canvas.drawLine(
          Offset(dx, thresholdY),
          Offset(math.min(dx + dashWidth, chartRect.right), thresholdY),
          thresholdPaint);
      dx += dashWidth + dashSpace;
    }
    // Threshold label
    final tpLabel = TextPainter(
        text: TextSpan(
            text: 'Critical Threshold (80%)',
            style: const TextStyle(
                color: Color(0xFFEC4899), fontSize: 10, fontWeight: FontWeight.w600)),
        textDirection: ui.TextDirection.ltr)
      ..layout();
    tpLabel.paint(
        canvas, Offset(chartRect.right - tpLabel.width - 4, thresholdY - 16));

    // Generate curve points (exponential growth-like)
    final orangeCurve = _generatePoints(chartRect, startVal: 0.15, endVal: 0.88);
    final greyCurve = _generatePoints(chartRect, startVal: 0.05, endVal: 0.62);

    _drawFilledCurve(canvas, size, orangeCurve, AppTheme.primaryGreen, chartRect.bottom);
    _drawFilledCurve(canvas, size, greyCurve, Colors.grey, chartRect.bottom);
    _drawCurve(canvas, orangeCurve, AppTheme.primaryGreen, 2.5);
    _drawCurve(canvas, greyCurve, Colors.grey.shade400, 2.5);
  }

  List<Offset> _generatePoints(Rect rect, {required double startVal, required double endVal}) {
    final points = <Offset>[];
    const steps = 50;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final val = startVal + (endVal - startVal) * math.pow(t, 2.2);
      final x = rect.left + rect.width * t;
      final y = rect.bottom - rect.height * val;
      points.add(Offset(x, y));
    }
    return points;
  }

  void _drawCurve(Canvas canvas, List<Offset> points, Color color, double width) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  void _drawFilledCurve(
      Canvas canvas, Size size, List<Offset> points, Color color, double bottom) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    final path = Path()..moveTo(points.first.dx, bottom);
    for (final p in points) {
      path.lineTo(p.dx, p.dy);
    }
    path.lineTo(points.last.dx, bottom);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChartPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.predictions.length != predictions.length;
}

class _RiskAssetRow extends StatelessWidget {
  final Prediction prediction;
  const _RiskAssetRow({required this.prediction});

  @override
  Widget build(BuildContext context) {
    final prob = prediction.failureProbability;
    Color riskColor;
    if (prob >= 70) {
      riskColor = AppTheme.statusCritical;
    } else if (prob >= 40) {
      riskColor = AppTheme.statusWarning;
    } else {
      riskColor = AppTheme.statusOnline;
    }

    final shortId = prediction.asset.name;
    final failDate = DateFormat('MMM d, yyyy').format(prediction.predictedFailureDate);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 40,
            decoration: BoxDecoration(
              color: riskColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Asset $shortId...',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Predicted failure: $failDate',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${prob.toStringAsFixed(1)}%',
              style: TextStyle(
                  color: riskColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
