class Message {
  final String id;
  final String sender;
  final String text;
  final DateTime timestamp;

  const Message({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
  });

  factory Message.create({
    required String sender,
    required String text,
  }) {
    return Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: sender,
      text: text,
      timestamp: DateTime.now(),
    );
  }

  Message copyWith({
    String? id,
    String? sender,
    String? text,
    DateTime? timestamp,
  }) {
    return Message(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sender': sender,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        sender: json['sender'] as String,
        text: json['text'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Message &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          sender == other.sender &&
          text == other.text &&
          timestamp == other.timestamp;

  @override
  int get hashCode => Object.hash(id, sender, text, timestamp);

  @override
  String toString() => 'Message(id: $id, sender: $sender, text: $text)';
}