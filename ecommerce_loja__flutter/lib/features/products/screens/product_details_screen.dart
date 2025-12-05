import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_auth_provider.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_cart_provider.dart';
import 'package:ecommerce_loja__flutter/features/auth/screens/store_login_screen.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // Formatação de Preço e Imagem
    final price = double.parse(product['price'].toString());
    final formattedPrice =
        NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(price);

    String? backendImage = product['imageUrl'];
    final imageUrl = (backendImage != null && backendImage.isNotEmpty)
        ? backendImage
        : 'https://picsum.photos/seed/${product['id']}/400/400';

    return Scaffold(
      appBar: AppBar(
        title: Text(product['name']),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 1. Imagem Grande (com Hero para animação bonita)
          Expanded(
            flex: 4, // Ocupa 40% da tela
            child: Hero(
              tag: product['id'], // Tag para animação
              child: Container(
                width: double.infinity,
                color: Colors.white,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain, // Mostra a imagem inteira sem cortar
                  errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.broken_image,
                      size: 100,
                      color: Colors.grey),
                ),
              ),
            ),
          ),

          // 2. Detalhes (Card branco arredondado subindo)
          Expanded(
            flex: 6, // Ocupa 60% da tela
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nome e Preço
                  Text(
                    product['name'],
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formattedPrice,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Título da Descrição
                  const Text(
                    "Descrição",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // Texto da Descrição (com Scroll se for grande)
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        product['description'] ?? 'Sem descrição detalhada.',
                        style: const TextStyle(
                            fontSize: 16, color: Colors.black87, height: 1.5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Botão Adicionar ao Carrinho (Grande)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: Consumer<StoreCartProvider>(
                      builder: (context, cart, child) {
                        return ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: cart.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.add_shopping_cart),
                          label: const Text('ADICIONAR AO CARRINHO',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          onPressed: () async {
                            final auth = Provider.of<StoreAuthProvider>(context,
                                listen: false);

                            // Lógica de adicionar ao carrinho
                            if (!auth.isAuthenticated || auth.token == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Faça login para comprar!'),
                                    backgroundColor: Colors.orange),
                              );
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const StoreLoginScreen()));
                              return;
                            }

                            try {
                              await cart.addToCart(
                                  auth.token!, product['id'], 1);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          '${product['name']} adicionado!'),
                                      backgroundColor: Colors.green),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Erro ao adicionar'),
                                      backgroundColor: Colors.red),
                                );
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
          ),
        ],
      ),
    );
  }
}
