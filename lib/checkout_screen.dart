// screens/cart/checkout_screen.dart
// Demonstrates: Form validation, multi-step UI, async order placement, Stepper widget

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/auth_provider.dart';
import 'models/order.dart';
import 'utils/app_theme.dart';
import 'screens/orders/order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _currentStep = 0;
  final _addressFormKey = GlobalKey<FormState>();

  // Form controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalController = TextEditingController();

  String _paymentMethod = 'Cash on Delivery';
  final List<String> _paymentMethods = [
    'Cash on Delivery',
    'Credit/Debit Card',
    'JazzCash',
    'EasyPaisa',
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill with user info if available
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameController.text = user.name;
      _phoneController.text = user.phone ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();
    final authProvider = context.read<AuthProvider>();

    final address = ShippingAddress(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      addressLine1: _addressController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      postalCode: _postalController.text.trim(),
    );

    final order = await orderProvider.placeOrder(
      items: cart.items.toList(),
      shippingAddress: address,
      subtotal: cart.subtotal,
      shippingFee: cart.shippingFee,
      total: cart.total,
      paymentMethod: _paymentMethod,
      userId: authProvider.user?.uid ?? 'demo_user',
    );

    if (!mounted) return;

    if (order != null) {
      await cart.clearCart();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(orderId: order.id),
        ),
        (route) => route.isFirst,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to place order. Please try again.'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isLoading = context.watch<OrderProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep == 0) {
            if (_addressFormKey.currentState!.validate()) {
              setState(() => _currentStep = 1);
            }
          } else if (_currentStep == 1) {
            setState(() => _currentStep = 2);
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep--);
        },
        controlsBuilder: (context, details) {
          if (_currentStep == 2) {
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _placeOrder,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          'Place Order • \$${cart.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            );
          }
          return Row(
            children: [
              ElevatedButton(
                onPressed: details.onStepContinue,
                child: const Text('Continue'),
              ),
              if (_currentStep > 0) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: details.onStepCancel,
                  child: const Text('Back'),
                ),
              ],
            ],
          );
        },
        steps: [
          // Step 1: Shipping Address
          Step(
            title: const Text('Shipping Address',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            content: Form(
              key: _addressFormKey,
              child: Column(
                children: [
                  _buildField(_nameController, 'Full Name', Icons.person_outline),
                  const SizedBox(height: 12),
                  _buildField(_phoneController, 'Phone Number', Icons.phone_outlined,
                      keyboardType: TextInputType.phone),
                  const SizedBox(height: 12),
                  _buildField(
                      _addressController, 'Street Address', Icons.home_outlined),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: _buildField(_cityController, 'City', Icons.location_city)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _buildField(_stateController, 'Province', Icons.map_outlined)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildField(_postalController, 'Postal Code', Icons.pin_drop_outlined,
                      keyboardType: TextInputType.number),
                ],
              ),
            ),
          ),

          // Step 2: Payment Method
          Step(
            title: const Text('Payment Method',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            content: Column(
              children: _paymentMethods.map((method) {
                return RadioListTile<String>(
                  title: Text(method,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14)),
                  value: method,
                  groupValue: _paymentMethod,
                  activeColor: AppTheme.accentColor,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                  contentPadding: EdgeInsets.zero,
                );
              }).toList(),
            ),
          ),

          // Step 3: Review Order
          Step(
            title: const Text('Review Order',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            isActive: _currentStep >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Items summary
                ...cart.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              item.product.imageUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.product.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontFamily: 'Poppins', fontSize: 13),
                            ),
                          ),
                          Text('x${item.quantity}',
                              style: const TextStyle(
                                  color: AppTheme.textSecondary, fontFamily: 'Poppins')),
                          const SizedBox(width: 8),
                          Text(
                            '\$${item.totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    )),

                const Divider(height: 20),

                _reviewRow('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
                _reviewRow(
                  'Shipping',
                  cart.shippingFee == 0 ? 'FREE' : '\$${cart.shippingFee.toStringAsFixed(2)}',
                ),
                _reviewRow('Payment', _paymentMethod),
                const Divider(height: 16),
                _reviewRow(
                  'Total',
                  '\$${cart.total.toStringAsFixed(2)}',
                  isBold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontFamily: 'Poppins',
                color: isBold ? null : AppTheme.textSecondary,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
              )),
          Text(value,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold ? AppTheme.accentColor : null,
              )),
        ],
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
      validator: (v) => v == null || v.trim().isEmpty ? '$label is required' : null,
    );
  }
}
