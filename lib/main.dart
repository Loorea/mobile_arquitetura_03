import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation/viewmodels/product_viewmodel.dart';
import 'presentation/pages/home_page.dart';
import 'data/datasources/product_remote_datasource.dart';
import 'data/datasources/product_cache_datasource.dart';
import 'data/repositories/product_repository_impl.dart';
import 'core/network/http_client.dart';
import 'presentation/pages/products_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final httpClient = HttpClient();
        final remoteDatasource = ProductRemoteDatasource(httpClient);
        final cacheDatasource = ProductCacheDatasource();
        final repository = ProductRepositoryImpl(remoteDatasource, cacheDatasource);
        final viewModel = ProductViewModel(repository);
        
        // Carrega produtos automaticamente ao iniciar
        viewModel.loadProducts();
        
        return viewModel;
      },
      child: MaterialApp(
        title: 'Produtos App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            elevation: 2,
            centerTitle: true,
          ),
        ),
        home: const HomePage(),
        routes: {
          '/home': (context) => const HomePage(),
          '/products': (context) => const ProductsPage(),
        },
      ),
    );
  }
}