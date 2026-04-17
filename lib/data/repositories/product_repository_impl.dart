import '../../core/errors/failure.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../datasources/product_cache_datasource.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource remoteDatasource;
  final ProductCacheDatasource cacheDatasource;

  ProductRepositoryImpl(this.remoteDatasource, this.cacheDatasource);

  @override
  Future<List<Product>> getProducts() async {
    try {
      final models = await remoteDatasource.getProducts();
      cacheDatasource.save(models);
      return models.map((model) => model.toEntity()).toList();
    } catch (e) {
      final cachedModels = cacheDatasource.get();
      if (cachedModels != null) {
        return cachedModels.map((model) => model.toEntity()).toList();
      }
      throw Failure('Não foi possível carregar os produtos. Verifique sua conexão.');
    }
  }

  @override
  Future<Product> getProductById(int id) async {
    try {
      final allProducts = await getProducts();
      final product = allProducts.firstWhere(
        (p) => p.id == id,
        orElse: () => throw Failure('Produto não encontrado'),
      );
      return product;
    } catch (e) {
      throw Failure('Erro ao buscar produto: ${e.toString()}');
    }
  }
}