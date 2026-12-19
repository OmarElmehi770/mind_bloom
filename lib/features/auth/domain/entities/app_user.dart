/// The signed-in mother / parent.
class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.createdAt,
    this.phone,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final DateTime createdAt;

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;
}
