import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';
import '../services/sonelgaz_calculator.dart';

class SijilScreen extends StatefulWidget {
  const SijilScreen({super.key});

  @override
  State<SijilScreen> createState() => _SijilScreenState();
}

class _SijilScreenState extends State<SijilScreen> {
  final TextEditingController _buildingMeterController =
      TextEditingController(text: '1450');
  final TextEditingController _myMeterController =
      TextEditingController(text: '280');

  bool _includeCommonAreas = true;
  int _selectedPeriod = 2; // 0: Day, 1: Week, 2: Month, 3: 3 Months

  // Sijil Saved Records
  final List<Map<String, dynamic>> _savedRecords = [
    {
      'date': '2026-11-01',
      'buildingKwh': 1520.0,
      'myKwh': 295.0,
      'percent': 19.4,
      'amountDzd': 1715.0,
      'periodKey': 'period3Months',
    },
    {
      'date': '2026-08-01',
      'buildingKwh': 1890.0,
      'myKwh': 380.0,
      'percent': 20.1,
      'amountDzd': 2280.0,
      'periodKey': 'period3Months',
    },
  ];

  @override
  void dispose() {
    _buildingMeterController.dispose();
    _myMeterController.dispose();
    super.dispose();
  }

  // Sonelgaz standard progressive tariff calculation
  double _calculateSonelgazBill(double totalKwh) {
    return SonelgazCalculator.calculateQuarterlyBill(totalKwh).totalTtc;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    final double buildingKwh =
        double.tryParse(_buildingMeterController.text.trim()) ?? 0;
    final double rawMyKwh =
        double.tryParse(_myMeterController.text.trim()) ?? 0;

    // Adding common areas share (stairs & lift) if enabled (10% overhead)
    final double effectiveMyKwh =
        _includeCommonAreas ? rawMyKwh * 1.10 : rawMyKwh;

    final bool isSharedMode = buildingKwh > 0 && buildingKwh > rawMyKwh;

    final SonelgazBillBreakdown targetBreakdown;
    final double myQuarterBill;
    final double sharePercent;

    if (isSharedMode) {
      targetBreakdown = SonelgazCalculator.calculateQuarterlyBill(buildingKwh);
      final double ratio = (effectiveMyKwh / buildingKwh).clamp(0.0, 1.0);
      myQuarterBill = targetBreakdown.totalTtc * ratio;
      sharePercent = (ratio * 100).clamp(0.0, 100.0);
    } else {
      targetBreakdown = SonelgazCalculator.calculateQuarterlyBill(effectiveMyKwh);
      myQuarterBill = targetBreakdown.totalTtc;
      sharePercent = 100.0;
    }

    final int activeTranche = isSharedMode
        ? targetBreakdown.activeTranche
        : SonelgazCalculator.calculateQuarterlyBill(effectiveMyKwh).activeTranche;

    // Calculations for different time periods
    // 3 Months = 90 days, Month = 30 days, Week = 7 days, Day = 1 day
    final double myDayPrice = myQuarterBill / 90;
    final double myWeekPrice = myQuarterBill / 90 * 7;
    final double myMonthPrice = myQuarterBill / 3;
    final double myQuarterPrice = myQuarterBill;

    final double myDayKwh = effectiveMyKwh / 90;
    final double myWeekKwh = effectiveMyKwh / 90 * 7;
    final double myMonthKwh = effectiveMyKwh / 3;
    final double myQuarterKwh = effectiveMyKwh;

    double activePrice;
    double activeKwh;
    String activePeriodLabel;
    String activePeriodKey;
    switch (_selectedPeriod) {
      case 0:
        activePrice = myDayPrice;
        activeKwh = myDayKwh;
        activePeriodKey = 'periodDay';
        activePeriodLabel = l.get('periodDay');
        break;
      case 1:
        activePrice = myWeekPrice;
        activeKwh = myWeekKwh;
        activePeriodKey = 'periodWeek';
        activePeriodLabel = l.get('periodWeek');
        break;
      case 3:
        activePrice = myQuarterPrice;
        activeKwh = myQuarterKwh;
        activePeriodKey = 'period3Months';
        activePeriodLabel = l.get('period3Months');
        break;
      default:
        activePrice = myMonthPrice;
        activeKwh = myMonthKwh;
        activePeriodKey = 'periodMonth';
        activePeriodLabel = l.get('periodMonth');
    }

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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Input card for building & apartment sub-meter
                        _buildInputCard(context),
                        const SizedBox(height: 18),

                        // Time periods selector (Day, Week, Month, 3 Months)
                        _buildPeriodSelector(context),
                        const SizedBox(height: 16),

                        // Result card with DZD price and percentage
                        _buildResultCard(
                          context: context,
                          activePrice: activePrice,
                          activeKwh: activeKwh,
                          sharePercent: sharePercent,
                          periodLabel: activePeriodLabel,
                          activeTranche: activeTranche,
                          isSharedMode: isSharedMode,
                          breakdown: targetBreakdown,
                          onSave: () {
                            setState(() {
                              _savedRecords.insert(0, {
                                'date': DateTime.now()
                                    .toString()
                                    .substring(0, 10),
                                'buildingKwh': buildingKwh,
                                'myKwh': effectiveMyKwh,
                                'percent': sharePercent,
                                'amountDzd': activePrice,
                                'periodKey': activePeriodKey,
                                'period': activePeriodLabel,
                              });
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l.get('savedSuccess')),
                                backgroundColor: AppColors.energyGreenDark,
                              ),
                            );
                          },
                          onShare: () {
                            final text =
                                '⚡ TAQA PLUS - ${l.get('sijilRecordTitle')}\n'
                                '----------------------------\n'
                                '🏢 ${l.get('sijilBuildingTotal')} ${buildingKwh.toStringAsFixed(1)} ${l.get('unitKwh')}\n'
                                '🏠 ${l.get('sijilMyShare')} ${effectiveMyKwh.toStringAsFixed(1)} ${l.get('unitKwh')} (${sharePercent.toStringAsFixed(1)}%)\n'
                                '⏱️ ${l.get('todaySummary')}: $activePeriodLabel\n'
                                '💰 ${l.get('yourShareResult')}: ${activePrice.toStringAsFixed(0)} ${l.get('unitDzd')}\n'
                                '----------------------------\n'
                                'Algeria Sonelgaz System (DZD)';
                            Clipboard.setData(ClipboardData(text: text));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l.get('receiptCopied')),
                                backgroundColor: AppColors.cleanBlue,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 18),

