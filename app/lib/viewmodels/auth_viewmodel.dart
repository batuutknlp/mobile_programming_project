import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthViewModel extends ChangeNotifier {
  static const String _keyLoggedIn = 'fr_is_logged_in';
  static const String _keyUsername = 'fr_username';
  static const String _keyKeepLoggedIn = 'fr_keep_logged_in';
  static const String _keyKvkkAccepted = 'fr_kvkk_accepted';
  static const String _keyMarketingAccepted = 'fr_marketing_accepted';

  bool _initialized = false;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String _username = '';
  bool _keepLoggedIn = true;
  bool _kvkkAccepted = false;
  bool _marketingAccepted = false;
  String? _errorMessage;

  bool get initialized => _initialized;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String get username => _username;
  bool get keepLoggedIn => _keepLoggedIn;
  bool get kvkkAccepted => _kvkkAccepted;
  bool get marketingAccepted => _marketingAccepted;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _keepLoggedIn = prefs.getBool(_keyKeepLoggedIn) ?? true;
      _kvkkAccepted = prefs.getBool(_keyKvkkAccepted) ?? false;
      _marketingAccepted = prefs.getBool(_keyMarketingAccepted) ?? false;
      final savedLogin = prefs.getBool(_keyLoggedIn) ?? false;
      if (_keepLoggedIn && savedLogin) {
        _isLoggedIn = true;
        _username = prefs.getString(_keyUsername) ?? '';
      }
    } catch (_) {
      // İlk açılışta veya testte varsayılan oturum durumu korunur.
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  void setKeepLoggedIn(bool value) {
    _keepLoggedIn = value;
    notifyListeners();
  }

  void setKvkkAccepted(bool value) {
    _kvkkAccepted = value;
    if (value && _errorMessage != null) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  void setMarketingAccepted(bool value) {
    _marketingAccepted = value;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    return _authenticate(
      username: username,
      password: password,
      isRegister: false,
    );
  }

  Future<bool> register({
    required String username,
    required String password,
  }) async {
    return _authenticate(
      username: username,
      password: password,
      isRegister: true,
    );
  }

  Future<bool> _authenticate({
    required String username,
    required String password,
    required bool isRegister,
  }) async {
    final cleanedName = username.trim();
    if (cleanedName.length < 3) {
      _errorMessage = 'Kullanıcı adı en az 3 karakter olmalıdır.';
      notifyListeners();
      return false;
    }
    if (password.trim().length < 4) {
      _errorMessage = 'Şifre en az 4 karakter olmalıdır.';
      notifyListeners();
      return false;
    }
    if (!_kvkkAccepted) {
      _errorMessage =
          'Devam etmek için KVKK aydınlatma metnini onaylamanız gerekir.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 180));

    _username = cleanedName;
    _isLoggedIn = true;
    _isLoading = false;
    notifyListeners();

    // Güvenlik: şifre cihazda düz metin olarak saklanmaz.
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyKeepLoggedIn, _keepLoggedIn);
      await prefs.setBool(_keyKvkkAccepted, _kvkkAccepted);
      await prefs.setBool(_keyMarketingAccepted, _marketingAccepted);
      if (_keepLoggedIn || isRegister) {
        await prefs.setString(_keyUsername, _username);
        await prefs.setBool(_keyLoggedIn, _keepLoggedIn);
      } else {
        await prefs.remove(_keyLoggedIn);
      }
    } catch (_) {}

    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _username = '';
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, false);
      await prefs.remove(_keyUsername);
    } catch (_) {}
  }
}
