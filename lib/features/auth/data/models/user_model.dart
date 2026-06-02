class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String role;
  final String? parentId;
  final List<String> childrenIds;
  final String? pairingCode;
  final int? age;
  final String? university;
  final String? major;
  final int? course;
  final double? weight;
  final double? height;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.role,
    this.parentId,
    this.childrenIds = const [],
    this.pairingCode,
    this.age,
    this.university,
    this.major,
    this.course,
    this.weight,
    this.height,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'role': role,
      'parentId': parentId,
      'childrenIds': childrenIds,
      'pairingCode': pairingCode,
      'age': age,
      'university': university,
      'major': major,
      'course': course,
      'weight': weight,
      'height': height,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'],
      photoUrl: map['photoUrl'],
      role: map['role'] ?? 'child',
      parentId: map['parentId'],
      childrenIds: List<String>.from(map['childrenIds'] ?? []),
      pairingCode: map['pairingCode'],
      age: map['age'],
      university: map['university'],
      major: map['major'],
      course: map['course'],
      weight: map['weight']?.toDouble(),
      height: map['height']?.toDouble(),
    );
  }
}