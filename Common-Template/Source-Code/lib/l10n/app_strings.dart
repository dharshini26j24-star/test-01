import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../utils/password_policy.dart';

/// English and Tamil strings used throughout LICENSIA.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    final result = Localizations.of<AppStrings>(context, AppStrings);
    assert(result != null, 'No AppStrings found in context.');
    return result!;
  }

  bool get _ta => locale.languageCode == 'ta';

  String _s(String en, String ta) => _ta ? ta : en;

  // Shared / branding
  String get tagline => _s(
        'Creative Commons & legal awareness',
        'கிரியேட்டிவ் காமன்ஸ் & சட்ட விழிப்புணர்வு',
      );

  String get disclaimer => _s(
        'LICENSIA provides educational information, not legal advice.',
        'LICENSIA கல்வித் தகவலை மட்டுமே வழங்குகிறது; இது சட்ட ஆலோசனை அல்ல.',
      );

  // Welcome screen
  String get welcomeHeadline => _s(
        'Create, share and reuse with confidence.',
        'நம்பிக்கையுடன் உருவாக்குங்கள், பகிருங்கள், மீண்டும் பயன்படுத்துங்கள்.',
      );

  String get welcomeSubtitle => _s(
        'LICENSIA turns copyright and content licensing into clear, practical '
            'guidance — so you always know what you can use and how to credit it.',
        'LICENSIA பதிப்புரிமை மற்றும் உள்ளடக்க உரிமத்தை தெளிவான, நடைமுறை '
            'வழிகாட்டுதலாக மாற்றுகிறது — எனவே எதைப் பயன்படுத்தலாம், '
            'எவ்வாறு நன்றி கூறுவது என்பதை எப்போதும் அறிவீர்கள்.',
      );

  String get getStarted => _s('Get started', 'தொடங்குங்கள்');

  String get learnMore => _s('Learn more', 'மேலும் அறிக');

  String get trustFree => _s('Free to use', 'இலவசமாகப் பயன்படுத்தலாம்');

  String get trustOffline =>
      _s('Works offline', 'இணையம் இல்லாமல் செயல்படும்');

  String get trustNoAccount => _s('No account needed', 'கணக்கு தேவையில்லை');

  String get whatYouCanDo => _s('WHAT YOU CAN DO', 'நீங்கள் செய்யக்கூடியவை');

  String get featureCopyrightTitle =>
      _s('Understand copyright', 'பதிப்புரிமையைப் புரிந்து கொள்ளுங்கள்');

  String get featureCopyrightDesc => _s(
        'Short, plain-language lessons on copyright, fair use and the public '
            'domain.',
        'பதிப்புரிமை, நியாயமான பயன்பாடு மற்றும் பொது உரிமை பற்றிய '
            'சுருக்கமான, எளிய பாடங்கள்.',
      );

  String get featureLicenseTitle => _s(
        'Choose the right license',
        'சரியான உரிமத்தைத் தேர்வு செய்யுங்கள்',
      );

  String get featureLicenseDesc => _s(
        'Answer a few questions and get a Creative Commons license that fits '
            'your work.',
        'சில கேள்விகளுக்கு பதிலளித்து, உங்கள் படைப்பிற்கு ஏற்ற '
            'கிரியேட்டிவ் காமன்ஸ் உரிமத்தைப் பெறுங்கள்.',
      );

  String get featureReuseTitle =>
      _s('Reuse safely', 'பாதுகாப்பாக மீண்டும் பயன்படுத்துங்கள்');

  String get featureReuseDesc => _s(
        'Check how content can be used and generate a correct attribution '
            'every time.',
        'உள்ளடக்கத்தை எவ்வாறு பயன்படுத்தலாம் எனப் பாருங்கள், ஒவ்வொரு '
            'முறையும் சரியான நன்றி உரையை உருவாக்குங்கள்.',
      );

  String get aboutSummary => _s(
        'Understand copyright, choose a license and reuse content safely.',
        'பதிப்புரிமையைப் புரிந்து கொள்ளுங்கள், உரிமத்தைத் தேர்வு செய்யுங்கள், '
            'உள்ளடக்கத்தை பாதுகாப்பாக மீண்டும் பயன்படுத்துங்கள்.',
      );

  // Home & navigation
  String get homeTitle => _s('Welcome to LICENSIA', 'LICENSIA-விற்கு வரவேற்கிறோம்');

  String get homeMessage => _s(
        'Start by exploring copyright basics or choosing a license.',
        'பதிப்புரிமையின் அடிப்படைகளை அறியத் தொடங்குங்கள் அல்லது '
            'உரிமத்தைத் தேர்வு செய்யுங்கள்.',
      );

  String get learnTitle => _s('Learn', 'கற்க');

  String get learnMessage => _s(
        'Plain-language lessons on copyright and Creative Commons.',
        'பதிப்புரிமை மற்றும் கிரியேட்டிவ் காமன்ஸ் பற்றிய எளிய பாடங்கள்.',
      );

  String get licensesTitle => _s('Licenses', 'உரிமங்கள்');

  String get licensesMessage => _s(
        'Compare licenses and find the right one for your work.',
        'உரிமங்களை ஒப்பிட்டு, உங்கள் படைப்பிற்கு ஏற்றதைக் கண்டறியுங்கள்.',
      );

  String get navHome => _s('Home', 'முகப்பு');

  String get navLearn => _s('Learn', 'கற்க');

  String get navLicenses => _s('Licenses', 'உரிமங்கள்');

  String get navAccount => _s('Account', 'கணக்கு');

  // Account
  String get accountTitle => _s('Your account', 'உங்கள் கணக்கு');

  String get accountSignedOutMessage => _s(
        'Sign in or create a local account to save your licenses and progress '
            'on this device.',
        'இந்தச் சாதனத்தில் உங்கள் உரிமங்களையும் முன்னேற்றத்தையும் சேமிக்க '
            'உள்நுழையுங்கள் அல்லது உள்ளூர் கணக்கை உருவாக்குங்கள்.',
      );

  String get signInOrCreate =>
      _s('Sign in or create account', 'உள்நுழையவும் அல்லது கணக்கை உருவாக்கவும்');

  String get signedInOnDevice =>
      _s('Signed in on this device', 'இந்தச் சாதனத்தில் உள்நுழைந்துள்ளீர்கள்');

  String get changePassword => _s('Change password', 'கடவுச்சொல்லை மாற்றுக');

  String get logout => _s('Log out', 'வெளியேறு');

  String get signedOut => _s('Signed out.', 'வெளியேறிவிட்டீர்கள்.');

  String get accountSecurityNote => _s(
        'Your password is stored on this device only, as a salted hash. Never '
            'share your password or recovery code.',
        'உங்கள் கடவுச்சொல் இந்தச் சாதனத்தில் மட்டுமே, உப்பு (salt) சேர்க்கப்பட்ட '
            'ஹாஷ் ஆகச் சேமிக்கப்படுகிறது. உங்கள் கடவுச்சொல்லையோ '
            'மீட்டெடுப்புக் குறியீட்டையோ யாருடனும் பகிர வேண்டாம்.',
      );

  // Auth screens
  String get authCreateTitle => _s('Create your account', 'உங்கள் கணக்கை உருவாக்குங்கள்');

  String get authWelcomeBack => _s('Welcome back', 'மீண்டும் வருக');

  String get authCreateSubtitle => _s(
        'Save your licenses and progress on this device.',
        'உங்கள் உரிமங்களையும் முன்னேற்றத்தையும் இந்தச் சாதனத்தில் சேமிக்கவும்.',
      );

  String get authLoginSubtitle => _s(
        'Sign in to continue with your LICENSIA account.',
        'உங்கள் LICENSIA கணக்குடன் தொடர உள்நுழையுங்கள்.',
      );

  String get emailLabel => _s('Email', 'மின்னஞ்சல்');

  String get passwordLabel => _s('Password', 'கடவுச்சொல்');

  String get confirmPasswordLabel =>
      _s('Confirm password', 'கடவுச்சொல்லை உறுதிப்படுத்துங்கள்');

  String get newPasswordLabel => _s('New password', 'புதிய கடவுச்சொல்');

  String get currentPasswordLabel =>
      _s('Current password', 'தற்போதைய கடவுச்சொல்');

  String get confirmNewPasswordLabel =>
      _s('Confirm new password', 'புதிய கடவுச்சொல்லை உறுதிப்படுத்துங்கள்');

  String get showPassword => _s('Show password', 'கடவுச்சொல்லைக் காட்டு');

  String get hidePassword => _s('Hide password', 'கடவுச்சொல்லை மறை');

  String get forgotPassword => _s('Forgot password?', 'கடவுச்சொல் மறந்ததா?');

  String get createAccount => _s('Create account', 'கணக்கை உருவாக்கு');

  String get signIn => _s('Sign in', 'உள்நுழை');

  String get alreadyHaveAccount =>
      _s('Already have an account?', 'ஏற்கனவே கணக்கு உள்ளதா?');

  String get dontHaveAccount => _s("Don't have an account?", 'கணக்கு இல்லையா?');

  String get createOne => _s('Create one', 'ஒன்றை உருவாக்குங்கள்');

  String get recoveryTitle =>
      _s('Save your recovery code', 'உங்கள் மீட்டெடுப்புக் குறியீட்டைச் சேமிக்கவும்');

  String get recoveryMessage => _s(
        'Use this one-time code to reset your password if you forget it. It '
            'will not be shown again.',
        'உங்கள் கடவுச்சொல்லை மறந்தால் அதை மீட்டமைக்க இந்த ஒரு முறை குறியீடு '
            'தேவைப்படும். இது மீண்டும் காட்டப்படாது.',
      );

  String get copy => _s('Copy', 'நகலெடு');

  String get recoveryCopied =>
      _s('Recovery code copied.', 'மீட்டெடுப்புக் குறியீடு நகலெடுக்கப்பட்டது.');

  String get recoverySaved => _s('I have saved it', 'நான் சேமித்துவிட்டேன்');

  String get resetPasswordTitle =>
      _s('Reset password', 'கடவுச்சொல்லை மீட்டமை');

  String get resetPasswordMessage => _s(
        'Enter the recovery code you saved when you created your account, then '
            'choose a new password.',
        'உங்கள் கணக்கை உருவாக்கும்போது சேமித்த மீட்டெடுப்புக் குறியீட்டை '
            'உள்ளிடுங்கள், பின்னர் புதிய கடவுச்சொல்லைத் தேர்வு செய்யுங்கள்.',
      );

  String get recoveryCodeLabel =>
      _s('Recovery code', 'மீட்டெடுப்புக் குறியீடு');

  String get resetPasswordButton =>
      _s('Reset password', 'கடவுச்சொல்லை மீட்டமை');

  String get resetPasswordSuccess => _s(
        'Password updated. You can sign in with your new password.',
        'கடவுச்சொல் புதுப்பிக்கப்பட்டது. உங்கள் புதிய கடவுச்சொல்லுடன் உள்நுழையலாம்.',
      );

  String get changePasswordTitle =>
      _s('Change password', 'கடவுச்சொல்லை மாற்றுக');

  String get changePasswordMessage => _s(
        'Choose a new password for your account. You will stay signed in on '
            'this device.',
        'உங்கள் கணக்கிற்கு புதிய கடவுச்சொல்லைத் தேர்வு செய்யுங்கள். '
            'இந்தச் சாதனத்தில் நீங்கள் உள்நுழைந்தே இருப்பீர்கள்.',
      );

  String get updatePassword => _s('Update password', 'கடவுச்சொல்லைப் புதுப்பி');

  String get changePasswordSuccess =>
      _s('Password changed successfully.', 'கடவுச்சொல் வெற்றிகரமாக மாற்றப்பட்டது.');

  // Validation
  String get emailRequired => _s('Email is required.', 'மின்னஞ்சல் தேவை.');

  String get invalidEmail =>
      _s('Enter a valid email address.', 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடுங்கள்.');

  String get passwordRequired => _s('Password is required.', 'கடவுச்சொல் தேவை.');

  String get newPasswordRequired =>
      _s('New password is required.', 'புதிய கடவுச்சொல் தேவை.');

  String get currentPasswordRequired =>
      _s('Current password is required.', 'தற்போதைய கடவுச்சொல் தேவை.');

  String get recoveryCodeRequired =>
      _s('Recovery code is required.', 'மீட்டெடுப்புக் குறியீடு தேவை.');

  String get passwordsDoNotMatch =>
      _s('Passwords do not match.', 'கடவுச்சொற்கள் பொருந்தவில்லை.');

  String get passwordSummary => _s(
        'Use at least 8 characters with an uppercase letter, a lowercase '
            'letter, a number and a symbol.',
        'குறைந்தது 8 எழுத்துகள், ஒரு பெரிய எழுத்து, ஒரு சிறிய எழுத்து, '
            'ஒரு எண் மற்றும் ஒரு சின்னம் பயன்படுத்தவும்.',
      );

  // Password checklist
  String get passwordStrength => _s('Password strength', 'கடவுச்சொல் வலிமை');

  String passwordRule(PasswordRule rule) {
    switch (rule) {
      case PasswordRule.minLength:
        return _s('At least 8 characters', 'குறைந்தது 8 எழுத்துகள்');
      case PasswordRule.uppercase:
        return _s('One uppercase letter (A-Z)', 'ஒரு பெரிய எழுத்து (A-Z)');
      case PasswordRule.lowercase:
        return _s('One lowercase letter (a-z)', 'ஒரு சிறிய எழுத்து (a-z)');
      case PasswordRule.number:
        return _s('One number (0-9)', 'ஒரு எண் (0-9)');
      case PasswordRule.symbol:
        return _s('One symbol (!@#\$%...)', 'ஒரு சின்னம் (!@#\$%...)');
    }
  }

  // Auth service errors
  String authError(AuthError error) {
    switch (error) {
      case AuthError.emailRequired:
        return emailRequired;
      case AuthError.invalidEmail:
        return invalidEmail;
      case AuthError.weakPassword:
        return _s(
          'Password does not meet the requirements.',
          'கடவுச்சொல் தேவைகளைப் பூர்த்தி செய்யவில்லை.',
        );
      case AuthError.passwordsDoNotMatch:
        return passwordsDoNotMatch;
      case AuthError.emailInUse:
        return _s(
          'An account with this email already exists.',
          'இந்த மின்னஞ்சலுடன் ஒரு கணக்கு ஏற்கனவே உள்ளது.',
        );
      case AuthError.missingCredentials:
        return _s(
          'Enter your email and password.',
          'உங்கள் மின்னஞ்சலையும் கடவுச்சொல்லையும் உள்ளிடுங்கள்.',
        );
      case AuthError.invalidCredentials:
        return _s(
          'Invalid email or password.',
          'தவறான மின்னஞ்சல் அல்லது கடவுச்சொல்.',
        );
      case AuthError.notSignedIn:
        return _s('You must be signed in.', 'நீங்கள் உள்நுழைந்திருக்க வேண்டும்.');
      case AuthError.accountNotFound:
        return _s('Account not found.', 'கணக்கு கிடைக்கவில்லை.');
      case AuthError.currentPasswordIncorrect:
        return _s(
          'Current password is incorrect.',
          'தற்போதைய கடவுச்சொல் தவறானது.',
        );
      case AuthError.newPasswordWeak:
        return _s(
          'New password does not meet the requirements.',
          'புதிய கடவுச்சொல் தேவைகளைப் பூர்த்தி செய்யவில்லை.',
        );
      case AuthError.newPasswordSame:
        return _s(
          'New password must be different from the current one.',
          'புதிய கடவுச்சொல் தற்போதையதிலிருந்து வேறுபட்டதாக இருக்க வேண்டும்.',
        );
      case AuthError.invalidRecovery:
        return _s(
          'Invalid email or recovery code.',
          'தவறான மின்னஞ்சல் அல்லது மீட்டெடுப்புக் குறியீடு.',
        );
    }
  }

  // Language switcher
  String get language => _s('Language', 'மொழி');

  String get changeLanguage => _s('Change language', 'மொழியை மாற்றுக');
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'ta';

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture<AppStrings>(AppStrings(locale));

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
