import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/cart_controller.dart';

enum PaymentMethod { cash, card, paypal }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _method = PaymentMethod.card;
  bool _loading = false;

  final TextEditingController _paypalNameCtrl = TextEditingController();
  final TextEditingController _paypalEmailCtrl = TextEditingController();
  final TextEditingController _paypalCountryCtrl = TextEditingController();
  final TextEditingController _paypalCityCtrl = TextEditingController();
  final TextEditingController _paypalAddressCtrl = TextEditingController();
  final TextEditingController _paypalPhoneCtrl = TextEditingController();

  @override
  void dispose() {
    _paypalNameCtrl.dispose();
    _paypalEmailCtrl.dispose();
    _paypalCountryCtrl.dispose();
    _paypalCityCtrl.dispose();
    _paypalAddressCtrl.dispose();
    _paypalPhoneCtrl.dispose();
    super.dispose();
  }

  String _methodLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.cash:
        return "Cash";
      case PaymentMethod.card:
        return "Card";
      case PaymentMethod.paypal:
        return "PayPal";
    }
  }

  bool _isValidEmail(String email) {
    final e = email.trim();
    return e.isNotEmpty && e.contains("@") && e.contains(".");
  }

  Future<void> _showPayPalDialog() async {
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("PayPal details"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _paypalNameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Full name",
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _paypalEmailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: "PayPal email",
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _paypalCountryCtrl,
                  decoration: const InputDecoration(
                    labelText: "Country",
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _paypalCityCtrl,
                  decoration: const InputDecoration(
                    labelText: "City",
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _paypalAddressCtrl,
                  decoration: const InputDecoration(
                    labelText: "Address",
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _paypalPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "Mobile phone",
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final email = _paypalEmailCtrl.text.trim();
                final country = _paypalCountryCtrl.text.trim();
                final city = _paypalCityCtrl.text.trim();
                final address = _paypalAddressCtrl.text.trim();
                final phone = _paypalPhoneCtrl.text.trim();

                if (!_isValidEmail(email)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Unesi validan PayPal email")),
                  );
                  return;
                }
                if (country.isEmpty || city.isEmpty || address.isEmpty || phone.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Popuni Country, City, Address i Mobile phone")),
                  );
                  return;
                }

                Navigator.pop(ctx);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );

    if (mounted) setState(() {});
  }

  Future<void> _placeOrder(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Niste ulogovani")),
      );
      return;
    }

    final cart = context.read<CartController>();
    if (cart.totalQty == 0) return;

    if (_method == PaymentMethod.paypal) {
      final email = _paypalEmailCtrl.text.trim();
      final country = _paypalCountryCtrl.text.trim();
      final city = _paypalCityCtrl.text.trim();
      final address = _paypalAddressCtrl.text.trim();
      final phone = _paypalPhoneCtrl.text.trim();

      if (!_isValidEmail(email)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unesi validan PayPal email")),
        );
        return;
      }
      if (country.isEmpty || city.isEmpty || address.isEmpty || phone.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Popuni Country, City, Address i Mobile phone")),
        );
        return;
      }
    }

    setState(() => _loading = true);

    try {
      final orderRef = FirebaseFirestore.instance.collection("orders").doc();

      final items = cart.qtyByBookId.entries.map((e) {
        final book = cart.bookById[e.key]!;
        return {
          "bookId": book.id,
          "title": book.title,
          "qty": e.value,
          "price": book.price,
        };
      }).toList();

      await orderRef.set({
        "userId": uid,
        "totalQty": cart.totalQty,
        "totalPrice": cart.totalPrice,
        "paymentMethod": _methodLabel(_method),
        "status": "pending",
        "createdAt": FieldValue.serverTimestamp(),
        "items": items,

        "paypalName": _method == PaymentMethod.paypal ? _paypalNameCtrl.text.trim() : null,
        "paypalEmail": _method == PaymentMethod.paypal ? _paypalEmailCtrl.text.trim() : null,
        "paypalCountry": _method == PaymentMethod.paypal ? _paypalCountryCtrl.text.trim() : null,
        "paypalCity": _method == PaymentMethod.paypal ? _paypalCityCtrl.text.trim() : null,
        "paypalAddress": _method == PaymentMethod.paypal ? _paypalAddressCtrl.text.trim() : null,
        "paypalPhone": _method == PaymentMethod.paypal ? _paypalPhoneCtrl.text.trim() : null,
      });

      cart.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Narudžba je kreirana ✅")),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Greška: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Ukupno artikala: ${cart.totalQty}",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Ukupno: ${cart.totalPrice.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Način plaćanja",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.card,
                    groupValue: _method,
                    onChanged: (v) => setState(() => _method = v!),
                    title: const Text("Kartica"),
                  ),

                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.cash,
                    groupValue: _method,
                    onChanged: (v) => setState(() => _method = v!),
                    title: const Text("Pouzećem (Cash)"),
                  ),

                  // ✅ PayPal opens dialog
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.paypal,
                    groupValue: _method,
                    onChanged: (v) async {
                      setState(() => _method = v!);
                      await _showPayPalDialog();
                    },
                    title: const Text("PayPal"),
                  ),

                  if (_method == PaymentMethod.paypal &&
                      _paypalEmailCtrl.text.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        "PayPal: ${_paypalEmailCtrl.text.trim()}",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: (_loading || cart.totalQty == 0)
                    ? null
                    : () => _placeOrder(context),
                child: _loading
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text("Potvrdi narudžbu"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
