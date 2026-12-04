import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/goal.dart';

/// Cumulative balance of a goal over time.
class SavingsChart extends StatelessWidget {
  const SavingsChart({super.key, required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final sorted = [...goal.contributions]
      ..sort((a, b) => a.date.compareTo(b.date));
    if (sorted.length < 2) {
      return const SizedBox(
        height: 160,
        child: Center(
          child: Text(
            'Add a few deposits to see your trend',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final start = goal.createdAt;
    var running = 0.0;
    final spots = <FlSpot>[const FlSpot(0, 0)];
    for (final c in sorted) {
      running += c.amount;
      spots.add(FlSpot(c.date.difference(start).inHours / 24, running));
    }
    final maxY = (goal.target > running ? goal.target : running) * 1.1;

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.border,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(show: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: goal.target,
                color: goal.color.withValues(alpha: 0.5),
                strokeWidth: 1,
                dashArray: [6, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  style: TextStyle(
                    color: goal.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  labelResolver: (_) =>
                      'Target ${Fmt.moneyCompact(goal.target)}',
                ),
              ),
            ],
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.surfaceHigh,
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    Fmt.money(s.y),
                    const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: goal.color,
              barWidth: 3,
              dotData: FlDotData(
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 3.5,
                  color: AppColors.background,
                  strokeColor: goal.color,
                  strokeWidth: 2,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    goal.color.withValues(alpha: 0.28),
                    goal.color.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 600),
      ),
    );
  }
}
