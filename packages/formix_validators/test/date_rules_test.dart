import 'package:formix_validators/formix_validators.dart';
import 'package:test/test.dart';

void main() {
  group('DateRules.past', () {
    final rule = DateRules.past(error: 'Must be past');

    test('passes for past dates', () {
      final pastDate = DateTime.now().subtract(const Duration(days: 1));
      expect(rule.validate(pastDate).isValid, isTrue);
    });

    test('fails for future dates', () {
      final futureDate = DateTime.now().add(const Duration(days: 1));
      expect(rule.validate(futureDate).isInvalid, isTrue);
    });
  });

  group('DateRules.future', () {
    final rule = DateRules.future(error: 'Must be future');

    test('passes for future dates', () {
      final futureDate = DateTime.now().add(const Duration(days: 1));
      expect(rule.validate(futureDate).isValid, isTrue);
    });

    test('fails for past dates', () {
      final pastDate = DateTime.now().subtract(const Duration(days: 1));
      expect(rule.validate(pastDate).isInvalid, isTrue);
    });
  });

  group('DateRules.before', () {
    final deadline = DateTime(2025, 12, 31);
    final rule = DateRules.before(deadline, error: 'Must be before deadline');

    test('passes for dates before deadline', () {
      expect(rule.validate(DateTime(2025, 6, 15)).isValid, isTrue);
    });

    test('fails for dates on or after deadline', () {
      expect(rule.validate(DateTime(2025, 12, 31)).isInvalid, isTrue);
      expect(rule.validate(DateTime(2026, 1, 1)).isInvalid, isTrue);
    });
  });

  group('DateRules.after', () {
    final startDate = DateTime(2025, 1, 1);
    final rule = DateRules.after(startDate, error: 'Must be after start');

    test('passes for dates after start', () {
      expect(rule.validate(DateTime(2025, 6, 15)).isValid, isTrue);
    });

    test('fails for dates on or before start', () {
      expect(rule.validate(DateTime(2025, 1, 1)).isInvalid, isTrue);
      expect(rule.validate(DateTime(2024, 12, 31)).isInvalid, isTrue);
    });
  });

  group('DateRules.range', () {
    final start = DateTime(2025, 1, 1);
    final end = DateTime(2025, 12, 31);
    final rule = DateRules.range(start, end, error: 'Out of range');

    test('passes for dates within range', () {
      expect(rule.validate(DateTime(2025, 1, 1)).isValid, isTrue);
      expect(rule.validate(DateTime(2025, 6, 15)).isValid, isTrue);
      expect(rule.validate(DateTime(2025, 12, 31)).isValid, isTrue);
    });

    test('fails for dates outside range', () {
      expect(rule.validate(DateTime(2024, 12, 31)).isInvalid, isTrue);
      expect(rule.validate(DateTime(2026, 1, 1)).isInvalid, isTrue);
    });
  });

  group('DateRules.weekday', () {
    final rule = DateRules.weekday([1, 2, 3, 4, 5], error: 'Weekdays only');

    test('passes for weekdays', () {
      // Monday
      expect(rule.validate(DateTime(2025, 1, 6)).isValid, isTrue);
      // Friday
      expect(rule.validate(DateTime(2025, 1, 10)).isValid, isTrue);
    });

    test('fails for weekends', () {
      // Saturday
      expect(rule.validate(DateTime(2025, 1, 4)).isInvalid, isTrue);
      // Sunday
      expect(rule.validate(DateTime(2025, 1, 5)).isInvalid, isTrue);
    });
  });

  group('DateRules.businessDay', () {
    final rule = DateRules.businessDay(error: 'Business days only');

    test('passes for business days', () {
      // Monday
      expect(rule.validate(DateTime(2025, 1, 6)).isValid, isTrue);
      // Friday
      expect(rule.validate(DateTime(2025, 1, 10)).isValid, isTrue);
    });

    test('fails for weekends', () {
      // Saturday
      expect(rule.validate(DateTime(2025, 1, 4)).isInvalid, isTrue);
      // Sunday
      expect(rule.validate(DateTime(2025, 1, 5)).isInvalid, isTrue);
    });
  });

  group('DateRules.age', () {
    final rule = DateRules.age(18, 65, error: 'Must be 18-65');

    test('passes for valid ages', () {
      final now = DateTime.now();
      final age25 = DateTime(now.year - 25, now.month, now.day);
      expect(rule.validate(age25).isValid, isTrue);
    });

    test('fails for ages outside range', () {
      final now = DateTime.now();
      final age10 = DateTime(now.year - 10, now.month, now.day);
      final age70 = DateTime(now.year - 70, now.month, now.day);
      expect(rule.validate(age10).isInvalid, isTrue);
      expect(rule.validate(age70).isInvalid, isTrue);
    });
  });

  group('DateRules.sameDay', () {
    final targetDate = DateTime(2025, 6, 15, 10, 30);
    final rule = DateRules.sameDay(targetDate, error: 'Must be same day');

    test('passes for same day different time', () {
      expect(rule.validate(DateTime(2025, 6, 15, 23, 59)).isValid, isTrue);
      expect(rule.validate(DateTime(2025, 6, 15, 0, 0)).isValid, isTrue);
    });

    test('fails for different days', () {
      expect(rule.validate(DateTime(2025, 6, 14)).isInvalid, isTrue);
      expect(rule.validate(DateTime(2025, 6, 16)).isInvalid, isTrue);
    });
  });

  group('Composition', () {
    test('date rules compose correctly', () {
      final appointmentValidator = Validate.all<DateTime, String>([
        DateRules.future(error: 'Must be future'),
        DateRules.businessDay(error: 'Business days only'),
      ]);

      // Future weekday
      final futureWeekday = DateTime.now().add(const Duration(days: 7));
      // Adjust to ensure it's a weekday
      final adjustedDate = futureWeekday.weekday > 5
          ? futureWeekday.add(Duration(days: 8 - futureWeekday.weekday))
          : futureWeekday;

      expect(appointmentValidator.validate(adjustedDate).isValid, isTrue);
    });
  });
}
