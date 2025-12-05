import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_auth_provider.dart';
// 1. Importar o novo provider
import 'package:ecommerce_loja__flutter/core/providers/store_cart_provider.dart';
import 'package:ecommerce_loja__flutter/features/products/screens/product_catalog_screen.dart';

void main() {
  runApp(const MinhaLojinhaApp());
}

class MinhaLojinhaApp extends StatelessWidget {
  const MinhaLojinhaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => StoreAuthProvider()),
        // 2. Adicionar o StoreCartProvider
        ChangeNotifierProvider(create: (context) => StoreCartProvider()),
      ],
      child: MaterialApp(
        title: 'JMR STORE',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const ProductCatalogScreen(),
      ),
    );
  }
}
