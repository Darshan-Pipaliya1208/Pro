import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'premium_provider.dart';
import 'firstpage.dart';

class Paymentgateway extends StatefulWidget {
  const Paymentgateway({super.key});

  @override
  State<Paymentgateway> createState() => _PaymentgatewayState();
}

class _PaymentgatewayState extends State<Paymentgateway> {
  Razorpay _razorpay = Razorpay();

  @override
  void initState() {
    super.initState();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    print('Payment Success: ${response.paymentId}');
    final premiumProvider = Provider.of<PremiumProvider>(context, listen: false);
    final proUntil = DateTime.now().add(const Duration(days: 365));
    await premiumProvider.setPremium(value: true, until: proUntil);
    // Mock admin record
    final prefs = await SharedPreferences.getInstance();
    final userEmail = prefs.getString('userEmail') ?? 'unknown';
    final payments = prefs.getStringList('payments') ?? [];
    payments.add('${DateTime.now()}: $userEmail - ${response.paymentId} - Pro');
    await prefs.setStringList('payments', payments);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pro Subscription Activated!")));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => firstpage()),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Failed")));
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("External Wallet: ${response.walletName}")));
  }

  Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userEmail') ?? 'user@example.com';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscribe to Pro')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Pro Subscription - ₹99 / Year', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              const Text('No Ads, Instant Hint/Skip, Solutions for all levels!'),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () async {
                  final email = await getUserEmail();
                  var options = {
                    'key': 'rzp_test_KSSN48248hxLnm',
                    'amount': 99 * 100,
                    'name': 'Math Puzzle Pro',
                    'description': 'Annual Pro Subscription',
                    'prefill': {
                      'contact': '+91 9409420588',
                      'email': email
                    }
                  };
                  _razorpay.open(options);
                },
                style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                child: const Text('Pay ₹99 with Razorpay'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
