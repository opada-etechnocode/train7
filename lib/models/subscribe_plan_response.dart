import '../utils/shared_import.dart';

bool? _toBool(dynamic v) {
  if (v == null) return null;
  return v == true || v == 1 || v == '1';
}

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  return int.tryParse(v.toString());
}

num? _toNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  return num.tryParse(v.toString());
}

class SubscriptionPlanResponse {
  Pagination? pagination;
  List<SubscriptionPlan>? data;

  SubscriptionPlanResponse({this.pagination, this.data});

  SubscriptionPlanResponse.fromJson(Map<String, dynamic> json) {
    pagination = json['pagination'] != null
        ? Pagination.fromJson(json['pagination'])
        : null;
    if (json['data'] != null) {
      data = <SubscriptionPlan>[];
      json['data'].forEach((dynamic v) {
        data!.add(SubscriptionPlan.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (pagination != null) {
      data['pagination'] = pagination!.toJson();
    }
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubscriptionPlan {
  int? id;
  int? userId;
  String? userName;
  int? programId; // package_id
  String? programName; // package_name
  num? totalAmount;
  String? paymentType;
  String? txnId;
  TransactionDetail? transactionDetail;
  String? paymentStatus; // pending | paid | failed
  String? status; // pending | active | inactive
  bool? isFollowUp;
  ProgramData? programData;
  int? foodRecognitionLimit;
  String? subscriptionStartDate;
  String? subscriptionEndDate;
  String? createdAt;
  String? updatedAt;

  SubscriptionPlan({
    this.id,
    this.userId,
    this.userName,
    this.programId,
    this.programName,
    this.totalAmount,
    this.paymentType,
    this.txnId,
    this.transactionDetail,
    this.paymentStatus,
    this.status,
    this.isFollowUp,
    this.programData,
    this.foodRecognitionLimit,
    this.subscriptionStartDate,
    this.subscriptionEndDate,
    this.createdAt,
    this.updatedAt,
  });

  bool get isActive =>
      (status ?? '').toLowerCase() == 'active' &&
      (paymentStatus == null ||
          (paymentStatus ?? '').toLowerCase() == 'paid');

  SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    userId = _toInt(json['user_id']);
    userName = json['user_name']?.toString();
    programId = _toInt(json['package_id'] ?? json['program_id']);
    programName =
        json['package_name']?.toString() ?? json['program_name']?.toString();
    totalAmount = _toNum(json['total_amount']);
    paymentType = json['payment_type']?.toString();
    txnId = json['txn_id']?.toString();
    if (json['transaction_detail'] is Map) {
      transactionDetail = TransactionDetail.fromJson(
        Map<String, dynamic>.from(json['transaction_detail'] as Map),
      );
    }
    paymentStatus = json['payment_status']?.toString();
    status = json['status']?.toString();
    isFollowUp = _toBool(json['is_follow_up']);
    if (json['package_data'] is Map) {
      programData = ProgramData.fromJson(
        Map<String, dynamic>.from(json['package_data'] as Map),
      );
    } else if (json['program_data'] is Map) {
      programData = ProgramData.fromJson(
        Map<String, dynamic>.from(json['program_data'] as Map),
      );
    }
    foodRecognitionLimit = _toInt(json['food_recognition_limit']);
    subscriptionStartDate = json['subscription_start_date']?.toString();
    subscriptionEndDate = json['subscription_end_date']?.toString();
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['user_name'] = userName;
    data['package_id'] = programId;
    data['package_name'] = programName;
    data['total_amount'] = totalAmount;
    data['payment_type'] = paymentType;
    data['txn_id'] = txnId;
    if (transactionDetail != null) {
      data['transaction_detail'] = transactionDetail!.toJson();
    }
    data['payment_status'] = paymentStatus;
    data['status'] = status;
    data['is_follow_up'] = isFollowUp;
    if (programData != null) {
      data['package_data'] = programData!.toJson();
    }
    data['food_recognition_limit'] = foodRecognitionLimit;
    data['subscription_start_date'] = subscriptionStartDate;
    data['subscription_end_date'] = subscriptionEndDate;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class ProgramData {
  int? id;
  String? name;
  num? price;
  String? status;
  int? duration;
  String? createdAt;
  String? updatedAt;
  String? description;
  String? durationUnit;
  int? foodRecognitionLimit;
  num? followUpPrice;
  bool? includesFollowUp;
  bool? canEditWorkout;
  int? workoutProgramsLimit;
  int? dietProgramsLimit;

  ProgramData({
    this.id,
    this.name,
    this.price,
    this.status,
    this.duration,
    this.createdAt,
    this.updatedAt,
    this.description,
    this.durationUnit,
    this.foodRecognitionLimit,
    this.followUpPrice,
    this.includesFollowUp,
    this.canEditWorkout,
    this.workoutProgramsLimit,
    this.dietProgramsLimit,
  });

  ProgramData.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    name = json['name']?.toString();
    price = _toNum(json['price']);
    status = json['status']?.toString();
    duration = _toInt(json['duration']);
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
    description = json['description']?.toString();
    durationUnit = json['duration_unit']?.toString();
    foodRecognitionLimit = _toInt(json['food_recognition_limit']);
    followUpPrice = _toNum(json['follow_up_price']);
    includesFollowUp = _toBool(json['includes_follow_up']);
    canEditWorkout = _toBool(json['can_edit_workout']);
    workoutProgramsLimit = _toInt(json['workout_programs_limit']);
    dietProgramsLimit = _toInt(json['diet_programs_limit']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['price'] = price;
    data['status'] = status;
    data['duration'] = duration;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['description'] = description;
    data['duration_unit'] = durationUnit;
    data['food_recognition_limit'] = foodRecognitionLimit;
    data['follow_up_price'] = followUpPrice;
    data['includes_follow_up'] = includesFollowUp;
    data['can_edit_workout'] = canEditWorkout;
    data['workout_programs_limit'] = workoutProgramsLimit;
    data['diet_programs_limit'] = dietProgramsLimit;
    return data;
  }
}

class TransactionDetail {
  String? name;
  String? gateway;
  int? addedBy;

  TransactionDetail({this.name, this.gateway, this.addedBy});

  TransactionDetail.fromJson(Map<String, dynamic> json) {
    name = json['name']?.toString();
    gateway = json['gateway']?.toString();
    addedBy = _toInt(json['added_by']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['gateway'] = gateway;
    data['added_by'] = addedBy;
    return data;
  }
}
