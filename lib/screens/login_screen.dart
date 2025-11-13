import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'registration_screen.dart';
import 'home_screen.dart';
import '../models/user.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _matricController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _rememberMe = false;
  String _statusMessage = 'Enter your credentials to login';
  Color _statusColor = Colors.black;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedMatric = prefs.getString('remembered_matric');
    String? savedPassword = prefs.getString('remembered_password');

    setState(() {
      _matricController.text = savedMatric!;
      _passwordController.text = savedPassword!;
      _rememberMe = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            height: MediaQuery.of(context).size.height,
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Center(
                    child: _buildLoginForm(),
                  ),
                ),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Icon(Icons.school, size: 80, color: Colors.blue[800]),
        SizedBox(height: 20),
        Text(
          'Biometric Attendance System',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 10),
        Text(
          'Secure fingerprint-based attendance tracking',
          style: TextStyle(fontSize: 14, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return SingleChildScrollView(
      child: Container(
        constraints: BoxConstraints(maxWidth: 400),
        child: Card(
          elevation: 5,
          child: Padding(
            padding: EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Student Login',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 30),
                TextField(
                  controller: _matricController,
                  decoration: InputDecoration(
                    labelText: 'Matric Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.badge),
                  ),
                ),
                SizedBox(height: 15),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                    ),
                    Text('Remember me'),
                    Spacer(),
                    TextButton(
                      onPressed: _showForgotPasswordDialog,
                      child: Text('Forgot Password?'),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                _isLoading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _attemptLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          minimumSize: Size(double.infinity, 50),
                        ),
                        child: Text('LOGIN'),
                      ),
                SizedBox(height: 15),
                Text(
                  _statusMessage,
                  style: TextStyle(color: _statusColor, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Divider(),
        SizedBox(height: 10),
        Text("Don't have an account?"),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RegistrationPage()),
            );
          },
          child: Text(
            'REGISTER NOW',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Future<void> _attemptLogin() async {
    String matric = _matricController.text.trim();
    String password = _passwordController.text.trim();

    if (matric.isEmpty || password.isEmpty) {
      _updateStatus('Please enter both matric number and password', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Verifying credentials...';
      _statusColor = Colors.blue;
    });

    await Future.delayed(Duration(seconds: 1));

    bool loginSuccess = await _verifyCredentials(matric, password);

    if (loginSuccess) {
      _updateStatus('Login successful!', Colors.green);
      await _saveCredentials(matric, password);
      await _navigateToHomePage(matric);
    } else {
      _updateStatus('Invalid matric number or password', Colors.red);
    }

    setState(() => _isLoading = false);
  }

  Future<bool> _verifyCredentials(String matric, String password) async {
    final prefs = await SharedPreferences.getInstance();
    String? savedPassword = prefs.getString('password_$matric');
    return savedPassword == password;
  }

  Future<void> _saveCredentials(String matric, String password) async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setString('remembered_matric', matric);
      await prefs.setString('remembered_password', password);
    } else {
      await prefs.remove('remembered_matric');
      await prefs.remove('remembered_password');
    }
  }

  Future<void> _navigateToHomePage(String matric) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.getString('user_$matric');

    // Parse user data and navigate to home page
    // This is simplified - you'd need proper JSON parsing
    User user = User(
      matricNumber: matric,
      fullName: 'Retrieved User', // You'd parse this from stored data
      email: '',
      department: '',
      phoneNumber: '',
      registrationDate: DateTime.now(),
      fingerprintRegistered: 'Yes',
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomePage(user: user)),
    );
  }

  void _updateStatus(String message, Color color) {
    setState(() {
      _statusMessage = message;
      _statusColor = color;
    });
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Forgot Password?'),
        content: Text(
            'Please contact the system administrator to reset your password.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}
