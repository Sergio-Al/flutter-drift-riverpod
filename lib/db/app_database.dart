import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@TableIndex.sql('''
  CREATE INDEX IF NOT EXISTS idx_productos_nombre ON productos(name);
''')
class Productos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  IntColumn get inCart => integer().withDefault(const Constant(1))();
}

@DriftDatabase(tables: [Productos])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
    );
  }

  // CRUD operations
  Future<List<Producto>> getAllItems({String? orderBy}) async {
    final query = select(productos);
    if (orderBy != null) {
      // You can customize ordering here
      query.orderBy([(p) => OrderingTerm.asc(p.id)]);
    }
    return query.get();
  }

  Future<List<Producto>> getFilteredItems(bool inCart) async {
    return (select(productos)..where((p) => p.inCart.equals(inCart ? 1 : 0))).get(  );
  }

  Future<Producto?> getItemById(int id) async {
    return (select(productos)..where((p) => p.id.equals(id))).getSingleOrNull();
  }

  Future<Producto> insertItem(String name) async {
    print ('Inserting item with name: $name');
    final id = await into(
      productos,
    ).insert(ProductosCompanion(name: Value(name), inCart: const Value(0)));
    return Producto(id: id, name: name, inCart: 0);
  }

  Future<int> deleteItem(int id) async {
    return (delete(productos)..where((p) => p.id.equals(id))).go();
  }

  Future<int> updateItemName(int id, String newName) async {
    return (update(productos)..where((p) => p.id.equals(id))).write(
      ProductosCompanion(name: Value(newName)),
    );
  }

  Future<int> toggleInCart(int id) async {
    final item = await getItemById(id);
    if (item == null) return 0;

    return (update(productos)..where((p) => p.id.equals(id))).write(
      ProductosCompanion(inCart: Value(item.inCart == 0 ? 1 : 0)),
    );
  }

  // Reactive streams
  Stream<List<Producto>> watchAllItems() => select(productos).watch();
  Stream<List<Producto>> watchFilteredItems(bool inCart) =>
      (select(productos)..where((p) => p.inCart.equals(inCart ? 1 : 0))).watch();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app.db'));
    return NativeDatabase.createInBackground(file);
  });
}
