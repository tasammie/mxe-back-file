

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CandleData {
  final DateTime date;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;
  final double marketCap;

  CandleData({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
    required this.marketCap,
  });
}

class LineCryptoChart extends StatefulWidget {
  final List<CandleData> chartData;

  const LineCryptoChart({super.key, required this.chartData});

  @override
  State<LineCryptoChart> createState() => _LineCryptoChartState();
}

class _LineCryptoChartState extends State<LineCryptoChart> {
  CandleData? selectedCandle;
  final NumberFormat volumeFormat = NumberFormat.compact();
  final NumberFormat marketCapFormat =
      NumberFormat.compactCurrency(symbol: '\$');

  @override
  Widget build(BuildContext context) {
    if (widget.chartData.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final spots = widget.chartData.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.close);
    }).toList();

    double minY =
        widget.chartData.map((c) => c.low).reduce((a, b) => a < b ? a : b);
    double maxY =
        widget.chartData.map((c) => c.high).reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        // Fixed height tooltip container
        Container(
          height: 60, // Fixed height to prevent overlap
          margin: const EdgeInsets.only(bottom: 10),
          child: selectedCandle != null
              ? Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTooltipRow('Volume',
                          volumeFormat.format(selectedCandle!.volume)),
                      _buildTooltipRow('Market Cap',
                          marketCapFormat.format(selectedCandle!.marketCap)),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        // Fixed height chart container
        SizedBox(
          height: 220, // Fixed height for chart
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              final animatedSpots =
                  spots.map((spot) => FlSpot(spot.x, spot.y * value)).toList();
              return LineChart(
                LineChartData(
                  minY: minY * value,
                  maxY: maxY * value,
                  gridData: FlGridData(show: false),
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchCallback: (event, response) {
                      if (response == null ||
                          response.lineBarSpots == null ||
                          response.lineBarSpots!.isEmpty) {
                        setState(() => selectedCandle = null);
                        return;
                      }
                      final index = response.lineBarSpots!.first.x.toInt();
                      if (index >= 0 && index < widget.chartData.length) {
                        setState(
                            () => selectedCandle = widget.chartData[index]);
                      }
                    },
                    getTouchedSpotIndicator: (barData, indicators) {
                      return indicators.map((index) {
                        return TouchedSpotIndicatorData(
                          FlLine(color: Colors.blue, strokeWidth: 2),
                          FlDotData(show: true),
                        );
                      }).toList();
                    },
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: animatedSpots,
                      isCurved: true,
                      color: widget.chartData.last.close >
                              widget.chartData.first.open
                          ? Colors.blue
                          : Colors.red,
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTooltipRow(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ',
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}
