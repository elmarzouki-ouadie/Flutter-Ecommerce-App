import 'package:flutter/material.dart';
import 'confirm_order_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _cardNumberCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();

  String _selectedMethod = "Mastercard";

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cardNumberCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(10));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Payment Method"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ----- PAYMENT METHOD DROPDOWN -----
              DropdownButtonFormField<String>(
                value: _selectedMethod,
                decoration: InputDecoration(
                  labelText: "Payment Method",
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: const BorderSide(color: Colors.black),
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: "Mastercard",
                    child: Row(
                      children: [
                        Image.network(
                          // PNG (éviter SVG distants pour Flutter Web)
                          "https://upload.wikimedia.org/wikipedia/commons/thumb/2/2a/Mastercard-logo.svg/320px-Mastercard-logo.svg.png",
                          height: 26,
                        ),
                        const SizedBox(width: 10),
                        const Text("Mastercard"),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: "PayPal",
                    child: Row(
                      children: [
                        Image.network(
                          "https://upload.wikimedia.org/wikipedia/commons/thumb/b/b5/PayPal.svg/320px-PayPal.svg.png",
                          height: 26,
                        ),
                        const SizedBox(width: 10),
                        const Text("PayPal"),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedMethod = value ?? "Mastercard");
                },
              ),

              const SizedBox(height: 16),

              // ----- CARD HOLDER NAME -----
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: "Card Holder Name",
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: const BorderSide(color: Colors.black),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return "Nom requis";
                  }
                  return null;
                },
                textInputAction: TextInputAction.next,
              ),

              const SizedBox(height: 16),

              // ----- CARD NUMBER -----
              TextFormField(
                controller: _cardNumberCtrl,
                decoration: InputDecoration(
                  labelText: _selectedMethod == "PayPal"
                      ? "Account / Card Number"
                      : "Card Number",
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: const BorderSide(color: Colors.black),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return "Numéro requis";
                  }
                  // contrôle léger (au moins 8 chars)
                  if (v.trim().replaceAll(' ', '').length < 8) {
                    return "Numéro trop court";
                  }
                  return null;
                },
                textInputAction: TextInputAction.next,
              ),

              const SizedBox(height: 16),

              // ----- BALANCE (facultatif, utilisé pour vérifier le total ensuite) -----
              TextFormField(
                controller: _balanceCtrl,
                decoration: InputDecoration(
                  labelText: "Balance",
                  hintText: "ex: 300 ou \$300",
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: const BorderSide(color: Colors.black),
                  ),
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
              ),

              const SizedBox(height: 24),

              // ----- ADD PAYMENT BUTTON -----
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    FocusScope.of(context).unfocus();

                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    // Navigation vers la confirmation de commande
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConfirmOrderScreen(
                          method: _selectedMethod,
                          holderName: _nameCtrl.text.trim(),
                          cardNumber: _cardNumberCtrl.text.trim(),
                          balanceText: _balanceCtrl.text.trim(),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Add Payment Method",
                    style: TextStyle(fontSize: 16),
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
