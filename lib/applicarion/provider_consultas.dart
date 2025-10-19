import 'package:carrito_provider_sqlite/db/app_database.dart';
import 'package:carrito_provider_sqlite/models/modelo_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provee la DB (ajústalo si ya lo tienes en otro archivo)
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

// Stream providers for reactive data
final itemsStreamProvider = StreamProvider<List<ModeloItem>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchAllItems().map(
    (productos) => productos.map(ModeloItem.fromDrift).toList(),
  );
});

final filteredItemsStreamProvider = StreamProvider.family<List<ModeloItem>, bool>((ref, inCart) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchFilteredItems(inCart).map(
    (productos) => productos.map(ModeloItem.fromDrift).toList(),
  );
});

// Controller for database operations
class ModeloItemController extends AsyncNotifier<void> {
  late final AppDatabase _db;

  @override
  Future<void> build() async {
    _db = ref.read(appDatabaseProvider);
  }

  Future<ModeloItem> guardar(String nombre) async {
    state = const AsyncLoading();
    try {
      final producto = await _db.insertItem(nombre);
      state = const AsyncData(null);
      return ModeloItem.fromDrift(producto);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<int> eliminar(int id) async {
    state = const AsyncLoading();
    try {
      final count = await _db.deleteItem(id);
      state = const AsyncData(null);
      return count;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<int> modificarNombre(int id, String nuevoNombre) async {
    state = const AsyncLoading();
    try {
      final count = await _db.updateItemName(id, nuevoNombre);
      state = const AsyncData(null);
      return count;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<int> toggleInCart(int id) async {
    state = const AsyncLoading();
    try {
      final count = await _db.toggleInCart(id);
      state = const AsyncData(null);
      return count;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final modeloItemControllerProvider = AsyncNotifierProvider<ModeloItemController, void>(
  () => ModeloItemController(),
);
