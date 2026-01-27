import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class PlantHealthPieChart extends StatelessWidget {
  final int healthyCount;
  final int diseasedCount;

  const PlantHealthPieChart({
    super.key,
    required this.healthyCount,
    required this.diseasedCount,
  });

  @override
  Widget build(BuildContext context) {
    final total = healthyCount + diseasedCount;
    // Eviter la division par zéro
    if (total == 0) {
        return const Center(child: Text('Aucune donnée', style: TextStyle(color: Colors.grey)));
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 30,
        sections: [
          PieChartSectionData(
            color: AppColors.primary,
            value: healthyCount.toDouble(),
            title: '${((healthyCount / total) * 100).toStringAsFixed(0)}%',
            radius: 40,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            color: Colors.redAccent,
            value: diseasedCount.toDouble(),
            title: '${((diseasedCount / total) * 100).toStringAsFixed(0)}%',
            radius: 40,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityBarChart extends StatelessWidget {
  final List<int> weeklyActivity; // 7 jours

  const ActivityBarChart({
    super.key,
    required this.weeklyActivity,
  });

  @override
  Widget build(BuildContext context) {
    // Trouver le max pour l'échelle
    final maxActivity = weeklyActivity.reduce((curr, next) => curr > next ? curr : next);
    final maxY = (maxActivity > 0 ? maxActivity : 5).toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY + 1,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
             tooltipBgColor: Colors.blueGrey,
             getTooltipItem: (group, groupIndex, rod, rodIndex) {
               return BarTooltipItem(
                 rod.toY.round().toString(),
                 const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
               );
             },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                const style = TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                );
                // Jours de la semaine, J-6 à Aujourd'hui
                final date = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
                 // Lettre du jour (L, M, M, J, V, S, D)
                String text;
                switch (date.weekday) {
                    case 1: text = 'L'; break;
                    case 2: text = 'M'; break;
                    case 3: text = 'M'; break;
                    case 4: text = 'J'; break;
                    case 5: text = 'V'; break;
                    case 6: text = 'S'; break;
                    case 7: text = 'D'; break;
                    default: text = '';
                }
                
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 4,
                  child: Text(text, style: style),
                );
              },
              reservedSize: 20,
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: weeklyActivity.asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: e.value.toDouble(),
                color: e.value > 0 ? AppColors.secondary : Colors.grey.withOpacity(0.3),
                width: 12,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6), 
                    topRight: Radius.circular(6)
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
