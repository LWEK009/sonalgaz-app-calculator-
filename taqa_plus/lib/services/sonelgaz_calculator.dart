import 'dart:math' as math;

/// Breakdown details for a Sonelgaz Low-Voltage (Tarif 54M) electricity bill.
class SonelgazBillBreakdown {
  final double totalKwh;
  final double t1Kwh;
  final double t1Rate;
  final double t1Amount;
  final double t2Kwh;
  final double t2Rate;
  final double t2Amount;
  final double t3Kwh;
  final double t3Rate;
  final double t3Amount;
  final double t4Kwh;
  final double t4Rate;
  final double t4Amount;
  final double energyTotalHt;
  final double primeFixe;
  final double tva9;
  final double tva19;
  final double totalTva;
  final double droitsFixes;
  final double taxeHabitation;
  final double timbreFiscal;
  final double totalTtc;
  final int activeTranche;
  final double averageRatePerKwh;

  const SonelgazBillBreakdown({
    required this.totalKwh,
    required this.t1Kwh,
    required this.t1Rate,
    required this.t1Amount,
    required this.t2Kwh,
    required this.t2Rate,
    required this.t2Amount,
    required this.t3Kwh,
    required this.t3Rate,
    required this.t3Amount,
    required this.t4Kwh,
    required this.t4Rate,
    required this.t4Amount,
    required this.energyTotalHt,
    required this.primeFixe,
    required this.tva9,
    required this.tva19,
    required this.totalTva,
    required this.droitsFixes,
    required this.taxeHabitation,
    required this.timbreFiscal,
    required this.totalTtc,
    required this.activeTranche,
    required this.averageRatePerKwh,
  });

  /// Factory constructor for zero consumption.
  factory SonelgazBillBreakdown.zero() {
    return const SonelgazBillBreakdown(
      totalKwh: 0,
      t1Kwh: 0,
      t1Rate: SonelgazCalculator.rateT1,
      t1Amount: 0,
      t2Kwh: 0,
      t2Rate: SonelgazCalculator.rateT2,
      t2Amount: 0,
      t3Kwh: 0,
      t3Rate: SonelgazCalculator.rateT3,
      t3Amount: 0,
      t4Kwh: 0,
      t4Rate: SonelgazCalculator.rateT4,
      t4Amount: 0,
      energyTotalHt: 0,
      primeFixe: 0,
      tva9: 0,
      tva19: 0,
      totalTva: 0,
      droitsFixes: 0,
      taxeHabitation: 0,
      timbreFiscal: 0,
      totalTtc: 0,
      activeTranche: 1,
      averageRatePerKwh: 0,
    );
  }
}

/// Realistic Sonelgaz Electricity Tariff Calculator (Algeria - Tarif 54M Basse Tension).
/// Based on the progressive 4-tranche quarterly billing schedule, official VAT rates (9% and 19%),
/// fixed capacity charges (Prime fixe), regulatory duties, housing taxes, and stamp duty.
class SonelgazCalculator {
  // Official Sonelgaz Rates (DZD per kWh HT)
  static const double rateT1 = 1.7787; // Tranche 1: 0 - 125 kWh / trimester
  static const double rateT2 = 4.1789; // Tranche 2: 126 - 250 kWh / trimester
  static const double rateT3 = 4.8149; // Tranche 3: 251 - 360 kWh / trimester
  static const double rateT4 = 5.4799; // Tranche 4: > 360 kWh / trimester

  // Tranche thresholds (kWh per trimester = 3 months)
  static const double limitT1 = 125.0;
  static const double limitT2 = 250.0;
  static const double limitT3 = 360.0;

  // Fixed duties & taxes per quarterly bill (DZD)
  static const double primeFixeStandard = 84.80; // Redevance de puissance (6kVA)
  static const double droitsFixesStandard = 100.00; // Droits fixes de distribution
  static const double taxeHabitationStandard = 150.00; // Taxe d'habitation (Loi de Finances)
  static const double tvaReducedRate = 0.09; // 9% for social tranches & prime fixe
  static const double tvaStandardRate = 0.19; // 19% for upper tranches

