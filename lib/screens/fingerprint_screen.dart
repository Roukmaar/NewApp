import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:intl/intl.dart';

class FingerprintScreen extends StatefulWidget {
  final String matricNumber;
  final String courseCode;
  final String location;

  const FingerprintScreen({
    super.key,
    required this.matricNumber,
    required this.courseCode,
    required this.location,
  });

  @override
  State<FingerprintScreen> createState() => _FingerprintScreenState();
}

class _FingerprintScreenState extends State<FingerprintScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  bool _isAuthenticating = false;
  bool _biometricAvailable = false;
  String _statusMessage = 'Initializing fingerprint sensor...';
  Color _statusColor = Colors.blue;
  List<BiometricType> _availableBiometrics = [];

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    try {
      bool canCheck = await _localAuth.canCheckBiometrics;
      
      if (!canCheck) {
        setState(() {
          _statusMessage = 'Biometric authentication not available on this device';
          _statusColor = Colors.orange;
          _biometricAvailable = false;
        });
        return;
      }

      _availableBiometrics = await _localAuth.getAvailableBiometrics();
      
      if (_availableBiometrics.isEmpty) {
        setState(() {
          _statusMessage = 'No biometric sensors available';
          _statusColor = Colors.orange;
          _biometricAvailable = false;
        });
        return;
      }

      setState(() {
        _statusMessage = 'Ready for fingerprint authentication';
        _statusColor = Colors.blue;
        _biometricAvailable = true;
      });

    } catch (e) {
      setState(() {
        _statusMessage = 'Error checking biometrics: ${e.toString()}';
        _statusColor = Colors.red;
        _biometricAvailable = false;
      });
    }
  }

  Future<void> _authenticateWithFingerprint() async {
    if (_isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
      _statusMessage = 'Place your finger on the sensor...';
      _statusColor = Colors.blue;
    });

    try {
      final bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Scan your fingerprint to mark attendance for ${widget.courseCode}',
        options: const AuthenticationOptions(
          biometricOnly: true,
          useErrorDialogs: true,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        await _onAuthenticationSuccess();
      } else {
        setState(() {
          _statusMessage = 'Authentication failed. Please try again.';
          _statusColor = Colors.red;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Authentication error: ${e.toString()}';
        _statusColor = Colors.red;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
        });
      }
    }
  }

  Future<void> _onAuthenticationSuccess() async {
    try {
      // Save attendance record securely
      await _saveAttendanceRecord();
      
      // Update local state
      setState(() {
        _statusMessage = 'Attendance marked successfully!';
        _statusColor = Colors.green;
      });

      // Show success dialog
      await _showSuccessDialog();

      // Navigate back or to next screen
      if (mounted) {
        context.pop(true); // Return success result
      }

    } catch (e) {
      setState(() {
        _statusMessage = 'Error saving attendance: ${e.toString()}';
        _statusColor = Colors.red;
      });
    }
  }

  Future<void> _saveAttendanceRecord() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final timestamp = now.toIso8601String();
    final date = DateFormat('yyyy-MM-dd').format(now);
    final time = DateFormat('HH:mm:ss').format(now);

    // Create attendance record
    final attendanceRecord = {
      'matricNumber': widget.matricNumber,
      'courseCode': widget.courseCode,
      'location': widget.location,
      'timestamp': timestamp,
      'date': date,
      'time': time,
      'status': 'present',
      'verifiedBy': 'fingerprint',
    };

    // Encrypt sensitive data
    final encryptedRecord = await _encryptData(attendanceRecord);

    // Save to secure storage
    await _secureStorage.write(
      key: 'attendance_${now.millisecondsSinceEpoch}',
      value: encryptedRecord,
    );

    // Also save to shared preferences for quick access
    final List<String> attendanceHistory = 
        prefs.getStringList('attendance_history_${widget.matricNumber}') ?? [];
    
    attendanceHistory.add('$timestamp|${widget.courseCode}|${widget.location}');
    await prefs.setStringList(
      'attendance_history_${widget.matricNumber}', 
      attendanceHistory,
    );

    // Update today's attendance count
    final int todayCount = prefs.getInt('today_count_${widget.matricNumber}') ?? 0;
    await prefs.setInt('today_count_${widget.matricNumber}', todayCount + 1);

    // Save last attendance timestamp
    await prefs.setString('last_attendance_${widget.matricNumber}', timestamp);
  }

  Future<String> _encryptData(Map<String, dynamic> data) async {
    // In a real app, you'd use a more secure key management system
    final key = encrypt.Key.fromLength(32);
    final iv = encrypt.IV.fromLength(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    
    final encrypted = encrypter.encrypt(data.toString(), iv: iv);
    return encrypted.base64;
  }

  Future<void> _showSuccessDialog() async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 10),
              Text('Success'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Attendance marked for: ${widget.courseCode}'),
              const SizedBox(height: 10),
              Text('Time: ${DateFormat('HH:mm:ss').format(DateTime.now())}'),
              Text('Location: ${widget.location}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBiometricIcon() {
    if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return Icon(
        Icons.fingerprint,
        size: 120,
        color: _isAuthenticating ? Colors.blue : Colors.grey[600],
      );
    } else if (_availableBiometrics.contains(BiometricType.face)) {
      return Icon(
        Icons.face,
        size: 120,
        color: _isAuthenticating ? Colors.blue : Colors.grey[600],
      );
    } else {
      return Icon(
        Icons.security,
        size: 120,
        color: _isAuthenticating ? Colors.blue : Colors.grey[600],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fingerprint Authentication'),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop(false); // Return failure result
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header Section
              _buildHeaderSection(),
              
              const SizedBox(height: 40),
              
              // Biometric Icon
              _buildBiometricSection(),
              
              const SizedBox(height: 40),
              
              // Status Section
              _buildStatusSection(),
              
              const SizedBox(height: 40),
              
              // Action Button
              _buildActionButton(),
              
              const Spacer(),
              
              // Footer Info
              _buildFooterSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      children: [
        Text(
          'Mark Attendance',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.blue[800],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.courseCode,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Location: ${widget.location}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildBiometricSection() {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _isAuthenticating ? Colors.blue[50] : Colors.grey[50],
            shape: BoxShape.circle,
            border: Border.all(
              color: _isAuthenticating ? Colors.blue : Colors.grey[300]!,
              width: 2,
            ),
          ),
          child: _buildBiometricIcon(),
        ),
        const SizedBox(height: 20),
        Text(
          _isAuthenticating ? 'Scanning...' : 'Touch the sensor',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: _isAuthenticating ? Colors.blue : Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            _getStatusIcon(),
            color: _statusColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _statusMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: _statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _biometricAvailable && !_isAuthenticating
            ? _authenticateWithFingerprint
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[800],
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isAuthenticating
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Authenticating...',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              )
            : const Text(
                'SCAN FINGERPRINT',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildFooterSection() {
    return Column(
      children: [
        const Divider(),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Matric: ${widget.matricNumber}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            Text(
              DateFormat('MMM dd, yyyy').format(DateTime.now()),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ],
    );
  }

  IconData _getStatusIcon() {
    switch (_statusColor) {
      case Colors.green:
        return Icons.check_circle;
      case Colors.red:
        return Icons.error;
      case Colors.orange:
        return Icons.warning;
      default:
        return Icons.info;
    }
  }
}

// Provider class for state management
class FingerprintProvider with ChangeNotifier {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isAvailable = false;
  bool _isAuthenticating = false;

  bool get isAvailable => _isAvailable;
  bool get isAuthenticating => _isAuthenticating;

  Future<void> checkAvailability() async {
    try {
      _isAvailable = await _localAuth.canCheckBiometrics;
      notifyListeners();
    } catch (e) {
      _isAvailable = false;
      notifyListeners();
    }
  }

  Future<bool> authenticate(String reason) async {
    if (_isAuthenticating) return false;

    _isAuthenticating = true;
    notifyListeners();

    try {
      final result = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          useErrorDialogs: true,
        ),
      );

      _isAuthenticating = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isAuthenticating = false;
      notifyListeners();
      return false;
    }
  }
}

// Usage example in your app:
/*
GoRoute(
  path: '/fingerprint',
  builder: (context, state) {
    final extra = state.extra as Map<String, String>;
    return FingerprintScreen(
      matricNumber: extra['matricNumber']!,
      courseCode: extra['courseCode']!,
      location: extra['location']!,
    );
  },
),
*/

// Navigate to fingerprint screen:
/*
context.push('/fingerprint', extra: {
  'matricNumber': 'U1234567',
  'courseCode': 'CS101',
  'location': 'Main Campus',
});
*/

// Or using ChangeNotifierProvider:
/*
ChangeNotifierProvider(
  create: (context) => FingerprintProvider()..checkAvailability(),
  child: FingerprintScreen(...),
),
*/