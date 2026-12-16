import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  int _selectedPeriod = 0;

  final List<BarChartGroupData> _hourlyData = List.generate(24, (i) {
    final values = [
      0.3, 0.2, 0.15, 0.12, 0.1, 0.18,
      0.5, 0.9, 1.2, 1.5, 1.8, 2.1,
      2.3, 2.0, 1.9, 1.7, 1.5, 1.8,
      2.0, 1.9, 1.5, 1.2, 0.8, 0.5
    ];
    return BarChartGroupData(
      x: i,
      barRods: [
        BarChartRodData(
          toY: values[i],
          gradient: const LinearGradient(
            colors: [AppColors.cleanBlue, AppColors.energyGreen],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          width: 9,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ],
    );
  });

  final List<BarChartGroupData> _weeklyData = List.generate(7, (i) {
    final values = [12.3, 15.6, 11.2, 18.4, 14.7, 20.1, 16.8];
    return BarChartGroupData(
      x: i,
      barRods: [
        BarChartRodData(
          toY: values[i],
          gradient: const LinearGradient(
            colors: [AppColors.cleanBlue, AppColors.energyGreen],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          width: 20,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  });

  final List<BarChartGroupData> _monthlyData = List.generate(12, (i) {
    final values = [280, 310, 260, 340, 290, 380, 420, 410, 350, 300, 280, 342];
    return BarChartGroupData(
      x: i,
      barRods: [
        BarChartRodData(
          toY: values[i].toDouble(),
          gradient: const LinearGradient(
            colors: [AppColors.cleanBlue, AppColors.energyGreen],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          width: 14,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
        ),
      ],
    );
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    child: Column(
                      children: [
                        _buildPeriodSelector(context),
                        const SizedBox(height: 18),
                        _buildChart(context),
                        const SizedBox(height: 18),
                        _buildSummaryCards(context),
                        const SizedBox(height: 18),
                        _buildConsumptionLog(context),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Iconsax.clock5, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.get('historyTitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  l.get('historySubtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(BuildContext context) {
    final l = AppLocalizations.of(context);
    final periods = [
      l.get('periodToday'),
      l.get('periodWeek'),
      l.get('periodMonth'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: List.generate(
          3,
          (i) => Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  gradient: _selectedPeriod == i
                      ? const LinearGradient(
                          colors: [AppColors.cleanBlue, AppColors.energyGreen],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  periods[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: _selectedPeriod == i
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context) {
    final l = AppLocalizations.of(context);
    final periods = [
      l.get('periodToday'),
      l.get('periodWeek'),
      l.get('periodMonth'),
    ];

    final barGroups = _selectedPeriod == 0
        ? _hourlyData
        : _selectedPeriod == 1
            ? _weeklyData
            : _monthlyData;

    final titles = _selectedPeriod == 0
        ? ['0h', '4h', '8h', '12h', '16h', '20h']
        : _selectedPeriod == 1
            ? [
                l.get('dayMon'),
                l.get('dayTue'),
                l.get('dayWed'),
                l.get('dayThu'),
                l.get('dayFri'),
                l.get('daySat'),
                l.get('daySun'),
              ]
            : [
                l.get('monthJan'),
                l.get('monthMar'),
                l.get('monthMay'),
                l.get('monthJul'),
                l.get('monthSep'),
                l.get('monthNov'),
              ];

    final maxY = _selectedPeriod == 0
        ? 3.0
        : _selectedPeriod == 1
            ? 25.0
            : 450.0;

    final yLabel = _selectedPeriod == 0
        ? l.get('unitKw')
        : _selectedPeriod == 1
            ? l.get('unitKwhDay')
            : l.get('unitKwhMonth');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.cleanBlue.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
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
                '${periods[_selectedPeriod]} — ${l.get('chartTitle')} ($yLabel)',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.cleanBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.cleanBlue, AppColors.energyGreen],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      yLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                barGroups: barGroups,
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: Colors.grey.withValues(alpha: 0.12),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (v, _) {
                        int idx = v.toInt();
                        String? label;
                        if (_selectedPeriod == 0 &&
                            idx % 4 == 0 &&
                            idx ~/ 4 < titles.length) {
                          label = titles[idx ~/ 4];
                        } else if (_selectedPeriod == 1 &&
                            idx < titles.length) {
                          label = titles[idx];
                        } else if (_selectedPeriod == 2 &&
                            idx % 2 == 0 &&
                            idx ~/ 2 < titles.length) {
                          label = titles[idx ~/ 2];
                        }
                        return label != null
                            ? Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  label,
                                  style: const TextStyle(
                                      fontSize: 9,
                                      color: AppColors.textSecondary),
                                ),
                              )
                            : const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 34,
                      getTitlesWidget: (v, _) => Text(
                        v.toStringAsFixed(_selectedPeriod == 2 ? 0 : 1),
                        style: const TextStyle(
                            fontSize: 9, color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(enabled: true),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = _selectedPeriod == 0
        ? [
            (
              '47.3 ${l.get('unitKwh')}',
              '260.15 ${l.get('unitDzd')}',
              '${l.get('peak')}: 2.84 ${l.get('unitKw')}',
            )
          ]
        : _selectedPeriod == 1
            ? [
                (
                  '109 ${l.get('unitKwh')}',
                  '599.50 ${l.get('unitDzd')}',
                  l.get('peakSaturday'),
                )
              ]
            : [
                (
                  '3,728 ${l.get('unitKwh')}',
                  '20,504 ${l.get('unitDzd')}',
                  l.get('peakJuly'),
                )
              ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.techDarkBlue, AppColors.techDarkBlueMid],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: _buildSumCard(Iconsax.flash_1, l.get('energy'), data[0].$1,
                AppColors.cleanBlue),
          ),
          _buildDivider(),
          Expanded(
            child: _buildSumCard(Iconsax.money_recive, l.get('cost'), data[0].$2,
                AppColors.energyGreen),
          ),
          _buildDivider(),
          Expanded(
            child: _buildSumCard(Iconsax.chart_1, l.get('peak'), data[0].$3,
                AppColors.cleanBlueLight),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 44,
      color: Colors.white.withValues(alpha: 0.12),
    );
  }

  Widget _buildSumCard(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildConsumptionLog(BuildContext context) {
    final l = AppLocalizations.of(context);
    final todayLabel = l.get('periodToday');

    final logs = [
      ('$todayLabel 12:00–13:00', '2.84 ${l.get('unitKw')}', '2.84 ${l.get('unitKwh')}', AppColors.warning),
      ('$todayLabel 11:00–12:00', '2.21 ${l.get('unitKw')}', '2.21 ${l.get('unitKwh')}', AppColors.cleanBlue),
      ('$todayLabel 10:00–11:00', '1.80 ${l.get('unitKw')}', '1.80 ${l.get('unitKwh')}', AppColors.energyGreen),
      ('$todayLabel 09:00–10:00', '1.50 ${l.get('unitKw')}', '1.50 ${l.get('unitKwh')}', AppColors.cleanBlue),
      ('$todayLabel 08:00–09:00', '1.20 ${l.get('unitKw')}', '1.20 ${l.get('unitKwh')}', AppColors.energyGreen),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.get('consumptionLog'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
              ),
            ],
          ),
          child: Column(
            children: logs.asMap().entries.map((e) {
              final i = e.key;
              final log = e.value;
              return Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: log.$4.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Iconsax.flash_1, color: log.$4, size: 18),
                    ),
                    title: Text(
                      log.$1,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      '${l.get('energyLabel')} ${log.$3}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
                    trailing: Text(
                      log.$2,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: log.$4,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (i < logs.length - 1)
                    Divider(
                      indent: 16,
                      endIndent: 16,
                      height: 0,
                      color: Colors.grey.withValues(alpha: 0.1),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
