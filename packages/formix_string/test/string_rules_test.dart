import 'package:formix_string/formix_string.dart';
import 'package:test/test.dart';

void main() {
  group('StringRules.required', () {
    final rule = StringRules.required(error: 'Required');

    test('passes for non-empty string', () {
      expect(rule.validate('hello').isValid, isTrue);
    });

    test('fails for empty string', () {
      expect(rule.validate('').isInvalid, isTrue);
      expect(rule.validate('').errorOrNull, 'Required');
    });
  });

  group('StringRules.trimmedNotEmpty', () {
    final rule = StringRules.trimmedNotEmpty(error: 'Blank');

    test('passes for non-blank string', () {
      expect(rule.validate('  hello  ').isValid, isTrue);
    });

    test('fails for whitespace-only string', () {
      expect(rule.validate('   ').isInvalid, isTrue);
    });
  });

  group('StringRules.minLength', () {
    final rule = StringRules.minLength(5, error: 'Too short');

    test('passes when length >= min', () {
      expect(rule.validate('hello').isValid, isTrue);
      expect(rule.validate('hello world').isValid, isTrue);
    });

    test('fails when length < min', () {
      expect(rule.validate('hi').isInvalid, isTrue);
    });
  });

  group('StringRules.maxLength', () {
    final rule = StringRules.maxLength(5, error: 'Too long');

    test('passes when length <= max', () {
      expect(rule.validate('hi').isValid, isTrue);
      expect(rule.validate('hello').isValid, isTrue);
    });

    test('fails when length > max', () {
      expect(rule.validate('hello world').isInvalid, isTrue);
    });
  });

  group('StringRules.lengthRange', () {
    final rule = StringRules.lengthRange(3, 10, error: 'Out of range');

    test('passes when length within range', () {
      expect(rule.validate('hello').isValid, isTrue);
    });

    test('fails when too short', () {
      expect(rule.validate('hi').isInvalid, isTrue);
    });

    test('fails when too long', () {
      expect(rule.validate('hello world!').isInvalid, isTrue);
    });
  });

  group('StringRules.email', () {
    final rule = StringRules.email(error: 'Invalid email');

    test('passes for valid emails', () {
      expect(rule.validate('test@example.com').isValid, isTrue);
      expect(rule.validate('user.name@domain.co.uk').isValid, isTrue);
      expect(rule.validate('user+tag@example.org').isValid, isTrue);
    });

    test('fails for invalid emails', () {
      expect(rule.validate('invalid').isInvalid, isTrue);
      expect(rule.validate('@example.com').isInvalid, isTrue);
      expect(rule.validate('test@').isInvalid, isTrue);
      expect(rule.validate('test@.com').isInvalid, isTrue);
    });
  });

  group('StringRules.emailStrict', () {
    final rule = StringRules.emailStrict(error: 'Invalid email');

    test('passes for valid RFC 5322 emails', () {
      expect(rule.validate('simple@example.com').isValid, isTrue);
      expect(rule.validate('very.common@example.com').isValid, isTrue);
      expect(
          rule.validate('disposable.style.email@example.com').isValid, isTrue);
      expect(rule.validate('user+tag@example.org').isValid, isTrue);
      expect(rule.validate('x@example.com').isValid, isTrue);
    });

    test('fails for invalid emails', () {
      expect(rule.validate('invalid').isInvalid, isTrue);
      expect(rule.validate('@example.com').isInvalid, isTrue);
      expect(rule.validate('test@').isInvalid, isTrue);
      expect(rule.validate('test@.com').isInvalid, isTrue);
    });
  });

  group('StringRules.matches', () {
    final rule = StringRules.matches(
      RegExp(r'^[a-z]+$'),
      error: 'Only lowercase',
    );

    test('passes when matches pattern', () {
      expect(rule.validate('hello').isValid, isTrue);
    });

    test('fails when does not match', () {
      expect(rule.validate('Hello').isInvalid, isTrue);
      expect(rule.validate('hello123').isInvalid, isTrue);
    });
  });

  group('StringRules.startsWith', () {
    final rule = StringRules.startsWith('+', error: 'Must start with +');

    test('passes when starts with prefix', () {
      expect(rule.validate('+1234567890').isValid, isTrue);
    });

    test('fails when does not start with prefix', () {
      expect(rule.validate('1234567890').isInvalid, isTrue);
    });
  });

  group('StringRules.endsWith', () {
    final rule = StringRules.endsWith('.com', error: 'Must end with .com');

    test('passes when ends with suffix', () {
      expect(rule.validate('example.com').isValid, isTrue);
    });

    test('fails when does not end with suffix', () {
      expect(rule.validate('example.org').isInvalid, isTrue);
    });
  });

  group('StringRules.contains', () {
    final rule = StringRules.contains('@', error: 'Must contain @');

    test('passes when contains substring', () {
      expect(rule.validate('test@example').isValid, isTrue);
    });

    test('fails when does not contain substring', () {
      expect(rule.validate('test').isInvalid, isTrue);
    });
  });

  group('StringRules.equals', () {
    final rule = StringRules.equals('secret', error: 'Must match');

    test('passes when equals expected', () {
      expect(rule.validate('secret').isValid, isTrue);
    });

    test('fails when not equal', () {
      expect(rule.validate('Secret').isInvalid, isTrue);
      expect(rule.validate('other').isInvalid, isTrue);
    });
  });

  group('StringRules.equalsIgnoreCase', () {
    final rule = StringRules.equalsIgnoreCase('Yes', error: 'Must be yes');

    test('passes for any case', () {
      expect(rule.validate('yes').isValid, isTrue);
      expect(rule.validate('YES').isValid, isTrue);
      expect(rule.validate('Yes').isValid, isTrue);
    });

    test('fails when not equal', () {
      expect(rule.validate('no').isInvalid, isTrue);
    });
  });

  group('StringRules.url', () {
    final rule = StringRules.url(error: 'Invalid URL');

    test('passes for valid URLs', () {
      expect(rule.validate('https://example.com').isValid, isTrue);
      expect(rule.validate('http://localhost:8080').isValid, isTrue);
    });

    test('fails for invalid URLs', () {
      expect(rule.validate('not a url').isInvalid, isTrue);
      expect(rule.validate('example.com').isInvalid, isTrue);
    });
  });

  group('StringRules.urlWithScheme', () {
    test('passes for allowed schemes (default http/https)', () {
      final rule = StringRules.urlWithScheme(error: 'Invalid URL');
      expect(rule.validate('https://example.com').isValid, isTrue);
      expect(rule.validate('http://example.com').isValid, isTrue);
    });

    test('fails for disallowed schemes', () {
      final rule = StringRules.urlWithScheme(error: 'Invalid URL');
      expect(rule.validate('ftp://example.com').isInvalid, isTrue);
      expect(rule.validate('file:///path/to/file').isInvalid, isTrue);
    });

    test('allows custom schemes', () {
      final rule = StringRules.urlWithScheme(
        error: 'Invalid URL',
        allowedSchemes: ['http', 'https', 'ftp'],
      );
      expect(rule.validate('ftp://example.com').isValid, isTrue);
    });

    test('is case-insensitive for schemes', () {
      final rule = StringRules.urlWithScheme(error: 'Invalid URL');
      expect(rule.validate('HTTP://example.com').isValid, isTrue);
      expect(rule.validate('HTTPS://example.com').isValid, isTrue);
    });
  });

  group('StringRules.urlRelative', () {
    final rule = StringRules.urlRelative(error: 'Invalid URL');

    test('passes for relative URLs', () {
      expect(rule.validate('/path/to/resource').isValid, isTrue);
      expect(rule.validate('../parent/resource').isValid, isTrue);
      expect(rule.validate('resource.html').isValid, isTrue);
    });

    test('passes for absolute URLs', () {
      expect(rule.validate('https://example.com').isValid, isTrue);
    });

    test('fails for completely invalid URLs', () {
      expect(rule.validate('').isInvalid, isTrue);
    });
  });

  group('StringRules.digits', () {
    final rule = StringRules.digits(error: 'Only digits');

    test('passes for digits only', () {
      expect(rule.validate('123456').isValid, isTrue);
    });

    test('fails for non-digits', () {
      expect(rule.validate('123abc').isInvalid, isTrue);
      expect(rule.validate('12.34').isInvalid, isTrue);
    });
  });

  group('StringRules.alpha', () {
    final rule = StringRules.alpha(error: 'Only letters');

    test('passes for letters only', () {
      expect(rule.validate('hello').isValid, isTrue);
      expect(rule.validate('HELLO').isValid, isTrue);
    });

    test('fails for non-letters', () {
      expect(rule.validate('hello123').isInvalid, isTrue);
    });
  });

  group('StringRules.alphanumeric', () {
    final rule = StringRules.alphanumeric(error: 'Only alphanumeric');

    test('passes for alphanumeric', () {
      expect(rule.validate('hello123').isValid, isTrue);
    });

    test('fails for special chars', () {
      expect(rule.validate('hello_123').isInvalid, isTrue);
    });
  });

  group('StringRules.hasSpecialCharCustom', () {
    test('validates with custom pattern', () {
      final rule = StringRules.hasSpecialCharCustom(
        pattern: r'[!@#$]',
        error: r'Must contain !, @, # or $',
      );

      expect(rule.validate('hello!').isValid, isTrue);
      expect(rule.validate('test@example').isValid, isTrue);
      expect(rule.validate('hello%').isInvalid, isTrue);
    });

    test('allows different custom patterns', () {
      final rule = StringRules.hasSpecialCharCustom(
        pattern: r'[€£¥]',
        error: 'Must contain currency symbol',
      );

      expect(rule.validate('price€99').isValid, isTrue);
      expect(rule.validate(r'price$99').isInvalid, isTrue);
    });
  });
  group('StringRules.hasUppercase', () {
    final rule = StringRules.hasUppercase(error: 'Need uppercase');

    test('passes when has uppercase', () {
      expect(rule.validate('Hello').isValid, isTrue);
    });

    test('fails when no uppercase', () {
      expect(rule.validate('hello').isInvalid, isTrue);
    });
  });

  group('StringRules.hasLowercase', () {
    final rule = StringRules.hasLowercase(error: 'Need lowercase');

    test('passes when has lowercase', () {
      expect(rule.validate('Hello').isValid, isTrue);
    });

    test('fails when no lowercase', () {
      expect(rule.validate('HELLO').isInvalid, isTrue);
    });
  });

  group('StringRules.hasDigit', () {
    final rule = StringRules.hasDigit(error: 'Need digit');

    test('passes when has digit', () {
      expect(rule.validate('hello1').isValid, isTrue);
    });

    test('fails when no digit', () {
      expect(rule.validate('hello').isInvalid, isTrue);
    });
  });

  group('StringRules.hasSpecialChar', () {
    final rule = StringRules.hasSpecialChar(error: 'Need special');

    test('passes when has special char', () {
      expect(rule.validate('hello!').isValid, isTrue);
      expect(rule.validate('pass@word').isValid, isTrue);
    });

    test('fails when no special char', () {
      expect(rule.validate('hello123').isInvalid, isTrue);
    });
  });

  group('Composition', () {
    test('all string rules compose correctly', () {
      final validator = Validate.all<String, String>([
        StringRules.required(error: 'Required'),
        StringRules.minLength(8, error: 'Too short'),
        StringRules.hasUppercase(error: 'Need uppercase'),
        StringRules.hasDigit(error: 'Need digit'),
      ]);

      expect(validator.validate('Password1').isValid, isTrue);
      expect(validator.validate('').errorOrNull, 'Required');
      expect(validator.validate('pass').errorOrNull, 'Too short');
      expect(validator.validate('password1').errorOrNull, 'Need uppercase');
      expect(validator.validate('Password').errorOrNull, 'Need digit');
    });

    test('optional string rule works', () {
      final optionalEmail = StringRules.email(error: 'Invalid').optional();

      expect(optionalEmail.validate('').isValid, isTrue);
      expect(optionalEmail.validate('test@example.com').isValid, isTrue);
      expect(optionalEmail.validate('invalid').isInvalid, isTrue);
    });
  });
}
