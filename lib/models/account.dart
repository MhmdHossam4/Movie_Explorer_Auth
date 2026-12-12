// One account saved on the device.
// We save the email, the salt and the hash of the password, never the password.
class Account {
  const Account({
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
  });

  final String name;
  final String email;
  final String salt;
  final String passwordHash;

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      salt: (json['salt'] ?? '') as String,
      passwordHash: (json['password_hash'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'salt': salt,
      'password_hash': passwordHash,
    };
  }
}
