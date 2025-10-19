import 'package:carrito_provider_sqlite/db/app_database.dart';
import 'package:drift/drift.dart';

class ModeloItem {
  final int? id;
  final String? name;
  final bool inCart;

  ModeloItem({required this.id, required this.name, required this.inCart});

  //---------

  factory ModeloItem.fromDrift(Producto producto) => ModeloItem(
    id: producto.id,
    name: producto.name,
    inCart: producto.inCart == 1,
  );

  // Convert to Drift's ProductosCompanion for inserts/updates
  ProductosCompanion toCompanion() => ProductosCompanion(
    id: id != null ? Value(id!) : const Value.absent(),
    name: Value(name!),
    inCart: Value(inCart ? 1 : 0),
  );

  ModeloItem copyWith({int? id, String? name, bool? inCart}) {
    return ModeloItem(
      id: id ?? this.id,
      name: name ?? this.name,
      inCart: inCart ?? this.inCart,
    );
  }
}
