import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../checkout/checkout_screen.dart'; // ✅ DODATO

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Cart"),
        actions: [
          if (cart.totalQty > 0)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => cart.clear(),
              tooltip: "Clear cart",
            ),
        ],
      ),

      // ---------- BODY ----------
      body: cart.items.isEmpty
          ? const Center(child: Text("Cart is empty"))
          : ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        itemCount: cart.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final entry = cart.items[index];
          final book = entry.key;
          final qty = entry.value;

          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                // IMAGE
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: (book.image != null && book.image!.isNotEmpty)
                      ? Image(
                    image: book.image!.startsWith('http')
                        ? NetworkImage(book.image!)
                        : AssetImage(book.image!) as ImageProvider,
                    width: 55,
                    height: 70,
                    fit: BoxFit.cover,
                  )
                      : Container(
                    width: 55,
                    height: 70,
                    color: Colors.grey.shade300,
                  ),
                ),

                const SizedBox(width: 12),

                // INFO
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Autor: ${book.author}",
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 8),

                      // + / - QTY
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () {
                              context.read<CartController>().decrease(book.id);
                            },
                          ),
                          Text(
                            qty.toString(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () {
                              context.read<CartController>().increase(book.id);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // DELETE
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    context.read<CartController>().remove(book.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("removed from cart"),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),

      // ---------- TOTAL + CHECKOUT ----------
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey.shade300)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "Ukupno: ${cart.totalPrice.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 48,
                width: 140,
                child: ElevatedButton(
                  onPressed: cart.totalQty == 0
                      ? null
                      : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CheckoutScreen(),
                      ),
                    );
                  },
                  child: const Text("Checkout"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
