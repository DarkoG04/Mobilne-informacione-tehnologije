import 'package:flutter/material.dart';

class FakePayPalScreen extends StatefulWidget {
  final double totalAmount;
  final String currency;

  const FakePayPalScreen({
    super.key,
    required this.totalAmount,
    required this.currency,
  });

  @override
  State<FakePayPalScreen> createState() => _FakePayPalScreenState();
}

class _FakePayPalScreenState extends State<FakePayPalScreen> {
  int _step = 0; // 0=login, 1=details, 2=review
  bool _loading = false;

  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  final _nameCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _isValidEmail(String email) {
    final e = email.trim();
    return e.isNotEmpty && e.contains("@") && e.contains(".");
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    _countryCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0) {
      if (!_isValidEmail(_emailCtrl.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unesi validan email")),
        );
        return;
      }
      if (_passCtrl.text.trim().length < 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unesi password (min 4)")),
        );
        return;
      }
      setState(() => _step = 1);
      return;
    }

    if (_step == 1) {
      if (_nameCtrl.text.trim().isEmpty ||
          _countryCtrl.text.trim().isEmpty ||
          _cityCtrl.text.trim().isEmpty ||
          _addressCtrl.text.trim().isEmpty ||
          _phoneCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Popuni sva polja")),
        );
        return;
      }
      setState(() => _step = 2);
      return;
    }
  }

  Future<void> _payNow() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900)); // “fake processing”
    if (!mounted) return;

    Navigator.pop<Map<String, dynamic>>(context, {
      "email": _emailCtrl.text.trim(),
      "name": _nameCtrl.text.trim(),
      "country": _countryCtrl.text.trim(),
      "city": _cityCtrl.text.trim(),
      "address": _addressCtrl.text.trim(),
      "phone": _phoneCtrl.text.trim(),
    });
  }

  Widget _paypalHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF003087), // PayPal blue-ish
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: const [
          Icon(Icons.account_balance_wallet, color: Colors.white),
          SizedBox(width: 10),
          Text(
            "PayPal Checkout",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amountText =
        "${widget.totalAmount.toStringAsFixed(2)} ${widget.currency}";

    return Scaffold(
      appBar: AppBar(
        title: const Text("PayPal"),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _paypalHeader(),
            const SizedBox(height: 14),

            // Progress
            Row(
              children: [
                _StepDot(active: _step >= 0, label: "Login"),
                _StepLine(active: _step >= 1),
                _StepDot(active: _step >= 1, label: "Details"),
                _StepLine(active: _step >= 2),
                _StepDot(active: _step >= 2, label: "Review"),
              ],
            ),

            const SizedBox(height: 16),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _step == 0
                    ? _loginStep()
                    : _step == 1
                    ? _detailsStep()
                    : _reviewStep(amountText),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading
                    ? null
                    : _step < 2
                    ? _next
                    : _payNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  _step < 2 ? const Color(0xFF0070E0) : const Color(0xFF003087),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : Text(_step < 2 ? "Continue" : "Pay Now ($amountText)"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardShell({required String title, required Widget child}) {
    return Container(
      key: ValueKey(title),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _loginStep() {
    return _cardShell(
      title: "Log in to PayPal",
      child: Column(
        children: [
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: "Email",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: "Password",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "You will review your payment before it's completed.",
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsStep() {
    return _cardShell(
      title: "Shipping / Billing details",
      child: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: "Full name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _countryCtrl,
              decoration: const InputDecoration(
                labelText: "Country",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityCtrl,
              decoration: const InputDecoration(
                labelText: "City",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: "Address",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reviewStep(String amountText) {
    return _cardShell(
      title: "Review your payment",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row("Paying with", "PayPal balance"),
          const SizedBox(height: 8),
          _row("Email", _emailCtrl.text.trim()),
          const SizedBox(height: 8),
          _row("Ship to", "${_addressCtrl.text.trim()}, ${_cityCtrl.text.trim()}"),
          const Divider(height: 24),
          _row("Total", amountText, bold: true),
          const SizedBox(height: 8),
          Text(
            "By clicking Pay Now, you agree to complete this purchase.",
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _row(String left, String right, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(left, style: TextStyle(color: Colors.grey.shade700)),
        Flexible(
          child: Text(
            right,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final bool active;
  final String label;

  const _StepDot({required this.active, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF0070E0) : Colors.grey.shade300,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  final bool active;

  const _StepLine({required this.active});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18),
        color: active ? const Color(0xFF0070E0) : Colors.grey.shade300,
      ),
    );
  }
}
