class UserProfile {
  final String uid;
  final String email;
  final String role; // 'Rider' or 'Driver'
  final String? name;
  final String? photoUrl;
  final String? paymentMethod; // 'Cash' or 'Online'
  final String? fcmToken;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.role,
    this.name,
    this.photoUrl,
    this.paymentMethod,
    this.fcmToken,
  });

  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'Rider',
      name: data['name'] as String?,
      photoUrl: data['photoUrl'] as String?,
      paymentMethod: data['payment_method'] as String?,
      fcmToken: data['fcmToken'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      if (name != null) 'name': name,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (fcmToken != null) 'fcmToken': fcmToken,
    };
  }
}
