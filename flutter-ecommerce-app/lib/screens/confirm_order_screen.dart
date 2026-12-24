import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/app_providers.dart';
import 'order_success_screen.dart';

class ConfirmOrderScreen extends ConsumerWidget {
  final String method; // "Mastercard" ou "PayPal"
  final String holderName; // Nom sur la carte/compte
  final String cardNumber; // Numéro (ou identifiant)
  final String balanceText; // Solde saisi (ex: $300, 300, 300.00)

  const ConfirmOrderScreen({
    super.key,
    required this.method,
    required this.holderName,
    required this.cardNumber,
    required this.balanceText,
  });

  String _maskCard(String input) {
    // masque tout sauf les 4 derniers chiffres
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length <= 4) return '****';
    final last4 = digits.substring(digits.length - 4);
    return '**** **** **** $last4';
  }

  double _parseAmount(String s) {
    // enlève tout sauf chiffres et points
    final cleaned = s.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  Widget _methodTile(BuildContext context) {
    final isMc = method.toLowerCase().contains('master');
    final isPp = method.toLowerCase().contains('pay');

    final logo = isMc
        ? "https://upload.wikimedia.org/wikipedia/commons/thumb/2/2a/Mastercard-logo.svg/320px-Mastercard-logo.svg.png"
        : "https://upload.wikimedia.org/wikipedia/commons/thumb/b/b5/PayPal.svg/320px-PayPal.svg.png";

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: Image.network(logo, height: 26),
      title: Text(method, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        isPp ? holderName : '${_maskCard(cardNumber)}  —  $holderName',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      tileColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider); // Map<int, int>
    final productsAsync = ref.watch(productsProvider);
    final currency = NumberFormat.simpleCurrency();

    return Scaffold(
      appBar: AppBar(title: const Text('Confirmer la commande')),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (products) {
          // Construire la liste des produits du panier
          final cartProducts = products
              .where((p) => cart.containsKey(p.id))
              .toList();

          if (cartProducts.isEmpty) {
            return const Center(child: Text('Votre panier est vide.'));
          }

          // Calcul des totaux
          double subTotal = 0;
          for (final p in cartProducts) {
            subTotal += p.price * (cart[p.id] ?? 0);
          }
          const double shipping = 0; // tu peux mettre 4.99 par exemple
          final double total = subTotal + shipping;

          final double balance = _parseAmount(balanceText);
          final bool hasEnough = balance >= total;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Section articles
                    const Text(
                      'Articles',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...cartProducts.map((p) {
                      final qty = cart[p.id] ?? 0;
                      final lineTotal = p.price * qty;
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Image.network(
                            p.image,
                            width: 48,
                            height: 48,
                            fit: BoxFit.contain,
                          ),
                          title: Text(
                            p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${currency.format(p.price)}  ×  $qty',
                          ),
                          trailing: Text(
                            currency.format(lineTotal),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    }).toList(),

                    const SizedBox(height: 16),

                    // Méthode de paiement sélectionnée
                    const Text(
                      'Paiement',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _methodTile(context),

                    const SizedBox(height: 16),

                    // Récap des totaux
                    const Text(
                      'Résumé',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _rowLine('Sous-total', currency.format(subTotal)),
                    _rowLine(
                      'Livraison',
                      shipping == 0 ? 'Gratuite' : currency.format(shipping),
                    ),
                    const Divider(),
                    _rowLine(
                      'Total',
                      currency.format(total),
                      isBold: true,
                      fontSize: 20,
                    ),

                    const SizedBox(height: 8),
                    // Info solde (si saisi)
                    if (balanceText.trim().isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Solde saisi'),
                          Text(
                            currency.format(balance),
                            style: TextStyle(
                              color: hasEnough ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    if (!hasEnough && balanceText.trim().isNotEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'Solde insuffisant pour valider la commande.',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),

              // Bouton Valider
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle_outline),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: (!hasEnough && balanceText.trim().isNotEmpty)
                          ? null
                          : () {
                              // 1) Optionnel : dernière validation
                              if (cartProducts.isEmpty) return;

                              // 2) Aller vers écran de succès et vider le panier là-bas
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const OrderSuccessScreen(),
                                ),
                              );
                            },
                      label: const Text('Valider la commande'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _rowLine(
    String left,
    String right, {
    bool isBold = false,
    double fontSize = 16,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(left, style: TextStyle(fontSize: fontSize)),
          Text(
            right,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
