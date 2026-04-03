class Comment {
  // PROPRIÉTÉS
  final int? id;
  
  final int placeId;
  
  final String content;
  
  final double? rating;
  
  final DateTime createdAt;

  // CONSTRUCTEUR
  Comment({
    this.id,
    required this.placeId,
    required this.content,
    this.rating,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // MÉTHODES DE CONVERSION
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'placeId': placeId,
      'content': content,
      'rating': rating,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
  
  factory Comment.fromMap(Map<String, dynamic> map) {
    return Comment(
      id: map['id'] as int?,
      placeId: map['placeId'] as int,
      content: map['content'] as String,
      rating: map['rating'] as double?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }
  
  Comment copyWith({
    int? id,
    int? placeId,
    String? content,
    double? rating,
    DateTime? createdAt,
  }) {
    return Comment(
      id: id ?? this.id,
      placeId: placeId ?? this.placeId,
      content: content ?? this.content,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Comment(id: $id, placeId: $placeId, rating: $rating)';
  }
}
