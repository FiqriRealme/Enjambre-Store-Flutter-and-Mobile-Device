import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/web_redirect.dart' as web_redirect;

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _loadSession();
  }

  static const _guestToken = 'guest';

  String? _token;
  String _displayName = 'Guest';
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  String? get token => _token;
  String get displayName => _displayName;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  bool get isGuest => _token == _guestToken;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      final tokenFromQuery = Uri.base.queryParameters['token']?.trim();
      final usernameFromQuery = Uri.base.queryParameters['username']?.trim();

      if (tokenFromQuery != null && tokenFromQuery.isNotEmpty) {
        _token = tokenFromQuery;
        _displayName =
            (usernameFromQuery != null && usernameFromQuery.isNotEmpty)
            ? usernameFromQuery
            : 'Google User';

        await prefs.setString('auth_token', _token!);
        await prefs.setString('display_name', _displayName);
        web_redirect.clearAuthParamsFromUrl();
      } else {
        _token = prefs.getString('auth_token');
        _displayName = prefs.getString('display_name') ?? 'Guest';
      }
    } else {
      _token = prefs.getString('auth_token');
      _displayName = prefs.getString('display_name') ?? 'Guest';
    }

    if (_token == null || _token!.isEmpty) {
      _token = _guestToken;
      _displayName = 'Guest';
      await prefs.setString('auth_token', _token!);
      await prefs.setString('display_name', _displayName);
    }

    _isInitialized = true;
    notifyListeners();
  }

  String _backendBaseUrl() {
    if (kIsWeb) {
      final current = Uri.base;
      return '${current.scheme}://${current.host}:5000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }

    return 'http://localhost:5000';
  }

  Future<void> loginWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (!kIsWeb) {
        throw Exception('Google OAuth saat ini diprioritaskan untuk mode Web.');
      }

      final redirectTarget = Uri.base.replace(
        queryParameters: <String, String>{},
        fragment: '',
      );
      final loginUri = Uri.parse('${_backendBaseUrl()}/auth/google').replace(
        queryParameters: <String, String>{
          'redirect':
              '${redirectTarget.scheme}://${redirectTarget.host}:${redirectTarget.port}${redirectTarget.path}',
        },
      );

      web_redirect.redirectTo(loginUri.toString());
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> switchToGuest() async {
    final prefs = await SharedPreferences.getInstance();
    _token = _guestToken;
    _displayName = 'Guest';
    _errorMessage = null;
    await prefs.setString('auth_token', _token!);
    await prefs.setString('display_name', _displayName);
    notifyListeners();
  }

  Future<void> logout() async {
    await switchToGuest();
  }
}
