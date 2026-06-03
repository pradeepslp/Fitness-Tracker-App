import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class WeeklyChartWidget extends StatefulWidget {
  final String title;
  final List<double> values; // 7 values for Sun to Sat
  final String unit;
  final Color primaryColor;

  const WeeklyChartWidget({
    Key? key,
    required this.title,
    required this.values,
    required this.unit,
    required this.primaryColor,
  }) : super(key: key);

  @override
  State<WeeklyChartWidget> createState() => _WeeklyChartWidgetState();
}

class _WeeklyChartWidgetState extends State<WeeklyChartWidget> {
  String _chartType = 'Bar'; // 'Line', 'Bar', 'Pie'
  final List<String> _days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  Widget build(BuildContext buildContext) {
    final isThemeDark = Theme.of(buildContext).brightness == Brightness.dark;
    
    // Check if we have non-zero data
    final double total = widget.values.fold(0.0, (sum, val) => sum + val);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isThemeDark ? AppConstants.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isThemeDark
              ? Colors.white.withOpacity(0.05)
              : Colors.grey.shade100,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Title and Toggle Segment
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: widget.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    total > 0
                        ? "Total: ${total.toStringAsFixed(total % 1 == 0 ? 0 : 1)} ${widget.unit}"
                        : "No data recorded",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              // Segmented Toggle Button
              Container(
                decoration: BoxDecoration(
                  color: isThemeDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: ['Bar', 'Line', 'Pie'].map((type) {
                    final isSelected = _chartType == type;
                    return GestureDetector(
                      onTap: () => setState(() => _chartType = type),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isThemeDark ? AppConstants.primaryGreen : Colors.white)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: isSelected && !isThemeDark
                              ? [
                                  BoxShadow(
                                    color: Colors.grey.shade200,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                        child: Text(
                          type,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? (isThemeDark ? Colors.black : Colors.black)
                                : (isThemeDark ? Colors.grey : Colors.grey.shade600),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Chart view port
          SizedBox(
            height: 200,
            child: total == 0
                ? Center(
                    child: Text(
                      "No activity log found for this week",
                      style: TextStyle(
                        color: isThemeDark
                            ? AppConstants.darkTextSecondary
                            : AppConstants.lightTextSecondary,
                        fontSize: 13,
                      ),
                    ),
                  )
                : _buildChart(isThemeDark),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(bool isThemeDark) {
    switch (_chartType) {
      case 'Line':
        return _buildLineChart(isThemeDark);
      case 'Pie':
        return _buildPieChart(isThemeDark);
      case 'Bar':
      default:
        return _buildBarChart(isThemeDark);
    }
  }

  // --- BAR CHART ---
  Widget _buildBarChart(bool isThemeDark) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: _getMaxY() * 1.2,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => isThemeDark ? AppConstants.darkSurface : Colors.white,
            tooltipBorder: BorderSide(
              color: isThemeDark ? Colors.white12 : Colors.grey.shade200,
            ),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${_days[group.x.toInt()]}\n',
                TextStyle(
                  color: isThemeDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                children: <TextSpan>[
                  TextSpan(
                    text: '${rod.toY.toStringAsFixed(rod.toY % 1 == 0 ? 0 : 1)} ${widget.unit}',
                    style: TextStyle(
                      color: widget.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < _days.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      _days[index],
                      style: TextStyle(
                        color: isThemeDark ? Colors.grey : Colors.grey.shade600,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(
          widget.values.length,
          (index) => BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: widget.values[index],
                color: widget.primaryColor,
                width: 14,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: _getMaxY() * 1.2,
                  color: isThemeDark ? Colors.white.withOpacity(0.03) : Colors.grey.shade100,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- LINE CHART ---
  Widget _buildLineChart(bool isThemeDark) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isThemeDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200,
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < _days.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      _days[index],
                      style: TextStyle(
                        color: isThemeDark ? Colors.grey : Colors.grey.shade600,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: 6,
        minY: 0,
        maxY: _getMaxY() * 1.2,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => isThemeDark ? AppConstants.darkSurface : Colors.white,
            tooltipBorder: BorderSide(
              color: isThemeDark ? Colors.white12 : Colors.grey.shade200,
            ),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '${_days[spot.x.toInt()]}\n',
                  TextStyle(
                    color: isThemeDark ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: '${spot.y.toStringAsFixed(spot.y % 1 == 0 ? 0 : 1)} ${widget.unit}',
                      style: TextStyle(
                        color: widget.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              widget.values.length,
              (index) => FlSpot(index.toDouble(), widget.values[index]),
            ),
            isCurved: true,
            color: widget.primaryColor,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: widget.primaryColor.withOpacity(0.15),
            ),
          ),
        ],
      ),
    );
  }

  // --- PIE CHART ---
  Widget _buildPieChart(bool isThemeDark) {
    final double total = widget.values.fold(0.0, (sum, val) => sum + val);

    final colors = [
      AppConstants.primaryGreen,
      AppConstants.secondaryBlue,
      AppConstants.accentOrange,
      Colors.purple,
      Colors.pink,
      Colors.teal,
      Colors.redAccent,
    ];

    return Row(
      children: [
        // Pie Chart Visual
        Expanded(
          flex: 4,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 40,
              sections: List.generate(widget.values.length, (index) {
                final double value = widget.values[index];
                final double percentage = total > 0 ? (value / total) * 100 : 0;
                
                return PieChartSectionData(
                  color: colors[index % colors.length],
                  value: value > 0 ? value : 0.001, // Prevent 0-value rendering issues
                  title: percentage > 8 ? '${percentage.toInt()}%' : '',
                  radius: 45,
                  titleStyle: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Legends
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.values.length, (index) {
                final double value = widget.values[index];
                if (value == 0) return const SizedBox();
                
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors[index % colors.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${_days[index]}: ${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isThemeDark
                              ? AppConstants.darkTextSecondary
                              : AppConstants.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  double _getMaxY() {
    double max = 10;
    for (var val in widget.values) {
      if (val > max) max = val;
    }
    return max;
  }
}
