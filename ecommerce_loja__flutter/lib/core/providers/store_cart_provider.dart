import 'package:flutter/material.dart';
import 'package:ecommerce_loja__flutter/core/services/store_cart_service.dart';

class StoreCartProvider extends ChangeNotifier {
  final StoreCartService _service = StoreCartService();

  List<dynamic> _items = [];
  double _totalAmount = 0.0;
  bool _isLoading = false;

  List<dynamic> get items => _items;
  double get totalAmount => _totalAmount;
  bool get isLoading => _isLoading;

  int get itemCount =>
      _items.fold(0, (sum, item) => sum + (item['quantity'] as int));

  // Carregar carrinho
  Future<void> fetchCart(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final cartData = await _service.getCart(token);
      _items = cartData['items'] ?? [];
      _totalAmount = double.parse(cartData['totalAmount'].toString());
    } catch (e) {
      print('Erro ao carregar carrinho: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Adicionar
  Future<void> addToCart(String token, String productId, int quantity) async {
    await _service.addToCart(token, productId, quantity);
    await fetchCart(token);
  }

  // Atualizar
  Future<void> updateQuantity(
      String token, String itemId, int newQuantity) async {
    await _service.updateItemQuantity(token, itemId, newQuantity);
    await fetchCart(token);
  }

  // Remover
  Future<void> removeItem(String token, String itemId) async {
    await _service.removeItem(token, itemId);
    await fetchCart(token);
  }

  // Limpar localmente (logout)
  void clearLocalCart() {
    _items = [];
    _totalAmount = 0.0;
    notifyListeners();
  }
}
