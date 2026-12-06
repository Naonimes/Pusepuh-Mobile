class PostModel {
  final int id;
  final String title;
  final String caption;
  final String mediaType;
  final String imageUrl;
  final String userName;
  final int threadId;
  final String threadName;
  final String boardType;
  int upvotes;
  bool isUpvoted;
  bool isReposted;
  int replies;
  List<dynamic> comments;
  final double? locationLat;
  final double? locationLng;
  final String? locationName;

  PostModel({
    required this.id,
    required this.title,
    required this.caption,
    required this.mediaType,
    required this.imageUrl,
    required this.userName,
    required this.threadId,
    required this.threadName,
    required this.boardType,
    this.upvotes = 0,
    this.isUpvoted = false,
    this.isReposted = false,
    this.replies = 0,
    this.comments = const [],
    this.locationLat,
    this.locationLng,
    this.locationName,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      caption: json['caption'] ?? '',
      mediaType: json['mediaType'] ?? 'Teks',
      imageUrl: json['imageUrl'] ?? '',
      userName: json['userName'] ?? 'User',
      threadId: json['threadId'] ?? 0,
      threadName: json['threadName'] ?? 'p/umum',
      boardType: json['boardType'] ?? 'Gallery',
      upvotes: json['upvotes'] ?? 0,
      isUpvoted: json['isUpvoted'] ?? false,
      isReposted: json['isReposted'] ?? false,
      replies: json['replies'] ?? 0,
      comments: json['comments'] ?? [],
      locationLat: json['locationLat']?.toDouble(),
      locationLng: json['locationLng']?.toDouble(),
      locationName: json['locationName'],
    );
  }
}