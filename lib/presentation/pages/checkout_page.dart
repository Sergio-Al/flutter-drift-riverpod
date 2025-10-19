import 'package:carrito_provider_sqlite/applicarion/manager_state.dart';
import 'package:carrito_provider_sqlite/models/modelo_item.dart';
import 'package:carrito_provider_sqlite/presentation/pages/paypal_payment_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  int _currentStep = 0;
  String _selectedPaymentMethod = 'credit_card';
  String _selectedShipping = 'standard';

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(filteredItemsProvider.select(
      (items) => items.where((item) => item.inCart).toList(),
    ));

    final subtotal = cartItems.fold<double>(
      0,
      (sum, item) => sum + (item.id! * 10.99),
    );
    final shipping = _selectedShipping == 'standard' ? 5.99 : 12.99;
    final tax = subtotal * 0.16; // 16% IVA
    final total = subtotal + shipping + tax;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Finalizar Compra',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress Indicator
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStepIndicator(0, 'Carrito', Icons.shopping_cart),
                _buildStepLine(0),
                _buildStepIndicator(1, 'Envío', Icons.local_shipping),
                _buildStepLine(1),
                _buildStepIndicator(2, 'Pago', Icons.payment),
                _buildStepLine(2),
                _buildStepIndicator(3, 'Confirmar', Icons.check_circle),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cart Summary
                  _buildSectionCard(
                    title: 'Resumen del Pedido',
                    icon: Icons.shopping_bag_outlined,
                    child: Column(
                      children: [
                        ...cartItems.map((item) => _buildCartItem(item)),
                        if (cartItems.isEmpty)
                          Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No hay productos en el carrito',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Shipping Information
                  _buildSectionCard(
                    title: 'Información de Envío',
                    icon: Icons.location_on_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField(
                          label: 'Nombre Completo',
                          icon: Icons.person_outline,
                          hint: 'Juan Pérez',
                        ),
                        SizedBox(height: 12),
                        _buildTextField(
                          label: 'Dirección',
                          icon: Icons.home_outlined,
                          hint: 'Calle Principal #123',
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                label: 'Ciudad',
                                icon: Icons.location_city,
                                hint: 'CDMX',
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                label: 'Código Postal',
                                icon: Icons.pin_drop_outlined,
                                hint: '01000',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        _buildTextField(
                          label: 'Teléfono',
                          icon: Icons.phone_outlined,
                          hint: '55 1234 5678',
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Shipping Method
                  _buildSectionCard(
                    title: 'Método de Envío',
                    icon: Icons.local_shipping_outlined,
                    child: Column(
                      children: [
                        _buildShippingOption(
                          'standard',
                          'Envío Estándar',
                          '5-7 días hábiles',
                          5.99,
                        ),
                        SizedBox(height: 8),
                        _buildShippingOption(
                          'express',
                          'Envío Express',
                          '2-3 días hábiles',
                          12.99,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Payment Method
                  _buildSectionCard(
                    title: 'Método de Pago',
                    icon: Icons.payment_outlined,
                    child: Column(
                      children: [
                        _buildPaymentOption(
                          'credit_card',
                          'Tarjeta de Crédito/Débito',
                          Icons.credit_card,
                        ),
                        SizedBox(height: 8),
                        _buildPaymentOption(
                          'paypal',
                          'PayPal',
                          Icons.account_balance_wallet,
                        ),
                        SizedBox(height: 8),
                        _buildPaymentOption(
                          'cash',
                          'Pago en Efectivo',
                          Icons.money,
                        ),
                        
                        if (_selectedPaymentMethod == 'credit_card') ...[
                          SizedBox(height: 16),
                          _buildTextField(
                            label: 'Número de Tarjeta',
                            icon: Icons.credit_card,
                            hint: '**** **** **** 1234',
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  label: 'Vencimiento',
                                  icon: Icons.calendar_today,
                                  hint: 'MM/AA',
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _buildTextField(
                                  label: 'CVV',
                                  icon: Icons.lock_outline,
                                  hint: '123',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: 100), // Space for bottom summary
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom Summary
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        padding: EdgeInsets.all(16),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPriceLine('Subtotal', subtotal),
              SizedBox(height: 8),
              _buildPriceLine('Envío', shipping),
              SizedBox(height: 8),
              _buildPriceLine('IVA (16%)', tax),
              Divider(height: 24),
              _buildPriceLine('Total', total, isTotal: true),
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: cartItems.isEmpty ? null : () {
                    _processPayment(context, total);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Confirmar Pedido',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label, IconData icon) {
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;

    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isActive ? Colors.deepOrange : Colors.grey.shade300,
            shape: BoxShape.circle,
            border: Border.all(
              color: isCurrent ? Colors.deepOrange.shade700 : Colors.transparent,
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            color: isActive ? Colors.white : Colors.grey.shade600,
            size: 20,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isActive ? Colors.deepOrange : Colors.grey.shade600,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int step) {
    final isActive = _currentStep > step;
    return Container(
      width: 30,
      height: 2,
      margin: EdgeInsets.only(bottom: 20),
      color: isActive ? Colors.deepOrange : Colors.grey.shade300,
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.deepOrange, size: 24),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(ModeloItem item) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.primaries[item.id! % Colors.primaries.length].shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              color: Colors.primaries[item.id! % Colors.primaries.length].shade300,
              size: 30,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name ?? '',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Cantidad: 1',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$${(item.id! * 10.99).toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.deepOrange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    required String hint,
  }) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.deepOrange),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.deepOrange, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildShippingOption(
    String value,
    String title,
    String subtitle,
    double price,
  ) {
    final isSelected = _selectedShipping == value;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedShipping = value;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepOrange.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.deepOrange : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? Colors.deepOrange : Colors.grey.shade400,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '\$${price.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.deepOrange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String value, String title, IconData icon) {
    final isSelected = _selectedPaymentMethod == value;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepOrange.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.deepOrange : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? Colors.deepOrange : Colors.grey.shade400,
            ),
            SizedBox(width: 12),
            Icon(icon, color: Colors.deepOrange),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceLine(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.black87 : Colors.grey.shade700,
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal ? Colors.deepOrange : Colors.black87,
          ),
        ),
      ],
    );
  }

  Future<void> _processPayment(BuildContext context, double total) async {
    if (_selectedPaymentMethod == 'paypal') {
      // Navigate to PayPal payment page
      final result = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
          builder: (context) => PayPalPaymentPage(amount: total),
        ),
      );
      
      // If payment was successful, show confirmation
      if (result != null && result['success'] == true && context.mounted) {
        _showOrderConfirmationDialog(
          context,
          total,
          transactionId: result['transactionId'],
        );
      }
    } else {
      // For other payment methods, show confirmation directly
      _showOrderConfirmationDialog(context, total);
    }
  }

  void _showOrderConfirmationDialog(
    BuildContext context,
    double total, {
    String? transactionId,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60,
                ),
              ),
              SizedBox(height: 24),
              Text(
                '¡Pedido Confirmado!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              Text(
                'Tu pedido ha sido procesado exitosamente',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Total: \$${total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              ),
              if (transactionId != null) ...[
                SizedBox(height: 8),
                Text(
                  'ID de transacción: $transactionId',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Continuar Comprando',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
