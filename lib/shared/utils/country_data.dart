class Country {
  final String name;
  final String flag;
  final String code;
  final String dialCode;
  final int minLength;
  final int maxLength;

  const Country({
    required this.name,
    required this.flag,
    required this.code,
    required this.dialCode,
    required this.minLength,
    required this.maxLength,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Country &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          dialCode == other.dialCode;

  @override
  int get hashCode => code.hashCode ^ dialCode.hashCode;
}

class ParsedPhone {
  final Country country;
  final String localNumber;

  ParsedPhone({required this.country, required this.localNumber});
}

abstract class CountryData {
  static const Country defaultCountry = Country(
    name: 'Pakistan',
    flag: '🇵🇰',
    code: 'PK',
    dialCode: '+92',
    minLength: 10,
    maxLength: 10,
  );

  static ParsedPhone parse(String fullPhone) {
    String cleaned = fullPhone.trim().replaceAll(' ', '');
    if (cleaned.isEmpty) {
      return ParsedPhone(country: defaultCountry, localNumber: '');
    }

    // Convert 00 to + prefix
    if (cleaned.startsWith('00')) {
      cleaned = '+' + cleaned.substring(2);
    } else if (!cleaned.startsWith('+')) {
      cleaned = '+' + cleaned;
    }

    // Sort countries by dialCode length descending to match longest dial codes first
    final sorted = List<Country>.from(countries)
      ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));

    for (final c in sorted) {
      if (cleaned.startsWith(c.dialCode)) {
        String local = cleaned.substring(c.dialCode.length);
        // Strip leading zero if the user included it after country code (e.g. +920300...)
        if (local.startsWith('0') && local.length > 1) {
          local = local.substring(1);
        }
        return ParsedPhone(country: c, localNumber: local);
      }
    }

    // Fallback if no country dial code matched
    String local = cleaned;
    if (local.startsWith('+')) {
      local = local.substring(1);
    }
    if (local.startsWith('0') && local.length > 1) {
      local = local.substring(1);
    }
    return ParsedPhone(country: defaultCountry, localNumber: local);
  }

  static const List<Country> countries = [
    Country(name: 'Afghanistan', flag: '🇦🇫', code: 'AF', dialCode: '+93', minLength: 9, maxLength: 9),
    Country(name: 'Albania', flag: '🇦🇱', code: 'AL', dialCode: '+355', minLength: 9, maxLength: 9),
    Country(name: 'Algeria', flag: '🇩🇿', code: 'DZ', dialCode: '+213', minLength: 9, maxLength: 9),
    Country(name: 'Andorra', flag: '🇦🇩', code: 'AD', dialCode: '+376', minLength: 6, maxLength: 9),
    Country(name: 'Angola', flag: '🇦🇴', code: 'AO', dialCode: '+244', minLength: 9, maxLength: 9),
    Country(name: 'Argentina', flag: '🇦🇷', code: 'AR', dialCode: '+54', minLength: 10, maxLength: 10),
    Country(name: 'Armenia', flag: '🇦🇲', code: 'AM', dialCode: '+374', minLength: 8, maxLength: 8),
    Country(name: 'Australia', flag: '🇦🇺', code: 'AU', dialCode: '+61', minLength: 9, maxLength: 9),
    Country(name: 'Austria', flag: '🇦🇹', code: 'AT', dialCode: '+43', minLength: 10, maxLength: 11),
    Country(name: 'Azerbaijan', flag: '🇦🇿', code: 'AZ', dialCode: '+994', minLength: 9, maxLength: 9),
    Country(name: 'Bahrain', flag: '🇧🇭', code: 'BH', dialCode: '+973', minLength: 8, maxLength: 8),
    Country(name: 'Bangladesh', flag: '🇧🇩', code: 'BD', dialCode: '+880', minLength: 10, maxLength: 10),
    Country(name: 'Belarus', flag: '🇧🇾', code: 'BY', dialCode: '+375', minLength: 9, maxLength: 9),
    Country(name: 'Belgium', flag: '🇧🇪', code: 'BE', dialCode: '+32', minLength: 9, maxLength: 9),
    Country(name: 'Bolivia', flag: '🇧🇴', code: 'BO', dialCode: '+591', minLength: 8, maxLength: 8),
    Country(name: 'Bosnia and Herzegovina', flag: '🇧🇦', code: 'BA', dialCode: '+387', minLength: 8, maxLength: 9),
    Country(name: 'Brazil', flag: '🇧🇷', code: 'BR', dialCode: '+55', minLength: 10, maxLength: 11),
    Country(name: 'Bulgaria', flag: '🇧🇬', code: 'BG', dialCode: '+359', minLength: 9, maxLength: 9),
    Country(name: 'Cambodia', flag: '🇰🇭', code: 'KH', dialCode: '+855', minLength: 8, maxLength: 9),
    Country(name: 'Canada', flag: '🇨🇦', code: 'CA', dialCode: '+1', minLength: 10, maxLength: 10),
    Country(name: 'Chile', flag: '🇨🇱', code: 'CL', dialCode: '+56', minLength: 9, maxLength: 9),
    Country(name: 'China', flag: '🇨🇳', code: 'CN', dialCode: '+86', minLength: 11, maxLength: 11),
    Country(name: 'Colombia', flag: '🇨🇴', code: 'CO', dialCode: '+57', minLength: 10, maxLength: 10),
    Country(name: 'Costa Rica', flag: '🇨🇷', code: 'CR', dialCode: '+506', minLength: 8, maxLength: 8),
    Country(name: 'Croatia', flag: '🇭🇷', code: 'HR', dialCode: '+385', minLength: 9, maxLength: 9),
    Country(name: 'Cyprus', flag: '🇨🇾', code: 'CY', dialCode: '+357', minLength: 8, maxLength: 8),
    Country(name: 'Czech Republic', flag: '🇨🇿', code: 'CZ', dialCode: '+420', minLength: 9, maxLength: 9),
    Country(name: 'Denmark', flag: '🇩🇰', code: 'DK', dialCode: '+45', minLength: 8, maxLength: 8),
    Country(name: 'Ecuador', flag: '🇪🇨', code: 'EC', dialCode: '+593', minLength: 9, maxLength: 9),
    Country(name: 'Egypt', flag: '🇪🇬', code: 'EG', dialCode: '+20', minLength: 10, maxLength: 10),
    Country(name: 'Estonia', flag: '🇪🇪', code: 'EE', dialCode: '+372', minLength: 7, maxLength: 10),
    Country(name: 'Ethiopia', flag: '🇪🇹', code: 'ET', dialCode: '+251', minLength: 9, maxLength: 9),
    Country(name: 'Finland', flag: '🇫🇮', code: 'FI', dialCode: '+358', minLength: 9, maxLength: 10),
    Country(name: 'France', flag: '🇫🇷', code: 'FR', dialCode: '+33', minLength: 9, maxLength: 9),
    Country(name: 'Georgia', flag: '🇬🇪', code: 'GE', dialCode: '+995', minLength: 9, maxLength: 9),
    Country(name: 'Germany', flag: '🇩🇪', code: 'DE', dialCode: '+49', minLength: 10, maxLength: 11),
    Country(name: 'Ghana', flag: '🇬🇭', code: 'GH', dialCode: '+233', minLength: 9, maxLength: 9),
    Country(name: 'Greece', flag: '🇬🇷', code: 'GR', dialCode: '+30', minLength: 10, maxLength: 10),
    Country(name: 'Guatemala', flag: '🇬🇹', code: 'GT', dialCode: '+502', minLength: 8, maxLength: 8),
    Country(name: 'Honduras', flag: '🇭🇳', code: 'HN', dialCode: '+504', minLength: 8, maxLength: 8),
    Country(name: 'Hong Kong', flag: '🇭🇰', code: 'HK', dialCode: '+852', minLength: 8, maxLength: 8),
    Country(name: 'Hungary', flag: '🇭🇺', code: 'HU', dialCode: '+36', minLength: 9, maxLength: 9),
    Country(name: 'Iceland', flag: '🇮🇸', code: 'IS', dialCode: '+354', minLength: 7, maxLength: 9),
    Country(name: 'India', flag: '🇮🇳', code: 'IN', dialCode: '+91', minLength: 10, maxLength: 10),
    Country(name: 'Indonesia', flag: '🇮🇩', code: 'ID', dialCode: '+62', minLength: 9, maxLength: 12),
    Country(name: 'Iran', flag: '🇮🇷', code: 'IR', dialCode: '+98', minLength: 10, maxLength: 10),
    Country(name: 'Iraq', flag: '🇮🇶', code: 'IQ', dialCode: '+964', minLength: 10, maxLength: 10),
    Country(name: 'Ireland', flag: '🇮🇪', code: 'IE', dialCode: '+353', minLength: 9, maxLength: 9),
    Country(name: 'Israel', flag: '🇮🇱', code: 'IL', dialCode: '+972', minLength: 9, maxLength: 9),
    Country(name: 'Italy', flag: '🇮🇹', code: 'IT', dialCode: '+39', minLength: 10, maxLength: 10),
    Country(name: 'Japan', flag: '🇯🇵', code: 'JP', dialCode: '+81', minLength: 10, maxLength: 10),
    Country(name: 'Jordan', flag: '🇯🇴', code: 'JO', dialCode: '+962', minLength: 9, maxLength: 9),
    Country(name: 'Kazakhstan', flag: '🇰🇿', code: 'KZ', dialCode: '+7', minLength: 10, maxLength: 10),
    Country(name: 'Kenya', flag: '🇰🇪', code: 'KE', dialCode: '+254', minLength: 9, maxLength: 9),
    Country(name: 'Kuwait', flag: '🇰🇼', code: 'KW', dialCode: '+965', minLength: 8, maxLength: 8),
    Country(name: 'Lebanon', flag: '🇱🇧', code: 'LB', dialCode: '+961', minLength: 7, maxLength: 8),
    Country(name: 'Libya', flag: '🇱🇾', code: 'LY', dialCode: '+218', minLength: 9, maxLength: 9),
    Country(name: 'Luxembourg', flag: '🇱🇺', code: 'LU', dialCode: '+352', minLength: 9, maxLength: 9),
    Country(name: 'Malaysia', flag: '🇲🇾', code: 'MY', dialCode: '+60', minLength: 9, maxLength: 10),
    Country(name: 'Maldives', flag: '🇲🇻', code: 'MV', dialCode: '+960', minLength: 7, maxLength: 7),
    Country(name: 'Mexico', flag: '🇲🇽', code: 'MX', dialCode: '+52', minLength: 10, maxLength: 10),
    Country(name: 'Morocco', flag: '🇲🇦', code: 'MA', dialCode: '+212', minLength: 9, maxLength: 9),
    Country(name: 'Nepal', flag: '🇳🇵', code: 'NP', dialCode: '+977', minLength: 10, maxLength: 10),
    Country(name: 'Netherlands', flag: '🇳🇱', code: 'NL', dialCode: '+31', minLength: 9, maxLength: 9),
    Country(name: 'New Zealand', flag: '🇳🇿', code: 'NZ', dialCode: '+64', minLength: 8, maxLength: 10),
    Country(name: 'Nigeria', flag: '🇳🇬', code: 'NG', dialCode: '+234', minLength: 10, maxLength: 10),
    Country(name: 'Norway', flag: '🇳🇴', code: 'NO', dialCode: '+47', minLength: 8, maxLength: 8),
    Country(name: 'Oman', flag: '🇴🇲', code: 'OM', dialCode: '+968', minLength: 8, maxLength: 8),
    Country(name: 'Pakistan', flag: '🇵🇰', code: 'PK', dialCode: '+92', minLength: 10, maxLength: 10),
    Country(name: 'Palestine', flag: '🇵🇸', code: 'PS', dialCode: '+970', minLength: 9, maxLength: 9),
    Country(name: 'Panama', flag: '🇵🇦', code: 'PA', dialCode: '+507', minLength: 8, maxLength: 8),
    Country(name: 'Paraguay', flag: '🇵🇾', code: 'PY', dialCode: '+595', minLength: 9, maxLength: 9),
    Country(name: 'Peru', flag: '🇵🇪', code: 'PE', dialCode: '+51', minLength: 9, maxLength: 9),
    Country(name: 'Philippines', flag: '🇵🇭', code: 'PH', dialCode: '+63', minLength: 10, maxLength: 10),
    Country(name: 'Poland', flag: '🇵🇱', code: 'PL', dialCode: '+48', minLength: 9, maxLength: 9),
    Country(name: 'Portugal', flag: '🇵🇹', code: 'PT', dialCode: '+351', minLength: 9, maxLength: 9),
    Country(name: 'Qatar', flag: '🇶🇦', code: 'QA', dialCode: '+974', minLength: 8, maxLength: 8),
    Country(name: 'Romania', flag: '🇷🇴', code: 'RO', dialCode: '+40', minLength: 9, maxLength: 9),
    Country(name: 'Russia', flag: '🇷🇺', code: 'RU', dialCode: '+7', minLength: 10, maxLength: 10),
    Country(name: 'Saudi Arabia', flag: '🇸🇦', code: 'SA', dialCode: '+966', minLength: 9, maxLength: 9),
    Country(name: 'Singapore', flag: '🇸🇬', code: 'SG', dialCode: '+65', minLength: 8, maxLength: 8),
    Country(name: 'Slovakia', flag: '🇸🇰', code: 'SK', dialCode: '+421', minLength: 9, maxLength: 9),
    Country(name: 'Slovenia', flag: '🇸🇮', code: 'SI', dialCode: '+386', minLength: 8, maxLength: 8),
    Country(name: 'South Africa', flag: '🇿🇦', code: 'ZA', dialCode: '+27', minLength: 9, maxLength: 9),
    Country(name: 'South Korea', flag: '🇰🇷', code: 'KR', dialCode: '+82', minLength: 9, maxLength: 10),
    Country(name: 'Spain', flag: '🇪🇸', code: 'ES', dialCode: '+34', minLength: 9, maxLength: 9),
    Country(name: 'Sri Lanka', flag: '🇱🇰', code: 'LK', dialCode: '+94', minLength: 9, maxLength: 9),
    Country(name: 'Sweden', flag: '🇸🇪', code: 'SE', dialCode: '+46', minLength: 9, maxLength: 10),
    Country(name: 'Switzerland', flag: '🇨🇭', code: 'CH', dialCode: '+41', minLength: 9, maxLength: 9),
    Country(name: 'Taiwan', flag: '🇹🇼', code: 'TW', dialCode: '+886', minLength: 8, maxLength: 9),
    Country(name: 'Thailand', flag: '🇹🇭', code: 'TH', dialCode: '+66', minLength: 9, maxLength: 9),
    Country(name: 'Tunisia', flag: '🇹🇳', code: 'TN', dialCode: '+216', minLength: 8, maxLength: 8),
    Country(name: 'Turkey', flag: '🇹🇷', code: 'TR', dialCode: '+90', minLength: 10, maxLength: 10),
    Country(name: 'Ukraine', flag: '🇺🇦', code: 'UA', dialCode: '+380', minLength: 9, maxLength: 9),
    Country(name: 'United Arab Emirates', flag: '🇦🇪', code: 'AE', dialCode: '+971', minLength: 9, maxLength: 9),
    Country(name: 'United Kingdom', flag: '🇬🇧', code: 'GB', dialCode: '+44', minLength: 10, maxLength: 10),
    Country(name: 'United States', flag: '🇺🇸', code: 'US', dialCode: '+1', minLength: 10, maxLength: 10),
    Country(name: 'Uruguay', flag: '🇺🇾', code: 'UY', dialCode: '+598', minLength: 8, maxLength: 9),
    Country(name: 'Uzbekistan', flag: '🇺🇿', code: 'UZ', dialCode: '+998', minLength: 9, maxLength: 9),
    Country(name: 'Venezuela', flag: '🇻🇪', code: 'VE', dialCode: '+58', minLength: 10, maxLength: 10),
    Country(name: 'Vietnam', flag: '🇻🇳', code: 'VN', dialCode: '+84', minLength: 9, maxLength: 10),
  ];
}

extension CountryExample on Country {
  String get example {
    switch (code) {
      case 'PK':
        return '300 1234567';
      case 'US':
      case 'CA':
        return '201 555 0123';
      case 'GB':
        return '7123 456789';
      case 'IN':
        return '98765 43210';
      case 'AE':
        return '50 123 4567';
      case 'SA':
        return '50 123 4567';
      case 'AU':
        return '412 345 678';
      default:
        return '123 456 789';
    }
  }
}

