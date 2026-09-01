import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/core/constants/constants.dart';

class DashboardOverview extends StatelessWidget {
  const DashboardOverview({super.key});

  static final List<_ChartPoint> _chartData = [
    const _ChartPoint(label: 'Jan', achats: 48, ventes: 34),
    const _ChartPoint(label: 'Fév', achats: 62, ventes: 45),
    const _ChartPoint(label: 'Mar', achats: 55, ventes: 52),
    const _ChartPoint(label: 'Avr', achats: 71, ventes: 58),
    const _ChartPoint(label: 'Mai', achats: 65, ventes: 61),
    const _ChartPoint(label: 'Juin', achats: 78, ventes: 64),
    const _ChartPoint(label: 'Juil', achats: 74, ventes: 69),
    const _ChartPoint(label: 'Août', achats: 86, ventes: 73),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: Colors.grey[50],
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rapports First Parc',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.grey[900],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Aperçu synthétique des stocks et indicateurs opérationnels',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _SummaryCard(
                  label: 'Commande fournisseur',
                  mainValue: '17 582',
                  subtitle: 'Produits suivis',
                  icon: Icons.inventory_2_outlined,
                  color: primaryColor,
                ),
                _SummaryCard(
                  label: 'Stock non traité',
                  mainValue: '349',
                  subtitle: 'Articles',
                  icon: Icons.warning_amber,
                  color: Colors.orange.shade400,
                ),
                _SummaryCard(
                  label: 'Réappro urgents',
                  mainValue: '87',
                  subtitle: 'Alertes',
                  icon: Icons.refresh_outlined,
                  color: Colors.purple.shade400,
                ),
                _SummaryCard(
                  label: 'Stocks négatifs',
                  mainValue: '5',
                  subtitle: 'Sites',
                  icon: Icons.trending_down,
                  color: Colors.red.shade400,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Évolution de stock',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        children: [
                          _LegendDot(color: primaryColor, label: 'Achats'),
                          const SizedBox(width: 12),
                          _LegendDot(
                            color: Colors.orange.shade400,
                            label: 'Ventes',
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      color: Colors.grey[50],
                      child: AspectRatio(
                        aspectRatio: 3 / 1.4,
                        child: CustomPaint(
                          painter: _LineChartPainter(data: _chartData),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _AxisLabels(data: _chartData),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _GaugeCard(
                    title: 'Taux de rotation',
                    value: 0.72,
                    color: Colors.orange.shade400,
                    description: 'Rotation stable sur 30 jours',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _GaugeCard(
                    title: 'Préparation commandes',
                    value: 0.58,
                    color: primaryColor,
                    description: 'Délai moyen 18h',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _GaugeCard(
                    title: 'Alertes traitées',
                    value: 0.86,
                    color: Colors.purple.shade400,
                    description: 'Résolution en hausse',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.mainValue,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String label;
  final String mainValue;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mainValue,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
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

class _GaugeCard extends StatelessWidget {
  const _GaugeCard({
    required this.title,
    required this.value,
    required this.color,
    required this.description,
  });

  final String title;
  final double value;
  final Color color;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            height: 90,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: value,
                  strokeWidth: 10,
                  backgroundColor: color.withOpacity(0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
                Text('${(value * 100).round()}%',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: color,
                    )),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[600],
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

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({required this.data});

  final List<_ChartPoint> data;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const double leftPadding = 36;
    const double rightPadding = 12;
    const double topPadding = 16;
    const double bottomPadding = 32;

    final double chartWidth = size.width - leftPadding - rightPadding;
    final double chartHeight = size.height - topPadding - bottomPadding;

    final double maxValue = data
        .map((point) => math.max(point.achats, point.ventes))
        .reduce(math.max);
    final double minValue = data
        .map((point) => math.min(point.achats, point.ventes))
        .reduce(math.min);
    final double baseRange = (maxValue - minValue).abs();
    final double padding = baseRange == 0 ? 10 : baseRange * 0.15;
    final double adjustedMin = minValue - padding;
    final double adjustedMax = maxValue + padding;
    final double range = (adjustedMax - adjustedMin).abs().clamp(1, double.infinity);

    double valueToY(double value) {
      final double normalized = (value - adjustedMin) / range;
      return topPadding + (1 - normalized) * chartHeight;
    }

    double indexToX(int index) {
      final double progress =
          data.length == 1 ? 0 : index / (data.length - 1);
      return leftPadding + progress * chartWidth;
    }

    final Paint axisPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1.2;
    final Paint gridPaint = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = 1;

    // Axes
    canvas.drawLine(
      Offset(leftPadding, topPadding),
      Offset(leftPadding, size.height - bottomPadding),
      axisPaint,
    );
    canvas.drawLine(
      Offset(leftPadding, size.height - bottomPadding),
      Offset(size.width - rightPadding, size.height - bottomPadding),
      axisPaint,
    );

    const int horizontalDivisions = 4;
    for (int i = 0; i <= horizontalDivisions; i++) {
      final double y =
          topPadding + chartHeight * (i / horizontalDivisions);
      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        gridPaint..color = gridPaint.color.withOpacity(i == horizontalDivisions ? 1 : 0.6),
      );

      final double labelValue =
          adjustedMax - (range / horizontalDivisions) * i;
      final TextPainter labelPainter = TextPainter(
        text: TextSpan(
          text: labelValue.round().toString(),
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 11,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(
        canvas,
        Offset(
          leftPadding - labelPainter.width - 6,
          y - labelPainter.height / 2,
        ),
      );
    }

    final Path achatsPath = Path();
    final Path achatsFill = Path();
    final Path ventesPath = Path();

    for (int i = 0; i < data.length; i++) {
      final _ChartPoint point = data[i];
      final double x = indexToX(i);
      final double achatsY = valueToY(point.achats);
      final double ventesY = valueToY(point.ventes);

      if (i == 0) {
        achatsPath.moveTo(x, achatsY);
        ventesPath.moveTo(x, ventesY);
        achatsFill.moveTo(x, size.height - bottomPadding);
        achatsFill.lineTo(x, achatsY);
      } else {
        achatsPath.lineTo(x, achatsY);
        ventesPath.lineTo(x, ventesY);
        achatsFill.lineTo(x, achatsY);
      }

      if (i == data.length - 1) {
        achatsFill.lineTo(x, size.height - bottomPadding);
        achatsFill.close();
      }
    }

    final Rect shaderBounds = Rect.fromLTWH(
      leftPadding,
      topPadding,
      chartWidth,
      chartHeight,
    );

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          primaryColor.withOpacity(0.25),
          primaryColor.withOpacity(0.04),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(shaderBounds)
      ..style = PaintingStyle.fill;
    canvas.drawPath(achatsFill, fillPaint);

    final Paint achatsPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(achatsPath, achatsPaint);

    final Paint ventesPaint = Paint()
      ..color = Colors.orange.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(ventesPath, ventesPaint);

    final Paint achatsMarker = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;
    final Paint ventesMarker = Paint()
      ..color = Colors.orange.shade400
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final double x = indexToX(i);
      canvas.drawCircle(
        Offset(x, valueToY(data[i].achats)),
        4,
        achatsMarker,
      );
      canvas.drawCircle(
        Offset(x, valueToY(data[i].ventes)),
        3.2,
        ventesMarker,
      );
    }

    Offset achatsLastPoint = Offset(
      indexToX(data.length - 1),
      valueToY(data.last.achats),
    );
    Offset ventesLastPoint = Offset(
      indexToX(data.length - 1),
      valueToY(data.last.ventes),
    );

    void paintValueTag(
      Offset anchor,
      double value,
      Color color,
    ) {
      final TextPainter valuePainter = TextPainter(
        text: TextSpan(
          text: value.toStringAsFixed(0),
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final Size tagSize = Size(
        valuePainter.width + 12,
        valuePainter.height + 8,
      );
      final RRect tagRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: anchor + const Offset(0, -18),
          width: tagSize.width,
          height: tagSize.height,
        ),
        const Radius.circular(12),
      );

      final Paint tagPaint = Paint()..color = color;
      canvas.drawRRect(tagRect, tagPaint);
      valuePainter.paint(
        canvas,
        Offset(
          tagRect.left + (tagSize.width - valuePainter.width) / 2,
          tagRect.top + (tagSize.height - valuePainter.height) / 2,
        ),
      );
    }

    paintValueTag(achatsLastPoint, data.last.achats, primaryColor);
    paintValueTag(ventesLastPoint, data.last.ventes, Colors.orange.shade400);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}

class _AxisLabels extends StatelessWidget {
  const _AxisLabels({required this.data});

  final List<_ChartPoint> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final TextStyle labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.grey[600],
          fontWeight: FontWeight.w600,
        ) ??
        TextStyle(
          color: Colors.grey[600],
          fontSize: 11,
          fontWeight: FontWeight.w600,
        );

    return Row(
      children: [
        const SizedBox(width: 36),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: data
                .map(
                  (point) => Text(
                    point.label,
                    style: labelStyle,
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}

class _ChartPoint {
  const _ChartPoint({
    required this.label,
    required this.achats,
    required this.ventes,
  });

  final String label;
  final double achats;
  final double ventes;
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

