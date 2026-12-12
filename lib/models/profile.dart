// The user data we keep in shared_preferences.
class Profile {
  const Profile({required this.name, required this.email, required this.age});

  final String name;
  final String email;
  final int age;

  static const Profile empty = Profile(name: '', email: '', age: 0);

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      age: (json['age'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'name': name, 'email': email, 'age': age};
  }
}
