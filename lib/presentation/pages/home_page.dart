import 'package:carrito_provider_sqlite/applicarion/manager_state.dart';
import 'package:carrito_provider_sqlite/models/modelo_item.dart';
import 'package:carrito_provider_sqlite/presentation/dialogos/carga_datos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMenu = ref.watch(menuProvider);
    final carItems = ref.watch(filteredItemsProvider);

    return Scaffold(
      backgroundColor: Colors.brown.shade200,
      appBar: AppBar(
        backgroundColor: Colors.brown.shade900,
        title: Text(
          'Mercado libre Drift',
          style: TextStyle(color: Colors.brown.shade50, fontSize: 20),
        ),
        actions: [
          DropdownButton(
            value: selectedMenu,
            dropdownColor: Colors.brown.shade100,
            items: menuItems
                .map((String e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (String? value) {
              if (value != null) {
                ref.read(menuProvider.notifier).state = value;
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: carItems.isEmpty
            ? Center(
                child: Text(
                  'No hay items',
                  style: TextStyle(fontSize: 18, color: Colors.brown.shade700),
                ),
              )
            : ListView.builder(
                itemCount: carItems.length,
                itemBuilder: (context, index) {
                  final item = carItems[index];
                  return Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Card(
                      elevation: 10,
                      child: CheckboxListTile(
                        title: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.brown,
                            child: Text(
                              item.id.toString(),
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            item.name.toString(),
                            style: TextStyle(fontSize: 25),
                          ),
                        ),
                        value: item.inCart,
                        onChanged: (value) => ref
                            .read(managerProvider.notifier)
                            .toggleSelectedById(item.id),
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.brown,
        child: Text(
          '+',
          style: TextStyle(fontSize: 30, color: Colors.brown.shade50),
        ),
        onPressed: () {
          showItemDialog(context, ref);
        },
      ),
    );
  }
}
