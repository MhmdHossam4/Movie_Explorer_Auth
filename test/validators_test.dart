import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/utils/validators.dart';

void main() {
  group('Validators.name', () {
    test('empty name gives a message', () {
      expect(Validators.name(''), 'اكتب اسمك الأول');
      expect(Validators.name(null), 'اكتب اسمك الأول');
    });

    test('short name gives a message', () {
      expect(Validators.name('مح'), 'الاسم لازم ٣ حروف على الأقل');
    });

    test('good name passes', () {
      expect(Validators.name('محمد'), isNull);
    });
  });

  group('Validators.email', () {
    test('empty email gives a message', () {
      expect(Validators.email(''), 'اكتب البريد الإلكتروني');
    });

    test('wrong email gives a message', () {
      expect(Validators.email('mohamed@'), isNotNull);
      expect(Validators.email('mohamed.gmail.com'), isNotNull);
    });

    test('good email passes', () {
      expect(Validators.email('mohamed@example.com'), isNull);
    });
  });

  group('Validators.age', () {
    test('empty age gives a message', () {
      expect(Validators.age(''), 'اكتب سنك');
    });

    test('text age gives a message', () {
      expect(Validators.age('abc'), 'السن لازم يكون رقم');
    });

    test('out of range age gives a message', () {
      expect(Validators.age('9'), 'السن لازم يكون بين ١٠ و ٩٩');
      expect(Validators.age('100'), 'السن لازم يكون بين ١٠ و ٩٩');
    });

    test('good age passes', () {
      expect(Validators.age('21'), isNull);
    });
  });

  group('Validators.password', () {
    test('empty password gives a message', () {
      expect(Validators.password(''), 'اكتب كلمة السر');
      expect(Validators.password(null), 'اكتب كلمة السر');
    });

    test('short password gives a message', () {
      expect(Validators.password('123'), 'كلمة السر لازم ٦ حروف أو أرقام على الأقل');
    });

    test('good password passes', () {
      expect(Validators.password('secret123'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('empty confirm gives a message', () {
      expect(Validators.confirmPassword('', 'secret123'), 'اكتب كلمة السر تاني');
    });

    test('different password gives a message', () {
      expect(Validators.confirmPassword('secret124', 'secret123'),
          'كلمة السر مش زي بعضها');
    });

    test('same password passes', () {
      expect(Validators.confirmPassword('secret123', 'secret123'), isNull);
    });
  });
}
