import 'package:flutter/foundation.dart';

import '../api.dart';
import '../currency_repository.dart';
import '../rate.dart';

enum ConverterStatus { idle, loading, success, error }

class ConverterState extends ChangeNotifier {
  final CurrencyRepository _repository;

  ConverterState(this._repository);

  static const currencies = [
    'EUR', 'USD', 'RUB', 'KZT', 'GBP',
    'CNY', 'JPY', 'TRY', 'BYN', 'UAH',
    'THB', 'VND'
  ];

  String _fromCurrency = 'EUR';
  String _toCurrency = 'RUB';

  ConverterStatus _status = ConverterStatus.idle;
  String? _error;
  CurrencyRate? _rate;
  double? _result;

  String get fromCurrency => _fromCurrency;
  String get toCurrency => _toCurrency;
  ConverterStatus get status => _status;
  String? get error => _error;
  double? get result => _result;
  DateTime? get updatedAt => _rate?.updatedAt;
  double? get targetRate => _rate?.rateFor(_toCurrency);
  bool get isCached => _rate?.isCached ?? false;

  void setFromCurrency(String value) {
    if (_fromCurrency == value) return;
    _fromCurrency = value;
    _clearResult();
  }

  void setToCurrency(String value) {
    if (_toCurrency == value) return;
    _toCurrency = value;
    _clearResult();
  }

  void swapCurrencies() {
    final tmp = _fromCurrency;
    _fromCurrency = _toCurrency;
    _toCurrency = tmp;
    _clearResult();
  }

  void _clearResult() {
    _status = ConverterStatus.idle;
    _error = null;
    _result = null;
    notifyListeners();
  }

  Future<void> convert(String rawAmount) async {
    final normalized = rawAmount.trim().replaceAll(',', '.');

    if (normalized.isEmpty) {
      _setError('Введите сумму');
      return;
    }

    final amount = double.tryParse(normalized);

    if (amount == null) {
      _setError('Некорректная сумма');
      return;
    }

    if (amount <= 0) {
      _setError('Сумма должна быть больше нуля');
      return;
    }

    _status = ConverterStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final rate = await _repository.fetchLatest(_fromCurrency);
      final target = rate.rateFor(_toCurrency);

      if (target == null) {
        throw ApiException('Валюта $_toCurrency отсутствует в ответе API');
      }

      _rate = rate;
      _result = amount * target;
      _status = ConverterStatus.success;
      notifyListeners();
    } catch (e) {
      _status = ConverterStatus.error;
      _error = _humanize(e);
      _result = null;
      notifyListeners();
    }
  }

  void _setError(String message) {
    _status = ConverterStatus.error;
    _error = message;
    _result = null;
    notifyListeners();
  }

  String _humanize(Object e) {
    if (e is ApiException) return e.message;
    if (e is FormatException) return 'Некорректный ответ сервера';
    return 'Не удалось загрузить курс. Проверьте подключение.';
  }
}