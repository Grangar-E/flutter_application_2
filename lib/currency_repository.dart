import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../rate.dart';
import 'api.dart';

class CurrencyRepository {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  CurrencyRepository({
    required ApiClient apiClient,
    required SharedPreferences prefs,
  })  : _apiClient = apiClient,
        _prefs = prefs;

  static const _keyPrefix = 'last_rate_';

  Future<CurrencyRate> fetchLatest(String base) async {
    try {
      final json = await _apiClient.getLatestRates(base);
      final rate = CurrencyRate.fromJson(json);

      await _prefs.setString('$_keyPrefix$base', jsonEncode(json));

      return rate;
    } catch (e) {
      final cachedRaw = _prefs.getString('$_keyPrefix$base');

      if (cachedRaw != null) {
        try {
          final json = jsonDecode(cachedRaw) as Map<String, dynamic>;
          return CurrencyRate.fromJson(json).copyWith(isCached: true);
        } catch (_) {
        }
      }

      rethrow;
    }
  }
}