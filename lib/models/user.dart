class User {
  final String matricNumber;
  final String fullName;
  final String email;
  final String department;
  final String phoneNumber;
  final DateTime registrationDate;
  final String fingerprintRegistered;

  User({
    required this.matricNumber,
    required this.fullName,
    required this.email,
    required this.department,
    required this.phoneNumber,
    required this.registrationDate,
    required this.fingerprintRegistered,
  });

  Map<String, dynamic> toMap() {
    return {
      'matricNumber': matricNumber,
      'fullName': fullName,
      'email': email,
      'department': department,
      'phoneNumber': phoneNumber,
      'registrationDate': registrationDate.toIso8601String(),
      'fingerprintRegistered': fingerprintRegistered,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      matricNumber: map['matricNumber'],
      fullName: map['fullName'],
      email: map['email'],
      department: map['department'],
      phoneNumber: map['phoneNumber'],
      registrationDate: DateTime.parse(map['registrationDate']),
      fingerprintRegistered: map['fingerprintRegistered'],
    );
  }
}