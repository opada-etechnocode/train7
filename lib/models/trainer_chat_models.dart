int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  return int.tryParse(v.toString());
}

class TrainerChatListResponse {
  List<TrainerChatMessage>? data;

  TrainerChatListResponse({this.data});

  TrainerChatListResponse.fromJson(Map<String, dynamic> json) {
    data = <TrainerChatMessage>[];
    final dynamic raw = json['data'] ?? json;
    if (raw is List) {
      for (final dynamic v in raw) {
        if (v is Map) {
          data!.add(
            TrainerChatMessage.fromJson(Map<String, dynamic>.from(v)),
          );
        }
      }
    }
  }
}

class TrainerChatMessage {
  int? id;
  int? userId;
  int? senderId;
  String? senderType; // client | trainer
  String? planType;
  int? planId;
  String? body;
  String? readAt;
  String? createdAt;

  TrainerChatMessage({
    this.id,
    this.userId,
    this.senderId,
    this.senderType,
    this.planType,
    this.planId,
    this.body,
    this.readAt,
    this.createdAt,
  });

  bool get isMine => (senderType ?? '').toLowerCase() == 'client';
  bool get isTrainer => (senderType ?? '').toLowerCase() == 'trainer';

  TrainerChatMessage.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    userId = _toInt(json['user_id']);
    senderId = _toInt(json['sender_id']);
    senderType = json['sender_type']?.toString();
    planType = json['plan_type']?.toString();
    planId = _toInt(json['plan_id']);
    body = json['body']?.toString();
    readAt = json['read_at']?.toString();
    createdAt = json['created_at']?.toString();
  }
}

class TrainerChatUnreadResponse {
  int unreadCount;

  TrainerChatUnreadResponse({this.unreadCount = 0});

  TrainerChatUnreadResponse.fromJson(Map<String, dynamic> json)
      : unreadCount = _toInt(json['unread_count']) ?? 0;
}