                        // 4 Periods Grid Summary
                        _buildPeriodsGrid(
                          context: context,
                          dayPrice: myDayPrice,
                          dayKwh: myDayKwh,
                          weekPrice: myWeekPrice,
                          weekKwh: myWeekKwh,
                          monthPrice: myMonthPrice,
                          monthKwh: myMonthKwh,
                          quarterPrice: myQuarterPrice,
                          quarterKwh: myQuarterKwh,
                        ),
                        const SizedBox(height: 20),

                        // Sijil Saved Records History
                        _buildSijilHistory(context),
                        const SizedBox(height: 16),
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.cleanBlue, AppColors.energyGreen],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Iconsax.receipt_21, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.get('sijilTitle'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  l.get('sijilSubtitle'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.cleanBlue.withValues(alpha: 0.1),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Master Building Meter Field
          Row(
            children: [
              const Icon(Iconsax.building_4,
                  color: AppColors.cleanBlue, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.get('generalMeterLabel'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _buildingMeterController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.get('generalMeterHint'),
              suffixText: l.get('unitKwh'),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // User Sub-Meter Field
          Row(
            children: [
              const Icon(Iconsax.house, color: AppColors.energyGreen, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.get('myMeterLabel'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _myMeterController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.get('myMeterHint'),
              suffixText: l.get('unitKwh'),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Common areas switch
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.cleanBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.get('commonAreaShare'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        l.get('commonAreaPercent'),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _includeCommonAreas,
                  onChanged: (v) => setState(() => _includeCommonAreas = v),
                  activeThumbColor: AppColors.cleanBlue,
                  activeTrackColor:
                      AppColors.cleanBlue.withValues(alpha: 0.3),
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
      l.get('periodDay'),
      l.get('periodWeek'),
      l.get('periodMonth'),
      l.get('period3Months'),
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
          periods.length,
          (i) => Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: _selectedPeriod == i
                      ? const LinearGradient(
                          colors: [AppColors.cleanBlue, AppColors.energyGreen],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      periods[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 10.5,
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
        ),
      ),
    );
  }

  Widget _buildResultCard({
    required BuildContext context,
    required double activePrice,
    required double activeKwh,
    required double sharePercent,
    required String periodLabel,
    required int activeTranche,
    required bool isSharedMode,
    required SonelgazBillBreakdown breakdown,
    required VoidCallback onSave,
    required VoidCallback onShare,
  }) {
    final l = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.techDarkBlue, AppColors.techDarkBlueMid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.techDarkBlue.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${l.get('yourShareResult')} ($periodLabel)',
                  style: const TextStyle(
                    color: AppColors.cleanBlueLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.energyGreen.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.energyGreen),
                  ),
                  child: Text(
                    isSharedMode
                        ? '${sharePercent.toStringAsFixed(1)}% • ${l.get('consumptionShare')}'
                        : l.get('directMeterMode'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.energyGreenLight,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Big Amount in DZD
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        activePrice.toStringAsFixed(0),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l.get('unitDzd'),
                        style: const TextStyle(
                          color: AppColors.energyGreen,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${activeKwh.toStringAsFixed(1)} ${l.get('unitKwh')}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      l.get('myMeterLabel'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Tranche Badge & Detailed Invoice Button
          Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTrancheColor(activeTranche).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _getTrancheColor(activeTranche)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.flash_1,
                          size: 12, color: _getTrancheColor(activeTranche)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${l.get('activeTranche')} $activeTranche',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _getTrancheColor(activeTranche),
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: InkWell(
                  onTap: () => _showDetailedInvoiceSheet(
                    context: context,
                    breakdown: breakdown,
                    isSharedMode: isSharedMode,
                    sharePercent: sharePercent,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Iconsax.receipt_21,
                            size: 14, color: AppColors.cleanBlueLight),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l.get('detailedInvoice'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.cleanBlueLight,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: Colors.white12, height: 0),
          const SizedBox(height: 14),

          // Action buttons: Save to Sijil & Share Receipt
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.energyGreen,
                    foregroundColor: AppColors.techDarkBlue,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: onSave,
                  icon: const Icon(Iconsax.document_download, size: 16),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l.get('saveToSijil'),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 11.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white30),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: onShare,
                  icon: const Icon(Iconsax.copy, size: 16),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l.get('shareReceipt'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getTrancheColor(int tranche) {
    switch (tranche) {
      case 1:
        return const Color(0xFF00E676);
      case 2:
        return const Color(0xFF00E5FF);
      case 3:
        return const Color(0xFFFF9100);
      case 4:
      default:
        return const Color(0xFFFF1744);
    }
  }

  void _showDetailedInvoiceSheet({
    required BuildContext context,
    required SonelgazBillBreakdown breakdown,
    required bool isSharedMode,
    required double sharePercent,
  }) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.cleanBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Iconsax.receipt_item, color: AppColors.cleanBlue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.get('detailedInvoice'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${l.get('officialSonelgazRates')} • 3 Mois',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                children: [
                  _buildTrancheRow(l.get('tranche1'), breakdown.t1Kwh, breakdown.t1Rate, breakdown.t1Amount, '9%', const Color(0xFF00E676)),
                  _buildTrancheRow(l.get('tranche2'), breakdown.t2Kwh, breakdown.t2Rate, breakdown.t2Amount, '9%', const Color(0xFF00E5FF)),
                  _buildTrancheRow(l.get('tranche3'), breakdown.t3Kwh, breakdown.t3Rate, breakdown.t3Amount, '19%', const Color(0xFFFF9100)),
                  _buildTrancheRow(l.get('tranche4'), breakdown.t4Kwh, breakdown.t4Rate, breakdown.t4Amount, '19%', const Color(0xFFFF1744)),
                  const Divider(height: 24),
                  _buildInvoiceSummaryRow(l.get('totalHt'), '${breakdown.energyTotalHt.toStringAsFixed(2)} ${l.get('unitDzd')}', isBold: true),
                  _buildInvoiceSummaryRow(l.get('powerCharge'), '${breakdown.primeFixe.toStringAsFixed(2)} ${l.get('unitDzd')}'),
                  _buildInvoiceSummaryRow(l.get('tvaReduced'), '${breakdown.tva9.toStringAsFixed(2)} ${l.get('unitDzd')}'),
                  _buildInvoiceSummaryRow(l.get('tvaStandard'), '${breakdown.tva19.toStringAsFixed(2)} ${l.get('unitDzd')}'),
                  _buildInvoiceSummaryRow(l.get('fixedDuties'), '${breakdown.droitsFixes.toStringAsFixed(2)} ${l.get('unitDzd')}'),
                  _buildInvoiceSummaryRow(l.get('housingTax'), '${breakdown.taxeHabitation.toStringAsFixed(2)} ${l.get('unitDzd')}'),
                  _buildInvoiceSummaryRow(l.get('stampDuty'), '${breakdown.timbreFiscal.toStringAsFixed(2)} ${l.get('unitDzd')}'),
                  const Divider(height: 24),
                  _buildInvoiceSummaryRow(
                    isSharedMode ? l.get('sijilBuildingTotal') : l.get('totalTtc'),
                    '${breakdown.totalTtc.toStringAsFixed(0)} ${l.get('unitDzd')}',
                    isHighlight: true,
                  ),
                  if (isSharedMode) ...[
                    const SizedBox(height: 8),
                    _buildInvoiceSummaryRow(
                      '${l.get('sijilMyShare')} (${sharePercent.toStringAsFixed(1)}%)',
                      '${(breakdown.totalTtc * (sharePercent / 100)).toStringAsFixed(0)} ${l.get('unitDzd')}',
                      isHighlight: true,
                      highlightColor: AppColors.energyGreen,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cleanBlue.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l.get('avgKwhPrice'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                        Text(
                          '${breakdown.averageRatePerKwh.toStringAsFixed(2)} ${l.get('unitDzd')}/kWh',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.cleanBlue),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrancheRow(String title, double kwh, double rate, double amount, String tva, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                Text('${kwh.toStringAsFixed(1)} kWh @ ${rate.toStringAsFixed(4)} DZD (TVA $tva)', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
              ],
            ),
          ),
          Text(
            '${amount.toStringAsFixed(1)} DZD',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceSummaryRow(String label, String value, {bool isBold = false, bool isHighlight = false, Color? highlightColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isHighlight ? 14 : 12,
                fontWeight: (isBold || isHighlight) ? FontWeight.bold : FontWeight.normal,
                color: isHighlight ? (highlightColor ?? AppColors.techDarkBlue) : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 16 : 12,
              fontWeight: FontWeight.bold,
              color: isHighlight ? (highlightColor ?? AppColors.cleanBlue) : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodsGrid({
    required BuildContext context,
    required double dayPrice,
    required double dayKwh,
    required double weekPrice,
    required double weekKwh,
    required double monthPrice,
    required double monthKwh,
    required double quarterPrice,
    required double quarterKwh,
  }) {
    final l = AppLocalizations.of(context);
    final items = [
      (l.get('periodDay'), dayPrice, dayKwh, AppColors.cleanBlue),
      (l.get('periodWeek'), weekPrice, weekKwh, AppColors.energyGreen),
      (l.get('periodMonth'), monthPrice, monthKwh, AppColors.techDarkBlue),
      (l.get('period3Months'), quarterPrice, quarterKwh, const Color(0xFF1A5276)),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.5,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Iconsax.flash_1, color: item.$4, size: 16),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.$2.toStringAsFixed(0)} ${l.get('unitDzd')}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: item.$4,
                    ),
                  ),
                  Text(
                    '${item.$3.toStringAsFixed(1)} ${l.get('unitKwh')}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSijilHistory(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.get('tabSijilHistory'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (_savedRecords.isNotEmpty) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _savedRecords.clear()),
                child: Text(
                  l.get('clearSijil'),
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        if (_savedRecords.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Center(
              child: Text(
                l.get('sijilEmpty'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Column(
              children: _savedRecords.asMap().entries.map((e) {
                final i = e.key;
                final rec = e.value;
                return Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.cleanBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Iconsax.receipt_21,
                            color: AppColors.cleanBlue, size: 20),
                      ),
                      title: Text(
                        '${rec['amountDzd'].toStringAsFixed(0)} ${l.get('unitDzd')} (${rec['periodKey'] != null ? l.get(rec['periodKey']) : (rec['period'] ?? '')})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${rec['myKwh'].toStringAsFixed(1)} ${l.get('unitKwh')} • ${rec['percent'].toStringAsFixed(1)}% • ${rec['date']}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 18, color: Colors.grey),
                        onPressed: () =>
                            setState(() => _savedRecords.removeAt(i)),
                      ),
                    ),
                    if (i < _savedRecords.length - 1)
                      Divider(
                        indent: 16,
                        endIndent: 16,
                        height: 0,
                        color: Colors.grey.shade100,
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
