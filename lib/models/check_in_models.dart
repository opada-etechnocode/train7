int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  return int.tryParse(v.toString());
}

bool _toBool(dynamic v) => v == true || v == 1 || v == '1';

class CheckInPendingResponse {
  List<CheckInSchedule>? data;

  CheckInPendingResponse({this.data});

  CheckInPendingResponse.fromJson(Map<String, dynamic> json) {
    data = <CheckInSchedule>[];
    final dynamic raw = json['data'] ?? json;
    if (raw is List) {
      for (final dynamic v in raw) {
        if (v is Map) {
          data!.add(CheckInSchedule.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }
}

class CheckInDetailResponse {
  CheckInSchedule? data;

  CheckInDetailResponse({this.data});

  CheckInDetailResponse.fromJson(Map<String, dynamic> json) {
    if (json['data'] is Map) {
      data = CheckInSchedule.fromJson(
        Map<String, dynamic>.from(json['data'] as Map),
      );
    } else if (json['id'] != null) {
      data = CheckInSchedule.fromJson(json);
    }
  }
}

class CheckInSchedule {
  int? id;
  String? status; // upcoming | unsubmitted | submitted
  String? planType; // diet | workout
  int? planId;
  String? dueAt;
  String? sendAt;
  int? everyDays;
  CheckInTemplate? checkIn;

  CheckInSchedule({
    this.id,
    this.status,
    this.planType,
    this.planId,
    this.dueAt,
    this.sendAt,
    this.everyDays,
    this.checkIn,
  });

  CheckInSchedule.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    status = json['status']?.toString();
    planType = json['plan_type']?.toString();
    planId = _toInt(json['plan_id']);
    dueAt = json['due_at']?.toString();
    sendAt = json['send_at']?.toString();
    everyDays = _toInt(json['every_days']);
    if (json['check_in'] is Map) {
      checkIn = CheckInTemplate.fromJson(
        Map<String, dynamic>.from(json['check_in'] as Map),
      );
    }
  }
}

class CheckInTemplate {
  int? id;
  String? name;
  List<CheckInForm>? forms;

  CheckInTemplate({this.id, this.name, this.forms});

  CheckInTemplate.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    name = json['name']?.toString();
    if (json['forms'] is List) {
      forms = <CheckInForm>[];
      for (final dynamic v in json['forms'] as List) {
        if (v is Map) {
          forms!.add(CheckInForm.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }
}

class CheckInForm {
  int? id;
  String? name;
  List<CheckInQuestion>? questions;

  CheckInForm({this.id, this.name, this.questions});

  CheckInForm.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    name = json['name']?.toString();
    if (json['questions'] is List) {
      questions = <CheckInQuestion>[];
      for (final dynamic v in json['questions'] as List) {
        if (v is Map) {
          questions!.add(
            CheckInQuestion.fromJson(Map<String, dynamic>.from(v)),
          );
        }
      }
    }
  }
}

class CheckInQuestion {
  int? id;
  String? title;
  String? questionType; // text | number | choice...
  List<String>? options;

  CheckInQuestion({this.id, this.title, this.questionType, this.options});

  CheckInQuestion.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    title = json['title']?.toString();
    questionType = json['question_type']?.toString();
    final dynamic opts = json['options'];
    if (opts is List) {
      options = opts.map((e) => e.toString()).toList();
    } else if (opts is String && opts.trim().isNotEmpty) {
      options = opts.split(',').map((e) => e.trim()).toList();
    }
  }

  bool get isNumber => (questionType ?? '').toLowerCase() == 'number';
  bool get hasOptions => options != null && options!.isNotEmpty;
}

/// Shared program metadata for diet/workout lists & details.
class ProgramMeta {
  String? programKind; // assigned | follow_up | catalog
  bool? hasFollowUp;
  int? checkInEveryDays;
  int? checkInId;
  String? visibility; // private | public
  num? price;
  String? planType; // resistance | fitness | mobility

  ProgramMeta({
    this.programKind,
    this.hasFollowUp,
    this.checkInEveryDays,
    this.checkInId,
    this.visibility,
    this.price,
    this.planType,
  });

  factory ProgramMeta.fromJson(Map<String, dynamic> json) => ProgramMeta(
        programKind: json['program_kind']?.toString(),
        hasFollowUp: json['has_follow_up'] == null
            ? null
            : _toBool(json['has_follow_up']),
        checkInEveryDays: _toInt(json['check_in_every_days']),
        checkInId: _toInt(json['check_in_id']),
        visibility: json['visibility']?.toString(),
        price: json['price'] is num
            ? json['price'] as num
            : num.tryParse('${json['price'] ?? ''}'),
        planType: json['plan_type']?.toString(),
      );

  bool get isCatalog => programKind == 'catalog';
  bool get isAssigned => programKind == 'assigned';
  bool get isFollowUpKind => programKind == 'follow_up';
}
