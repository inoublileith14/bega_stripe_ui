import 'package:freezed_annotation/freezed_annotation.dart';

part 'currency_model.freezed.dart';
part 'currency_model.g.dart';

@freezed
class Currency with _$Currency {
  const factory Currency({
    required String code,
    required String name,
    required String symbol,
    @Default(2) int decimalPlaces,
    @Default(true) bool isActive,
  }) = _Currency;

  factory Currency.fromJson(Map<String, dynamic> json) =>
      _$CurrencyFromJson(json);
}

class CurrencyHelper {
  static const List<Currency> supportedCurrencies = [
    Currency(code: 'USD', name: 'US Dollar', symbol: '\$'),
    Currency(code: 'EUR', name: 'Euro', symbol: '€'),
    Currency(code: 'GBP', name: 'British Pound', symbol: '£'),
    Currency(code: 'CAD', name: 'Canadian Dollar', symbol: 'CA\$'),
    Currency(code: 'AUD', name: 'Australian Dollar', symbol: 'A\$'),
    Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥', decimalPlaces: 0),
    Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF'),
    Currency(code: 'SEK', name: 'Swedish Krona', symbol: 'kr'),
    Currency(code: 'NOK', name: 'Norwegian Krone', symbol: 'kr'),
    Currency(code: 'DKK', name: 'Danish Krone', symbol: 'kr'),
    Currency(code: 'PLN', name: 'Polish Zloty', symbol: 'zł'),
    Currency(code: 'CZK', name: 'Czech Koruna', symbol: 'Kč'),
    Currency(code: 'HUF', name: 'Hungarian Forint', symbol: 'Ft', decimalPlaces: 0),
    Currency(code: 'BGN', name: 'Bulgarian Lev', symbol: 'лв'),
    Currency(code: 'RON', name: 'Romanian Leu', symbol: 'lei'),
    Currency(code: 'HRK', name: 'Croatian Kuna', symbol: 'kn'),
    Currency(code: 'BRL', name: 'Brazilian Real', symbol: 'R\$'),
    Currency(code: 'MXN', name: 'Mexican Peso', symbol: 'MX\$'),
    Currency(code: 'SGD', name: 'Singapore Dollar', symbol: 'S\$'),
    Currency(code: 'HKD', name: 'Hong Kong Dollar', symbol: 'HK\$'),
    Currency(code: 'NZD', name: 'New Zealand Dollar', symbol: 'NZ\$'),
    Currency(code: 'KRW', name: 'South Korean Won', symbol: '₩', decimalPlaces: 0),
    Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹'),
    Currency(code: 'MYR', name: 'Malaysian Ringgit', symbol: 'RM'),
    Currency(code: 'THB', name: 'Thai Baht', symbol: '฿'),
    Currency(code: 'IDR', name: 'Indonesian Rupiah', symbol: 'Rp', decimalPlaces: 0),
    Currency(code: 'PHP', name: 'Philippine Peso', symbol: '₱'),
  ];

  static Currency? findByCode(String code) {
    try {
      return supportedCurrencies.firstWhere(
        (currency) => currency.code.toLowerCase() == code.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  static String formatAmount(double amount, Currency currency) {
    final rounded = (amount * (currency.decimalPlaces == 0 ? 1 : 100)).round();
    final formatted = currency.decimalPlaces == 0
        ? rounded.toString()
        : (rounded / 100).toStringAsFixed(currency.decimalPlaces);
    
    return '${currency.symbol}$formatted';
  }

  static String formatAmountWithCode(double amount, String currencyCode) {
    final currency = findByCode(currencyCode);
    if (currency == null) {
      return '$currencyCode ${amount.toStringAsFixed(2)}';
    }
    return formatAmount(amount, currency);
  }

  static List<Currency> getPopularCurrencies() {
    return supportedCurrencies.take(10).toList();
  }

  static bool isValidCurrencyCode(String code) {
    return findByCode(code) != null;
  }
}