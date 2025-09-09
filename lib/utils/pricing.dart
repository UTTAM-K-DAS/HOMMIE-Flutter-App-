import 'package:flutter/foundation.dart';

@immutable
class PricingInput {
  final double baseAmount;
  final List<double> extraCharges;
  final String? repeatType; // "No repeat", "Every day", "Every week", "Every month"
  final double serviceFee; // flat service fee applied to the order
  final double taxPercent; // e.g., 7.5 means 7.5%
  final double promoPercent; // percentage promo, e.g., 10 means 10%
  final double promoFlat; // flat amount promo

  const PricingInput({
    required this.baseAmount,
    this.extraCharges = const <double>[],
    this.repeatType,
    this.serviceFee = 0.0,
    this.taxPercent = 0.0,
    this.promoPercent = 0.0,
    this.promoFlat = 0.0,
  });
}

@immutable
class PricingBreakdown {
  final double baseAmount;
  final double extrasTotal;
  final double subtotalBeforeDiscount;
  final double discountAmount;
  final double promoAmount;
  final double subtotalAfterDiscount;
  final double serviceFee;
  final double taxAmount;
  final double total;

  const PricingBreakdown({
    required this.baseAmount,
    required this.extrasTotal,
    required this.subtotalBeforeDiscount,
    required this.discountAmount,
    required this.promoAmount,
    required this.subtotalAfterDiscount,
    required this.serviceFee,
    required this.taxAmount,
    required this.total,
  });
}

double _repeatDiscountPercent(String? repeatType) {
  switch (repeatType) {
    case 'Every day':
      return 0.20; // 20%
    case 'Every week':
      return 0.15; // 15%
    case 'Every month':
      return 0.10; // 10%
    default:
      return 0.0;
  }
}

PricingBreakdown calculatePricing(PricingInput input) {
  final double extrasTotal = input.extraCharges.fold(0.0, (a, b) => a + b);
  final double subtotalBeforeDiscount = input.baseAmount + extrasTotal;
  final double discount = subtotalBeforeDiscount * _repeatDiscountPercent(input.repeatType);
  // Apply promo on the discounted subtotal
  final double afterRepeat = subtotalBeforeDiscount - discount;
  final double promoAmount = (afterRepeat * (input.promoPercent / 100.0)) + input.promoFlat;
  final double subtotalAfterDiscount = (afterRepeat - promoAmount).clamp(0.0, double.infinity);
  final double taxAmount = (subtotalAfterDiscount + input.serviceFee) * (input.taxPercent / 100.0);
  final double total = subtotalAfterDiscount + input.serviceFee + taxAmount;

  return PricingBreakdown(
    baseAmount: input.baseAmount,
    extrasTotal: extrasTotal,
    subtotalBeforeDiscount: subtotalBeforeDiscount,
    discountAmount: discount,
    promoAmount: promoAmount,
    subtotalAfterDiscount: subtotalAfterDiscount,
    serviceFee: input.serviceFee,
    taxAmount: taxAmount,
    total: double.parse(total.toStringAsFixed(2)),
  );
}


