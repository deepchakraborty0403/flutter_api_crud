import 'package:hive/hive.dart';

part 'post_model.g.dart';

@HiveType(typeId: 0)
class PostModel extends HiveObject {
  @HiveField(0)
  final int id;
  
  @HiveField(1)
  final int userId;
  
  @HiveField(2)
  final String title;
  
  @HiveField(3)
  final String body;
  
  @HiveField(4)
  final bool isLocal;
  
  @HiveField(5)
  final DateTime? createdAt;

  PostModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.isLocal = false,
    this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      body: json['body'],
      isLocal: false,
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
    };
  }

  PostModel copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
    bool? isLocal,
    DateTime? createdAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      isLocal: isLocal ?? this.isLocal,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}