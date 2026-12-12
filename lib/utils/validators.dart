// The validation messages of the profile and the login forms.
class Validators {
  const Validators._();

  static String? name(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'اكتب اسمك الأول';
    if (text.length < 3) return 'الاسم لازم ٣ حروف على الأقل';
    return null;
  }

  static String? email(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'اكتب البريد الإلكتروني';
    final RegExp pattern = RegExp(r'^[\w.\-]+@[\w\-]+\.[a-zA-Z]{2,}$');
    if (!pattern.hasMatch(text)) {
      return 'البريد مش صحيح، اكتبه بالشكل ده: name@example.com';
    }
    return null;
  }

  static String? age(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'اكتب سنك';
    final int? number = int.tryParse(text);
    if (number == null) return 'السن لازم يكون رقم';
    if (number < 10 || number > 99) return 'السن لازم يكون بين ١٠ و ٩٩';
    return null;
  }

  static String? password(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) return 'اكتب كلمة السر';
    if (text.length < 6) return 'كلمة السر لازم ٦ حروف أو أرقام على الأقل';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final String text = value ?? '';
    if (text.isEmpty) return 'اكتب كلمة السر تاني';
    if (text != password) return 'كلمة السر مش زي بعضها';
    return null;
  }
}
