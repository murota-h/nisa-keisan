import 'dart:math';
import '../constants.dart';
import '../models/sim_result.dart';

SimResult calcSim({
  required int monthly,
  required int years,
  required double rate,
  required bool stopAtLimit,
  int startAsset = 0,
}) {
  final mr = rate / 100 / 12;
  double nisaTotal = startAsset.toDouble();
  double taxableTotal = 0;
  double nisaInvested = min(startAsset, nisaLimit).toDouble();
  double taxableInvested = max(0, startAsset - nisaLimit).toDouble();
  bool limitReached = false;
  int? limitMonth;
  final rows = <SimRow>[];

  for (int m = 1; m <= years * 12; m++) {
    if (stopAtLimit) {
      if (!limitReached) {
        nisaInvested += monthly;
        if (nisaInvested >= nisaLimit) {
          final over = nisaInvested - nisaLimit;
          nisaInvested = nisaLimit.toDouble();
          nisaTotal = nisaTotal * (1 + mr) + (monthly - over);
          limitReached = true;
          limitMonth = m;
        } else {
          nisaTotal = nisaTotal * (1 + mr) + monthly;
        }
      } else {
        nisaTotal = nisaTotal * (1 + mr);
      }
    } else {
      if (!limitReached) {
        nisaInvested += monthly;
        if (nisaInvested > nisaLimit) {
          final over = nisaInvested - nisaLimit;
          nisaInvested = nisaLimit.toDouble();
          nisaTotal = nisaTotal * (1 + mr) + (monthly - over);
          taxableInvested += over;
          taxableTotal = taxableTotal * (1 + mr) + over;
          limitReached = true;
          limitMonth = m;
        } else {
          nisaTotal = nisaTotal * (1 + mr) + monthly;
        }
      } else {
        nisaTotal = nisaTotal * (1 + mr);
        taxableInvested += monthly;
        taxableTotal = taxableTotal * (1 + mr) + monthly;
      }
    }

    if (m % 12 == 0) {
      final totalInvested = nisaInvested + taxableInvested;
      final totalAsset = nisaTotal + taxableTotal;
      final taxableGain = max(0, taxableTotal - taxableInvested);
      final tax = taxableGain * taxRate;
      final afterTax = nisaTotal + taxableTotal - tax;

      rows.add(SimRow(
        year: m ~/ 12,
        total: totalAsset.round(),
        afterTax: afterTax.round(),
        invested: totalInvested.round(),
        gain: (totalAsset - totalInvested).round(),
        tax: tax.round(),
        nisaTotal: nisaTotal.round(),
        taxableTotal: taxableTotal.round(),
      ));
    }
  }

  return SimResult(rows: rows, limitMonth: limitMonth);
}

int calcReverse({
  required int targetYen,
  required int years,
  required double rate,
  int startAsset = 0,
}) {
  final r = rate / 100 / 12;
  final n = years * 12;
  final factor = pow(1 + r, n);
  final pmt = (targetYen - startAsset * factor) / ((factor - 1) / r);
  return max(0, pmt.round());
}
