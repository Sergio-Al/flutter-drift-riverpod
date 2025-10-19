import 'package:carrito_provider_sqlite/applicarion/manager_state.dart';

import 'package:carrito_provider_sqlite/models/modelo_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showItemDialog(
  BuildContext context,
  WidgetRef ref, {
  ModeloItem? initial, // pásalo si quieres editar
}) async {
  final idCtrl = TextEditingController(text: initial?.id.toString() ?? '');
  final nombreCtrl = TextEditingController(text: initial?.name ?? '');
  final formKey = GlobalKey<FormState>();
  final isEditing = initial != null;

  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
              children: [
                Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isEditing ? Icons.edit : Icons.add_shopping_cart,
                  color: Colors.deepOrange,
                  size: 28,
                ),
                ),
                SizedBox(width: 16),
                Expanded(
                child: Text(
                  isEditing ? 'Editar Producto' : 'Nuevo Producto',
                  style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  ),
                ),
                ),
              ],
              ),
              SizedBox(height: 24),
              TextFormField(
              controller: idCtrl,
              autofocus: !isEditing,
              enabled: !isEditing,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'ID del Producto',
                hintText: 'Ej: 123',
                prefixIcon: Icon(Icons.tag),
                border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: isEditing ? Colors.grey.shade100 : Colors.white,
              ),
              validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Ingrese un ID' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
              controller: nombreCtrl,
              autofocus: isEditing,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Nombre del Producto',
                hintText: 'Ej: Laptop Dell',
                prefixIcon: Icon(Icons.inventory_2),
                border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Ingrese un nombre' : null,
              ),
              SizedBox(height: 24),
              if (isEditing)
              Column(
                children: [
                Row(
                  children: [
                  Expanded(
                    child: TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      ),
                    ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                      final added = await ref
                        .read(managerProvider.notifier)
                        .addOrUpdateWith(
                          ModeloItem(
                          id: int.parse(idCtrl.text),
                          name: nombreCtrl.text,
                          inCart: initial?.inCart ?? false,
                          ),
                        );

                      Navigator.pop(ctx, added);
                      }
                    },
                    icon: Icon(Icons.save),
                    label: Text('Guardar'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    ),
                  ),
                  ],
                ),
                SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                    context: ctx,
                    builder: (c) => AlertDialog(
                      title: Text('Confirmar eliminación'),
                      content: Text('¿Estás seguro de eliminar este producto?'),
                      actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(c, true),
                        style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                        ),
                        child: Text('Eliminar'),
                      ),
                      ],
                    ),
                    );

                    if (confirm == true) {
                    await ref
                      .read(managerProvider.notifier)
                      .removeItemById(initial.id!);
                    Navigator.pop(ctx, true);
                    }
                  },
                  icon: Icon(Icons.delete_outline),
                  label: Text('Eliminar'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  ),
                ),
                ],
              )
              else
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Text(
                  'Cancelar',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                  ),
                  ),
                ),
                SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final added = await ref
                      .read(managerProvider.notifier)
                      .addOrUpdateWith(
                      ModeloItem(
                        id: int.parse(idCtrl.text),
                        name: nombreCtrl.text,
                        inCart: initial?.inCart ?? false,
                      ),
                      );

                    Navigator.pop(ctx, added);
                  }
                  },
                  icon: Icon(Icons.add),
                  label: Text('Agregar'),
                  style: FilledButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  ),
                ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  if (ok == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text(
              isEditing
                  ? 'Producto actualizado exitosamente'
                  : 'Producto agregado exitosamente',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
