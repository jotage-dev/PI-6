import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_loja__flutter/core/services/store_product_service.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_auth_provider.dart';
import 'package:ecommerce_loja__flutter/features/auth/screens/store_login_screen.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_cart_provider.dart';
import 'package:ecommerce_loja__flutter/features/cart/screens/cart_screen.dart';
import 'package:ecommerce_loja__flutter/features/orders/screens/my_orders_screen.dart';
// 1. IMPORTANTE: Importar a tela de Detalhes
import 'package:ecommerce_loja__flutter/features/products/screens/product_details_screen.dart';

class ProductCatalogScreen extends StatefulWidget {
  const ProductCatalogScreen({super.key});

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  final StoreProductService _service = StoreProductService();

  List<dynamic> _allProducts = [];
  List<dynamic> _filteredProducts = [];
  bool _isLoading = true;
  String _errorMessage = '';

  final TextEditingController _searchController = TextEditingController();
  String _selectedPriceFilter = 'todos';

  @override
  void initState() {
    super.initState();
    _loadProducts();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<StoreAuthProvider>(context, listen: false);
      if (auth.isAuthenticated && auth.token != null) {
        Provider.of<StoreCartProvider>(context, listen: false)
            .fetchCart(auth.token!);
      }
    });
  }

  Future<void> _loadProducts() async {
    try {
      final products = await _service.getAllProducts();
      setState(() {
        _allProducts = products;
        _filteredProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _runFilter() {
    List<dynamic> results = [];
    String keyword = _searchController.text.toLowerCase();

    if (keyword.isEmpty) {
      results = _allProducts;
    } else {
      results = _allProducts
          .where((product) =>
              product['name'].toString().toLowerCase().contains(keyword))
          .toList();
    }

    if (_selectedPriceFilter != 'todos') {
      results = results.where((product) {
        final price = double.parse(product['price'].toString());
        switch (_selectedPriceFilter) {
          case 'ate100':
            return price <= 100.0;
          case '100a500':
            return price > 100.0 && price <= 500.0;
          case 'mais500':
            return price > 500.0;
          default:
            return true;
        }
      }).toList();
    }

    setState(() {
      _filteredProducts = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JMR STORE'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          // Filtro de Preço
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrar por Preço',
            onSelected: (value) {
              setState(() {
                _selectedPriceFilter = value;
              });
              _runFilter();
            },
            itemBuilder: (BuildContext context) => [
              CheckedPopupMenuItem(
                checked: _selectedPriceFilter == 'todos',
                value: 'todos',
                child: const Text('Todos os preços'),
              ),
              CheckedPopupMenuItem(
                checked: _selectedPriceFilter == 'ate100',
                value: 'ate100',
                child: const Text('Até R\$ 100,00'),
              ),
              CheckedPopupMenuItem(
                checked: _selectedPriceFilter == '100a500',
                value: '100a500',
                child: const Text('R\$ 100 - R\$ 500'),
              ),
              CheckedPopupMenuItem(
                checked: _selectedPriceFilter == 'mais500',
                value: 'mais500',
                child: const Text('Acima de R\$ 500'),
              ),
            ],
          ),

          // Carrinho
          Consumer<StoreCartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                icon: Badge(
                  label: Text(cart.itemCount.toString()),
                  isLabelVisible: cart.itemCount > 0,
                  child: const Icon(Icons.shopping_cart),
                ),
                onPressed: () {
                  final auth =
                      Provider.of<StoreAuthProvider>(context, listen: false);
                  if (auth.isAuthenticated) {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const CartScreen()));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Faça login para ver o carrinho.')));
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const StoreLoginScreen()));
                  }
                },
              );
            },
          ),

          // Perfil / Menu
          Consumer<StoreAuthProvider>(
            builder: (context, auth, child) {
              if (auth.isAuthenticated) {
                return PopupMenuButton<String>(
                  icon: const Icon(Icons.account_circle),
                  tooltip: 'Menu de ${auth.user?.name}',
                  onSelected: (value) {
                    if (value == 'orders') {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MyOrdersScreen()));
                    } else if (value == 'logout') {
                      auth.logout();
                      Provider.of<StoreCartProvider>(context, listen: false)
                          .clearLocalCart();
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Você saiu da conta.')));
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem<String>(
                        value: 'orders',
                        child: Row(children: [
                          Icon(Icons.list_alt, color: Colors.indigo),
                          SizedBox(width: 10),
                          Text('Meus Pedidos')
                        ])),
                    const PopupMenuItem<String>(
                        value: 'logout',
                        child: Row(children: [
                          Icon(Icons.exit_to_app, color: Colors.red),
                          SizedBox(width: 10),
                          Text('Sair')
                        ])),
                  ],
                );
              } else {
                return IconButton(
                  icon: const Icon(Icons.person),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const StoreLoginScreen())),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de Pesquisa
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _runFilter(),
              decoration: InputDecoration(
                labelText: 'Buscar produtos...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _runFilter();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),

          // Grid
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                    ? Center(child: Text('Erro: $_errorMessage'))
                    : _filteredProducts.isEmpty
                        ? const Center(
                            child: Text('Nenhum produto encontrado.'))
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 300,
                              childAspectRatio: 0.70,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: _filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = _filteredProducts[index];
                              final price =
                                  double.parse(product['price'].toString());
                              final formattedPrice = NumberFormat.currency(
                                      locale: 'pt_BR', symbol: 'R\$')
                                  .format(price);

                              String? backendImage = product['imageUrl'];
                              final imageUrl = (backendImage != null &&
                                      backendImage.isNotEmpty)
                                  ? backendImage
                                  : 'https://picsum.photos/seed/${product['id']}/300/300';

                              // --- 2. ATUALIZAÇÃO: GestureDetector para abrir detalhes ---
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailsScreen(
                                          product: product),
                                    ),
                                  );
                                },
                                child: Card(
                                  elevation: 4,
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Hero(
                                          // --- 3. ATUALIZAÇÃO: Animação Hero ---
                                          tag: product['id'],
                                          child: SizedBox(
                                            width: double.infinity,
                                            child: Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              loadingBuilder: (context, child,
                                                  loadingProgress) {
                                                if (loadingProgress == null)
                                                  return child;
                                                return const Center(
                                                    child:
                                                        CircularProgressIndicator(
                                                            strokeWidth: 2));
                                              },
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                return Container(
                                                  color: Colors.grey[200],
                                                  child: const Icon(
                                                      Icons.broken_image,
                                                      color: Colors.grey),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product['name'],
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              formattedPrice,
                                              style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.indigo),
                                            ),
                                            const SizedBox(height: 12),
                                            SizedBox(
                                              width: double.infinity,
                                              child:
                                                  Consumer<StoreCartProvider>(
                                                builder:
                                                    (context, cart, child) {
                                                  return ElevatedButton.icon(
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      backgroundColor:
                                                          Colors.indigo,
                                                      foregroundColor:
                                                          Colors.white,
                                                    ),
                                                    icon: cart.isLoading
                                                        ? const SizedBox(
                                                            width: 16,
                                                            height: 16,
                                                            child:
                                                                CircularProgressIndicator(
                                                                    color: Colors
                                                                        .white,
                                                                    strokeWidth:
                                                                        2))
                                                        : const Icon(
                                                            Icons
                                                                .add_shopping_cart,
                                                            size: 18),
                                                    label:
                                                        const Text('Comprar'),
                                                    onPressed: () async {
                                                      final auth = Provider.of<
                                                              StoreAuthProvider>(
                                                          context,
                                                          listen: false);
                                                      if (!auth
                                                              .isAuthenticated ||
                                                          auth.token == null) {
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(const SnackBar(
                                                                content: Text(
                                                                    'Faça login para comprar!'),
                                                                backgroundColor:
                                                                    Colors
                                                                        .orange));
                                                        Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                                builder: (_) =>
                                                                    const StoreLoginScreen()));
                                                        return;
                                                      }
                                                      try {
                                                        await cart.addToCart(
                                                            auth.token!,
                                                            product['id'],
                                                            1);
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(SnackBar(
                                                                  content: Text(
                                                                      '${product['name']} adicionado!'),
                                                                  backgroundColor:
                                                                      Colors
                                                                          .green,
                                                                  duration:
                                                                      const Duration(
                                                                          seconds:
                                                                              1)));
                                                        }
                                                      } catch (e) {
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(const SnackBar(
                                                                  content: Text(
                                                                      'Erro ao adicionar'),
                                                                  backgroundColor:
                                                                      Colors
                                                                          .red));
                                                        }
                                                      }
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
