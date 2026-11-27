class DocumentChunk {
  final String id;
  final String title;
  final String content;
  final String sourceName;

  DocumentChunk({
    required this.id,
    required this.title,
    required this.content,
    required this.sourceName,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'sourceName': sourceName,
  };
}