  /// Computes a full realistic quarterly bill breakdown for a given quarterly kWh consumption.
  static SonelgazBillBreakdown calculateQuarterlyBill(double quarterlyKwh) {
    if (quarterlyKwh <= 0) {
      return SonelgazBillBreakdown.zero();
    }

    double remaining = quarterlyKwh;

    // Tranche 1: up to 125 kWh
    final double t1Kwh = math.min(remaining, limitT1);
    final double t1Amount = t1Kwh * rateT1;
    remaining = math.max(0, remaining - t1Kwh);

    // Tranche 2: next 125 kWh (126 to 250)
    final double t2Kwh = math.min(remaining, 125.0);
    final double t2Amount = t2Kwh * rateT2;
    remaining = math.max(0, remaining - t2Kwh);

    // Tranche 3: next 110 kWh (251 to 360)
    final double t3Kwh = math.min(remaining, 110.0);
    final double t3Amount = t3Kwh * rateT3;
    remaining = math.max(0, remaining - t3Kwh);

    // Tranche 4: above 360 kWh
    final double t4Kwh = remaining;
    final double t4Amount = t4Kwh * rateT4;

    final double energyTotalHt = t1Amount + t2Amount + t3Amount + t4Amount;

    // Active Tranche
    final int activeTranche;
    if (quarterlyKwh <= limitT1) {
      activeTranche = 1;
    } else if (quarterlyKwh <= limitT2) {
      activeTranche = 2;
    } else if (quarterlyKwh <= limitT3) {
      activeTranche = 3;
    } else {
      activeTranche = 4;
    }

    // Taxes
    // 9% TVA applies to Tranche 1, Tranche 2, and Prime Fixe
    final double primeFixe = primeFixeStandard;
    final double tva9 = (t1Amount + t2Amount + primeFixe) * tvaReducedRate;

    // 19% TVA applies to Tranche 3 and Tranche 4
    final double tva19 = (t3Amount + t4Amount) * tvaStandardRate;
    final double totalTva = tva9 + tva19;

    final double droitsFixes = droitsFixesStandard;
    final double taxeHabitation = taxeHabitationStandard;

    final double subtotal = energyTotalHt + primeFixe + totalTva + droitsFixes + taxeHabitation;

    // Timbre fiscal (stamp duty: 1%, minimum 25 DZD, max 2500 DZD)
    final double timbreFiscal = (subtotal * 0.01).clamp(25.0, 2500.0);

    final double totalTtc = subtotal + timbreFiscal;
    final double averageRatePerKwh = quarterlyKwh > 0 ? (totalTtc / quarterlyKwh) : 0.0;

    return SonelgazBillBreakdown(
      totalKwh: quarterlyKwh,
      t1Kwh: t1Kwh,
      t1Rate: rateT1,
      t1Amount: t1Amount,
      t2Kwh: t2Kwh,
      t2Rate: rateT2,
      t2Amount: t2Amount,
      t3Kwh: t3Kwh,
      t3Rate: rateT3,
      t3Amount: t3Amount,
      t4Kwh: t4Kwh,
      t4Rate: rateT4,
      t4Amount: t4Amount,
      energyTotalHt: energyTotalHt,
      primeFixe: primeFixe,
      tva9: tva9,
      tva19: tva19,
      totalTva: totalTva,
      droitsFixes: droitsFixes,
      taxeHabitation: taxeHabitation,
      timbreFiscal: timbreFiscal,
      totalTtc: totalTtc,
      activeTranche: activeTranche,
      averageRatePerKwh: averageRatePerKwh,
    );
  }

  /// Calculates bill for a specific period (Day, Week, Month, or 3 Months Quarter).
  /// If [inputIsQuarterly] is true, [kwh] represents a full 3-month meter reading.
  /// If false, [kwh] is the consumption for the specified period.
  static double calculateForPeriod({
    required double kwh,
    required int periodIndex, // 0: Day, 1: Week, 2: Month, 3: 3 Months
    bool inputIsQuarterly = true,
  }) {
    if (kwh <= 0) return 0.0;

    if (inputIsQuarterly) {
      final quarterBill = calculateQuarterlyBill(kwh).totalTtc;
      switch (periodIndex) {
        case 0:
          return quarterBill / 90.0;
        case 1:
          return (quarterBill / 90.0) * 7.0;
        case 2:
          return quarterBill / 3.0;
        case 3:
        default:
          return quarterBill;
      }
    } else {
      // Annualized / Quarterly normalized consumption based on period
      final double normalizedQuarterKwh;
      switch (periodIndex) {
        case 0:
          normalizedQuarterKwh = kwh * 90.0;
          return calculateQuarterlyBill(normalizedQuarterKwh).totalTtc / 90.0;
        case 1:
          normalizedQuarterKwh = (kwh / 7.0) * 90.0;
          return (calculateQuarterlyBill(normalizedQuarterKwh).totalTtc / 90.0) * 7.0;
        case 2:
          normalizedQuarterKwh = kwh * 3.0;
          return calculateQuarterlyBill(normalizedQuarterKwh).totalTtc / 3.0;
        case 3:
        default:
          return calculateQuarterlyBill(kwh).totalTtc;
      }
    }
  }
}
