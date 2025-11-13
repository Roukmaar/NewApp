import 'package:flutter/material.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_auth/local_auth.dart';
import '../models/user.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  _RegistrationPageState createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _matricController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  // ignore: unused_field
  final TextEditingController _departmentController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _fingerprintRegistered = false;
  final LocalAuthentication _localAuth = LocalAuthentication();

  final List<String> _departments = [
    'Computer Science',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Business Administration',
    'Mathematics',
    'Physics',
    'Chemistry'
  ];
  String? _selectedDepartment;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Student Registration'),
        backgroundColor: Colors.blue[800],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 30),
              _buildMatricField(),
              SizedBox(height: 15),
              _buildFullNameField(),
              SizedBox(height: 15),
              _buildEmailField(),
              SizedBox(height: 15),
              _buildDepartmentDropdown(),
              SizedBox(height: 15),
              _buildPhoneField(),
              SizedBox(height: 15),
              _buildPasswordField(),
              SizedBox(height: 15),
              _buildConfirmPasswordField(),
              SizedBox(height: 20),
              _buildFingerprintSection(),
              SizedBox(height: 30),
              _buildRegisterButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.app_registration, size: 60, color: Colors.blue[800]),
        SizedBox(height: 10),
        Text(
          'Create Your Account',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 5),
        Text(
          'Register to use the biometric attendance system',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildMatricField() {
    return TextFormField(
      controller: _matricController,
      decoration: InputDecoration(
        labelText: 'Matric Number',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.badge),
        hintText: 'e.g., U1234567',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your matric number';
        }
        if (value.length < 5) {
          return 'Matric number must be at least 5 characters';
        }
        return null;
      },
    );
  }

  Widget _buildFullNameField() {
    return TextFormField(
      controller: _fullNameController,
      decoration: InputDecoration(
        labelText: 'Full Name',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your full name';
        }
        return null;
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: 'Email Address',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.email),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email address';
        }
        if (!value.contains('@')) {
          return 'Please enter a valid email address';
        }
        return null;
      },
    );
  }

  Widget _buildDepartmentDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedDepartment,
      decoration: InputDecoration(
        labelText: 'Department',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.school),
      ),
      items: _departments.map((String department) {
        return DropdownMenuItem<String>(
          value: department,
          child: Text(department),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedDepartment = newValue;
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select your department';
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        labelText: 'Phone Number',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.phone),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your phone number';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Password',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.lock),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a password';
        }
        if (value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Confirm Password',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.lock_outline),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please confirm your password';
        }
        if (value != _passwordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
  }

  Widget _buildFingerprintSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.fingerprint, color: Colors.blue[800]),
                SizedBox(width: 10),
                Text(
                  'Fingerprint Registration',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              'Register your fingerprint for secure biometric authentication during attendance marking.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            SizedBox(height: 15),
            _fingerprintRegistered
                ? Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 10),
                      Text(
                        'Fingerprint Registered Successfully',
                        style: TextStyle(color: Colors.green),
                      ),
                    ],
                  )
                : ElevatedButton.icon(
                    onPressed: _registerFingerprint,
                    icon: Icon(Icons.fingerprint),
                    label: Text('Register Fingerprint'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterButton() {
    return _isLoading
        ? Center(child: CircularProgressIndicator())
        : ElevatedButton(
            onPressed: _submitRegistration,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[800],
              minimumSize: Size(double.infinity, 50),
            ),
            child: Text(
              'COMPLETE REGISTRATION',
              style: TextStyle(fontSize: 16),
            ),
          );
  }

  Future<void> _registerFingerprint() async {
    try {
      bool canCheck = await _localAuth.canCheckBiometrics;
      if (!canCheck) {
        _showError('Biometric authentication not available on this device');
        return;
      }

      List<BiometricType> availableBiometrics = await _localAuth.getAvailableBiometrics();
      if (!availableBiometrics.contains(BiometricType.fingerprint)) {
        _showError('Fingerprint sensor not available');
        return;
      }

      bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Scan your fingerprint to complete registration',
        options: AuthenticationOptions(
          biometricOnly: true,
          useErrorDialogs: true,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        setState(() {
          _fingerprintRegistered = true;
        });
        _showSuccess('Fingerprint registered successfully!');
      } else {
        _showError('Fingerprint registration failed. Please try again.');
      }
    } catch (e) {
      _showError('Error during fingerprint registration: ${e.toString()}');
    }
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_fingerprintRegistered) {
      _showError('Please complete fingerprint registration');
      return;
    }

    if (_selectedDepartment == null) {
      _showError('Please select your department');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate registration process
    await Future.delayed(Duration(seconds: 2));

    try {
      // Save user data to shared preferences
      final prefs = await SharedPreferences.getInstance();
      
      User newUser = User(
        matricNumber: _matricController.text.trim(),
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        department: _selectedDepartment!,
        phoneNumber: _phoneController.text.trim(),
        registrationDate: DateTime.now(),
        fingerprintRegistered: 'Yes',
      );

      // Save user data
      await prefs.setString('user_${newUser.matricNumber}', jsonEncode(newUser.toMap()));
      await prefs.setString('current_user', newUser.matricNumber);
      await prefs.setString('password_${newUser.matricNumber}', _passwordController.text);

      // Save to users list
      List<String> users = prefs.getStringList('registered_users') ?? [];
      if (!users.contains(newUser.matricNumber)) {
        users.add(newUser.matricNumber);
        await prefs.setStringList('registered_users', users);
      }

      _showSuccess('Registration completed successfully!');
      
      // Navigate to home page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage(user: newUser)),
      );

    } catch (e) {
      _showError('Registration failed: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }
}

// Helper function for JSON encoding
String jsonEncode(Map<String, dynamic> map) {
  return map.toString(); // Simplified for this example
}