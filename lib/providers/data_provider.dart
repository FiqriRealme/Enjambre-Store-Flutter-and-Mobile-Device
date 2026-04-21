import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/model.dart';
import '../services/api_service.dart';

class DataProvider extends ChangeNotifier {
  DataProvider(this._apiService) {
    _restoreLocalCollections();
  }

  final ApiService _apiService;

  List<GameModel> _items = <GameModel>[];
  List<GameModel> _cartItems = <GameModel>[];
  List<GameModel> _libraryItems = <GameModel>[];

  bool _isLoading = false;
  String? _errorMessage;

  List<GameModel> get items => _items;
  List<GameModel> get cartItems => _cartItems;
  List<GameModel> get libraryItems => _libraryItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get cartCount => _cartItems.length;

  Future<void> _restoreLocalCollections() async {
    final prefs = await SharedPreferences.getInstance();

    final cartRaw = prefs.getString('enjambre_cart');
    final libraryRaw = prefs.getString('enjambre_library');

    if (cartRaw != null && cartRaw.isNotEmpty) {
      final decoded = jsonDecode(cartRaw);
      if (decoded is List) {
        _cartItems = decoded
            .map((e) => GameModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }

    if (libraryRaw != null && libraryRaw.isNotEmpty) {
      final decoded = jsonDecode(libraryRaw);
      if (decoded is List) {
        _libraryItems = decoded
            .map((e) => GameModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }

    notifyListeners();
  }

  Future<void> _saveCollections() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'enjambre_cart',
      jsonEncode(_cartItems.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'enjambre_library',
      jsonEncode(_libraryItems.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> fetchData([String? token]) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _apiService.fetchGames(token);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _items = <GameModel>[];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool addToCart(GameModel game) {
    final exists = _cartItems.any((item) => item.id == game.id);
    if (exists) return false;

    _cartItems = [..._cartItems, game];
    _saveCollections();
    notifyListeners();
    return true;
  }

  void removeFromCartAt(int index) {
    if (index < 0 || index >= _cartItems.length) return;
    _cartItems = List<GameModel>.from(_cartItems)..removeAt(index);
    _saveCollections();
    notifyListeners();
  }

  int get cartSubtotal =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.price);

  void checkout() {
    if (_cartItems.isEmpty) return;

    _libraryItems = [..._libraryItems, ..._cartItems];
    _cartItems = <GameModel>[];
    _saveCollections();
    notifyListeners();
  }

  List<GameModel> quickLaunchItems() {
    final reversed = _libraryItems.reversed.toList();
    return reversed.take(3).toList();
  }
}
