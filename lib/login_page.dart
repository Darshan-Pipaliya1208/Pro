import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'premium_provider.dart';
import 'PaymentGateway.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  String? _userId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth(String type) async { // 'login' or 'register'
    if (_emailController.text.isEmpty || _passController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1)); // Mock delay
    final prefs = await SharedPreferences.getInstance();
    // Mock auth: simple email/pass check or store
    await prefs.setString('userEmail', _emailController.text);
    await prefs.setString('userId', _emailController.text.split('@')[0]); // Mock userId
    _userId = prefs.getString('userId');
    setState(() => _isLoading = false);
    if (_userId != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Paymentgateway()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pro Subscription'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Login'), Tab(text: 'Register')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildForm('Login'),
          _buildForm('Register'),
        ],
      ),
    );
  }

  Widget _buildForm(String type) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
          ),
          TextField(
            controller: _passController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isLoading ? null : () => _handleAuth(type.toLowerCase()),
            child: _isLoading ? const CircularProgressIndicator() : Text(type),
          ),
        ],
      ),
    );
  }
}
