import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PremiumProvider extends ChangeNotifier {
  bool _isPremium = false;
  DateTime? _proUntil;

  bool get isPremium => _isPremium;
  DateTime? get proUntil => _proUntil;

  Future<void> loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool('isPremium') ?? false;
    final proUntilString = prefs.getString('proUntil');
    if (proUntilString != null) {
      _proUntil = DateTime.parse(proUntilString);
      // Check expiry
      if (DateTime.now().isAfter(_proUntil!)) {
        _isPremium = false;
        await clearPremium();
      }
    }
    notifyListeners();
  }

  Future<void> setPremium({required bool value, DateTime? until}) async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = value;
    if (value && until != null) {
      _proUntil = until;
      await prefs.setBool('isPremium', true);
      await prefs.setString('proUntil', until.toIso8601String());
    } else {
      await clearPremium();
    }
    notifyListeners();
  }

  Future<void> clearPremium() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isPremium');
    await prefs.remove('proUntil');
    _isPremium = false;
    _proUntil = null;
    notifyListeners();
  }
}
