class TimeValidationResult {
  final bool isValid;
  final String? message;

  const TimeValidationResult(this.isValid, [this.message]);
}

/// Validates that the selected date and time are not in the past,
/// and optionally within allowed business hours.
TimeValidationResult validateBookingDateTime({
  required DateTime selectedDate,
  required String selectedTimeHHmm, // e.g. "13:30"
  int openHour = 7, // 07:00
  int closeHour = 21, // 21:00 (exclusive upper bound)
}) {
  // Parse time
  final parts = selectedTimeHHmm.split(':');
  if (parts.length != 2) {
    return const TimeValidationResult(false, 'Invalid time format');
  }
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) {
    return const TimeValidationResult(false, 'Invalid time');
  }

  if (hour < openHour || hour >= closeHour) {
    return TimeValidationResult(
      false,
      'Please select a time between ${_two(openHour)}:00 and ${_two(closeHour)}:00',
    );
  }

  final now = DateTime.now();
  final selected = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, hour, minute);
  if (selected.isBefore(now)) {
    return const TimeValidationResult(false, 'Selected time is in the past');
  }

  return const TimeValidationResult(true);
}

String _two(int v) => v.toString().padLeft(2, '0');


