import 'package:flutter_test/flutter_test.dart';
import 'package:HOMMIE/utils/pricing.dart';
import 'package:HOMMIE/utils/time_validation.dart';

void main() {
  group('Pricing', () {
    test('calculates total with extras, repeat, promo, tax and fee', () {
      final breakdown = calculatePricing(
        PricingInput(
          baseAmount: 100,
          extraCharges: [10, 5],
          repeatType: 'Every week', // 15% discount
          serviceFee: 20,
          taxPercent: 7.5,
          promoPercent: 10,
          promoFlat: 5,
        ),
      );
      expect(breakdown.baseAmount, 100);
      expect(breakdown.extrasTotal, 15);
      expect(breakdown.discountAmount, closeTo(17.25, 0.01)); // 115 * 0.15
  // According to calculatePricing: subtotalBeforeDiscount = 115
  // discount = 115 * 0.15 = 17.25 -> afterRepeat = 97.75
  // promoAmount = (afterRepeat * 0.1) + 5 = 14.775
  expect(breakdown.promoAmount, closeTo(14.775, 0.01));
      expect(breakdown.taxAmount, greaterThan(0));
      expect(breakdown.total, greaterThan(0));
    });
  });

  group('Time validation', () {
    test('rejects past time', () {
      final now = DateTime.now();
      final result = validateBookingDateTime(
        selectedDate: now.subtract(Duration(days: 1)),
        selectedTimeHHmm: '10:00',
      );
      expect(result.isValid, false);
    });

    test('rejects time outside business hours', () {
      final now = DateTime.now().add(Duration(days: 1));
      final result = validateBookingDateTime(
        selectedDate: now,
        selectedTimeHHmm: '22:00',
        openHour: 7,
        closeHour: 21,
      );
      expect(result.isValid, false);
    });

    test('accepts valid future time', () {
      final now = DateTime.now().add(Duration(days: 1));
      final result = validateBookingDateTime(
        selectedDate: now,
        selectedTimeHHmm: '10:30',
      );
      expect(result.isValid, true);
    });
  });
}


