import 'package:carrito_provider_sqlite/applicarion/container_state.dart';
import 'package:carrito_provider_sqlite/applicarion/provider_consultas.dart';
import 'package:carrito_provider_sqlite/models/modelo_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ManagerStateNotifier extends StateNotifier<ContainerState> {
  final Ref ref;

  ManagerStateNotifier(this.ref)
    : super(
        ContainerState(
          listaItem: [],
          inputItem: ModeloItem(id: -1, name: '', inCart: false),
        ),
      ) {
    // Listen to database changes
    _listenToItems();
  }

  void _listenToItems() {
    ref.listen<AsyncValue<List<ModeloItem>>>(itemsStreamProvider, (
      previous,
      next,
    ) {
      next.whenData((items) {
        state = state.copyWith(items, null);
      });
    });
  }

  Future<bool> addOrUpdateWith(ModeloItem item) async {
    print('Adding or updating item: ${item.id}, ${item.name}');
    if (item.name!.trim().isEmpty) return false;

    try {
      // Check if it's a new item (id == -1) or an existing item
      final existingItems = state.listaItem
          .where((i) => i.id == item.id)
          .toList();

      if (existingItems.isEmpty || item.id == -1) {
        // New item
        await ref
            .read(modeloItemControllerProvider.notifier)
            .guardar(item.name!);
      } else {
        // Update existing item
        await ref
            .read(modeloItemControllerProvider.notifier)
            .modificarNombre(item.id!, item.name!);
      }
      return true;
    } catch (e) {
      print('Error in addOrUpdateWith: $e');
      return false;
    }
  }

  // Other methods remain similar but use the controller
  Future<bool> removeItemById(int id) async {
    try {
      await ref.read(modeloItemControllerProvider.notifier).eliminar(id);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleSelectedById(int? id) async {
    if (id == null) return false;
    try {
      await ref.read(modeloItemControllerProvider.notifier).toggleInCart(id);
      return true;
    } catch (e) {
      return false;
    }
  }

  void clearInput() {
    state = state.copyWith(null, ModeloItem(id: -1, name: '', inCart: false));
  }
}

final managerProvider =
    StateNotifierProvider<ManagerStateNotifier, ContainerState>(
      (ref) => ManagerStateNotifier(ref),
    );

var menuItems = ['En el carrito', 'Por comprar', 'Completa'];

final menuProvider = StateProvider<String>((ref) => menuItems[0]);

// Helper provider that filters based on the selected menu option
final filteredItemsProvider = Provider<List<ModeloItem>>((ref) {
  final menu = ref.watch(menuProvider);
  final itemsAsync = ref.watch(itemsStreamProvider);

  return itemsAsync.when(
    data: (items) {
      switch (menu) {
        case 'Por comprar':
          return items.where((item) => !item.inCart).toList();
        case 'En el carrito':
          return items.where((item) => item.inCart).toList();
        default:
          return items;
      }
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Keep this for backward compatibility if needed
final fiteredCartListProvider = Provider<List<ModeloItem>>((ref) {
  return ref.watch(filteredItemsProvider);
});
