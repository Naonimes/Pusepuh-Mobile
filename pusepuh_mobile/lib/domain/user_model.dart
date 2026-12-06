class UserModel {
  final int id;
  final String username;
  final String email;
  final String bio;
  final String portfolioLink;
  final List<String> topics;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.bio = '',
    this.portfolioLink = '',
    this.topics = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      bio: json['bio'] ?? '',
      portfolioLink: json['portfolioLink'] ?? '',
      topics: List<String>.from(json['topics'] ?? []),
    );
  }
}