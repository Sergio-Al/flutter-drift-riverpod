import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class PayPalPaymentPage extends StatefulWidget {
  final double amount;
  
  const PayPalPaymentPage({
    super.key,
    required this.amount,
  });

  @override
  State<PayPalPaymentPage> createState() => _PayPalPaymentPageState();
}

class _PayPalPaymentPageState extends State<PayPalPaymentPage> {
  bool _isLoading = true;
  double _progress = 0;

  // Simulated PayPal HTML page
  String get _paypalSimulatedHTML => '''
    <!DOCTYPE html>
    <html lang="es">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>PayPal - Pago Simulado</title>
      <style>
        * {
          margin: 0;
          padding: 0;
          box-sizing: border-box;
          font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
        }
        
        body {
          background: linear-gradient(135deg, #0070ba 0%, #003087 100%);
          min-height: 100vh;
          display: flex;
          align-items: center;
          justify-content: center;
          padding: 20px;
        }
        
        .container {
          background: white;
          border-radius: 16px;
          box-shadow: 0 10px 40px rgba(0, 0, 0, 0.3);
          max-width: 500px;
          width: 100%;
          padding: 32px;
          animation: slideIn 0.4s ease-out;
        }
        
        @keyframes slideIn {
          from {
            opacity: 0;
            transform: translateY(20px);
          }
          to {
            opacity: 1;
            transform: translateY(0);
          }
        }
        
        .paypal-logo {
          text-align: center;
          margin-bottom: 32px;
        }
        
        .paypal-logo svg {
          width: 120px;
          height: auto;
        }
        
        .payment-info {
          background: #f5f7fa;
          border-radius: 12px;
          padding: 20px;
          margin-bottom: 24px;
        }
        
        .payment-label {
          color: #6c7a89;
          font-size: 14px;
          margin-bottom: 8px;
        }
        
        .payment-amount {
          color: #0070ba;
          font-size: 36px;
          font-weight: bold;
          margin-bottom: 8px;
        }
        
        .payment-description {
          color: #6c7a89;
          font-size: 14px;
        }
        
        .form-group {
          margin-bottom: 20px;
        }
        
        .form-label {
          display: block;
          color: #2c3e50;
          font-size: 14px;
          font-weight: 600;
          margin-bottom: 8px;
        }
        
        .form-input {
          width: 100%;
          padding: 12px 16px;
          border: 2px solid #e1e8ed;
          border-radius: 8px;
          font-size: 16px;
          transition: all 0.3s ease;
        }
        
        .form-input:focus {
          outline: none;
          border-color: #0070ba;
          box-shadow: 0 0 0 3px rgba(0, 112, 186, 0.1);
        }
        
        .btn-primary {
          width: 100%;
          background: #0070ba;
          color: white;
          padding: 16px;
          border: none;
          border-radius: 8px;
          font-size: 18px;
          font-weight: bold;
          cursor: pointer;
          transition: all 0.3s ease;
          margin-top: 24px;
        }
        
        .btn-primary:hover {
          background: #005ea6;
          transform: translateY(-2px);
          box-shadow: 0 4px 12px rgba(0, 112, 186, 0.3);
        }
        
        .btn-primary:active {
          transform: translateY(0);
        }
        
        .btn-cancel {
          width: 100%;
          background: transparent;
          color: #6c7a89;
          padding: 12px;
          border: 2px solid #e1e8ed;
          border-radius: 8px;
          font-size: 16px;
          font-weight: 600;
          cursor: pointer;
          transition: all 0.3s ease;
          margin-top: 12px;
        }
        
        .btn-cancel:hover {
          border-color: #cbd5e0;
          background: #f5f7fa;
        }
        
        .security-badge {
          text-align: center;
          margin-top: 24px;
          padding-top: 24px;
          border-top: 1px solid #e1e8ed;
        }
        
        .security-badge svg {
          width: 20px;
          height: 20px;
          vertical-align: middle;
          margin-right: 8px;
          fill: #34a853;
        }
        
        .security-text {
          color: #6c7a89;
          font-size: 12px;
        }
        
        .processing-overlay {
          display: none;
          position: fixed;
          top: 0;
          left: 0;
          width: 100%;
          height: 100%;
          background: rgba(0, 0, 0, 0.8);
          align-items: center;
          justify-content: center;
          z-index: 1000;
        }
        
        .processing-overlay.active {
          display: flex;
        }
        
        .processing-content {
          background: white;
          border-radius: 16px;
          padding: 40px;
          text-align: center;
          animation: slideIn 0.3s ease-out;
        }
        
        .spinner {
          width: 50px;
          height: 50px;
          border: 4px solid #e1e8ed;
          border-top-color: #0070ba;
          border-radius: 50%;
          animation: spin 1s linear infinite;
          margin: 0 auto 20px;
        }
        
        @keyframes spin {
          to { transform: rotate(360deg); }
        }
        
        .processing-text {
          color: #2c3e50;
          font-size: 18px;
          font-weight: 600;
        }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="paypal-logo">
          <svg viewBox="0 0 100 32" xmlns="http://www.w3.org/2000/svg">
            <path fill="#003087" d="M12.237 2.486A8.183 8.183 0 0 1 18.3 0h7.734c5.164 0 8.117 2.487 8.117 6.832 0 5.225-3.663 9.068-9.286 9.068h-3.028l-.897 5.438a.889.889 0 0 1-.877.725h-4.2a.515.515 0 0 1-.508-.598l2.954-17.902a1.01 1.01 0 0 1 .934-.877zM17.935 6.5l-.972 5.893h2.697c2.21 0 3.745-1.08 3.745-3.03 0-1.424-.996-2.863-3.258-2.863h-2.212z"/>
            <path fill="#0070ba" d="M35.118 2.486A8.183 8.183 0 0 1 41.18 0h7.735c5.163 0 8.117 2.487 8.117 6.832 0 5.225-3.664 9.068-9.287 9.068h-3.027l-.898 5.438a.889.889 0 0 1-.877.725h-4.2a.515.515 0 0 1-.507-.598l2.954-17.902a1.01 1.01 0 0 1 .934-.877zM40.817 6.5l-.973 5.893h2.698c2.21 0 3.745-1.08 3.745-3.03 0-1.424-.997-2.863-3.259-2.863h-2.211z"/>
            <path fill="#003087" d="M64.325 8.588c-1.398 0-2.307.656-2.307 1.632 0 .832.657 1.248 2.04 1.832l.632.267c3.372 1.424 4.676 2.767 4.676 5.163 0 3.81-3.133 6.081-8.378 6.081-2.392 0-4.723-.495-6.494-1.382a.518.518 0 0 1-.267-.656l.963-3.288a.888.888 0 0 1 1.216-.51c1.605.793 3.288 1.248 5.08 1.248 1.812 0 2.897-.642 2.897-1.77 0-.908-.656-1.438-2.197-2.082l-.632-.267c-3.11-1.316-4.427-2.767-4.427-5.152 0-3.518 3.038-5.924 7.637-5.924 2.224 0 4.124.415 5.491 1.012a.514.514 0 0 1 .305.656l-.963 3.178a.889.889 0 0 1-1.163.494c-1.248-.522-2.808-.908-4.11-.908z"/>
          </svg>
        </div>
        
        <div class="payment-info">
          <div class="payment-label">Monto a pagar</div>
          <div class="payment-amount">\$${widget.amount.toStringAsFixed(2)}</div>
          <div class="payment-description">Mi Tienda - Compra en línea</div>
        </div>
        
        <form id="paymentForm">
          <div class="form-group">
            <label class="form-label" for="email">Correo electrónico</label>
            <input 
              type="email" 
              id="email" 
              class="form-input" 
              placeholder="correo@ejemplo.com"
              required
            />
          </div>
          
          <div class="form-group">
            <label class="form-label" for="password">Contraseña</label>
            <input 
              type="password" 
              id="password" 
              class="form-input" 
              placeholder="••••••••"
              required
            />
          </div>
          
          <button type="submit" class="btn-primary">
            Pagar Ahora
          </button>
          
          <button type="button" class="btn-cancel" onclick="cancelPayment()">
            Cancelar
          </button>
        </form>
        
        <div class="security-badge">
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
            <path d="M12 1L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-4zm-2 16l-4-4 1.41-1.41L10 14.17l6.59-6.59L18 9l-8 8z"/>
          </svg>
          <span class="security-text">Pago seguro y encriptado</span>
        </div>
      </div>
      
      <div class="processing-overlay" id="processingOverlay">
        <div class="processing-content">
          <div class="spinner"></div>
          <div class="processing-text">Procesando pago...</div>
        </div>
      </div>
      
      <script>
        document.getElementById('paymentForm').addEventListener('submit', function(e) {
          e.preventDefault();
          
          const email = document.getElementById('email').value;
          const password = document.getElementById('password').value;
          
          if (!email || !password) {
            alert('Por favor complete todos los campos');
            return;
          }
          
          // Show processing overlay
          document.getElementById('processingOverlay').classList.add('active');
          
          // Simulate payment processing (2 seconds)
          setTimeout(function() {
            // Send success message to Flutter app
            window.flutter_inappwebview.callHandler('paymentSuccess', {
              amount: ${widget.amount},
              email: email,
              transactionId: 'PP-' + Date.now(),
              // Apply 13% discount
              discountAppliedAmount: ${widget.amount - (widget.amount * 0.13)},
              status: 'completed'
            });
          }, 2000);
        });
        
        function cancelPayment() {
          if (confirm('¿Estás seguro de cancelar el pago?')) {
            window.flutter_inappwebview.callHandler('paymentCancelled', {
              reason: 'user_cancelled'
            });
          }
        }
      </script>
    </body>
    </html>
  ''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.black87),
          onPressed: () {
            _showCancelDialog(context);
          },
        ),
        title: Text(
          'PayPal',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        bottom: _isLoading
            ? PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0070BA)),
                ),
              )
            : null,
      ),
      body: SafeArea(
        child: InAppWebView(
          initialData: InAppWebViewInitialData(
            data: _paypalSimulatedHTML,
            baseUrl: WebUri("https://www.paypal.com"),
          ),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            useShouldOverrideUrlLoading: true,
            useOnLoadResource: true,
            javaScriptCanOpenWindowsAutomatically: true,
            supportZoom: false,
          ),
          onWebViewCreated: (controller) {
            // Register handlers for messages from JavaScript
            controller.addJavaScriptHandler(
              handlerName: 'paymentSuccess',
              callback: (args) {
                final data = args[0] as Map<String, dynamic>;
                _handlePaymentSuccess(data);
              },
            );
            
            controller.addJavaScriptHandler(
              handlerName: 'paymentCancelled',
              callback: (args) {
                _handlePaymentCancelled();
              },
            );
          },
          onLoadStart: (controller, url) {
            setState(() {
              _isLoading = true;
              _progress = 0;
            });
          },
          onProgressChanged: (controller, progress) {
            setState(() {
              _progress = progress / 100;
            });
          },
          onLoadStop: (controller, url) {
            setState(() {
              _isLoading = false;
            });
          },
          onReceivedError: (controller, request, error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.white),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text('Error: ${error.description}'),
                    ),
                  ],
                ),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ),
    );
  }

  void _handlePaymentSuccess(Map<String, dynamic> data) {
    // Close the webview
    Navigator.pop(context);
    
    // Show success snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle, color: Colors.white, size: 24),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '¡Pago exitoso!',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Monto: \$${data['amount'].toStringAsFixed(2)}\nID: ${data['transactionId']}',
                    style: TextStyle(fontSize: 12),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Monto con descuento aplicado: \$${data['discountAppliedAmount'].toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 4),
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
    
    // Return success to checkout page
    Navigator.pop(context, {
      'success': true,
      'transactionId': data['transactionId'],
      'amount': data['amount'],
    });
  }

  void _handlePaymentCancelled() {
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.cancel_outlined, color: Colors.white),
            SizedBox(width: 12),
            Text('Pago cancelado'),
          ],
        ),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text('Cancelar pago'),
        content: Text('¿Estás seguro de que deseas cancelar el pago?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _handlePaymentCancelled();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: Text('Sí, cancelar'),
          ),
        ],
      ),
    );
  }
}
