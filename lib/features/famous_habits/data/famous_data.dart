class FamousPerson {
  final String name;
  final String role;
  final String years;
  final String bio;
  final String habitTitle;
  final String habitDescription;
  final String? imageUrl; // Null bo'lishi mumkin

  FamousPerson({
    required this.name,
    required this.role,
    required this.years,
    required this.bio,
    required this.habitTitle,
    required this.habitDescription,
    this.imageUrl,
  });

  // JSON dan obyektga o'girish
  factory FamousPerson.fromJson(Map<String, dynamic> json) {
    return FamousPerson(
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      years: json['years'] ?? '',
      bio: json['bio'] ?? '',
      habitTitle: json['habitTitle'] ?? '',
      habitDescription: json['habitDescription'] ?? '',
      // Agar rasm bo'sh satr bo'lsa, null qaytaradi
      imageUrl: (json['imageUrl'] != null && json['imageUrl'].toString().isNotEmpty)
          ? json['imageUrl']
          : null,
    );
  }
}