import 'check_in_models.dart';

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

bool _toBool(dynamic v) => v == true || v == 1 || v == '1';

class WorkoutDetailResponse {
  WorkoutDetailModel? data;
  List<WorkoutWeek>? weeks;
  List<Workoutday>? workoutday;

  WorkoutDetailResponse({this.data, this.weeks, this.workoutday});

  WorkoutDetailResponse.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null
        ? WorkoutDetailModel.fromJson(
            Map<String, dynamic>.from(json['data'] as Map),
          )
        : null;
    if (json['weeks'] is List) {
      weeks = <WorkoutWeek>[];
      for (final dynamic v in json['weeks'] as List) {
        if (v is Map) {
          weeks!.add(WorkoutWeek.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
    if (json['workoutday'] is List) {
      workoutday = <Workoutday>[];
      for (final dynamic v in json['workoutday'] as List) {
        if (v is Map) {
          workoutday!.add(Workoutday.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }

  /// Prefer structured weeks; fall back to flat workoutday.
  List<Workoutday> get allDays {
    if (weeks != null && weeks!.isNotEmpty) {
      final List<Workoutday> out = [];
      for (final WorkoutWeek w in weeks!) {
        out.addAll(w.days ?? []);
      }
      return out;
    }
    return workoutday ?? [];
  }
}

class WorkoutDetailModel {
  int? id;
  String? title;
  String? status;
  int? isPremium;
  int? levelId;
  String? levelTitle;
  int? levelRate;
  String? workoutImage;
  int? workoutTypeId;
  String? workoutTypeTitle;
  String? createdAt;
  String? updatedAt;
  int? isFavourite;
  int? isFavouriteLocally;
  String? description;
  bool? isSelected = false;

  String? programKind;
  bool? hasFollowUp;
  int? checkInEveryDays;
  int? checkInId;
  String? visibility;
  num? price;
  String? planType;
  int? durationDays;
  String? endsAt;
  bool? isFree;

  WorkoutDetailModel({
    this.id,
    this.title,
    this.status,
    this.isPremium,
    this.levelId,
    this.levelTitle,
    this.levelRate,
    this.workoutImage,
    this.workoutTypeId,
    this.workoutTypeTitle,
    this.createdAt,
    this.updatedAt,
    this.isFavourite,
    this.isFavouriteLocally,
    this.description,
    this.programKind,
    this.hasFollowUp,
    this.checkInEveryDays,
    this.checkInId,
    this.visibility,
    this.price,
    this.planType,
    this.durationDays,
    this.endsAt,
    this.isFree,
  });

  ProgramMeta get meta => ProgramMeta(
        programKind: programKind,
        hasFollowUp: hasFollowUp,
        checkInEveryDays: checkInEveryDays,
        checkInId: checkInId,
        visibility: visibility,
        price: price,
        planType: planType,
      );

  WorkoutDetailModel.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    title = json['title']?.toString();
    status = json['status']?.toString();
    isPremium = _toInt(json['is_premium']);
    levelId = _toInt(json['level_id']);
    levelTitle = json['level_title']?.toString();
    levelRate = _toInt(json['level_rate']);
    workoutImage = json['workout_image']?.toString();
    workoutTypeId = _toInt(json['workout_type_id']);
    workoutTypeTitle = json['workout_type_title']?.toString();
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
    isFavourite = _toInt(json['is_favourite']);
    isFavouriteLocally = _toInt(json['isFavouriteLocally']);
    description = json['description']?.toString();
    programKind = json['program_kind']?.toString();
    hasFollowUp =
        json['has_follow_up'] == null ? null : _toBool(json['has_follow_up']);
    checkInEveryDays = _toInt(json['check_in_every_days']);
    checkInId = _toInt(json['check_in_id']);
    visibility = json['visibility']?.toString();
    price = _toNum(json['price']);
    planType = json['plan_type']?.toString();
    durationDays = _toInt(json['duration_days']);
    endsAt = json['ends_at']?.toString();
    isFree = json['is_free'] == null ? null : _toBool(json['is_free']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['status'] = status;
    data['is_premium'] = isPremium;
    data['level_id'] = levelId;
    data['level_title'] = levelTitle;
    data['level_rate'] = levelRate;
    data['workout_image'] = workoutImage;
    data['workout_type_id'] = workoutTypeId;
    data['workout_type_title'] = workoutTypeTitle;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['is_favourite'] = isFavourite;
    data['isFavouriteLocally'] = isFavouriteLocally;
    data['description'] = description;
    data['program_kind'] = programKind;
    data['has_follow_up'] = hasFollowUp;
    data['check_in_every_days'] = checkInEveryDays;
    data['check_in_id'] = checkInId;
    data['visibility'] = visibility;
    data['price'] = price;
    data['plan_type'] = planType;
    data['duration_days'] = durationDays;
    data['ends_at'] = endsAt;
    data['is_free'] = isFree;
    return data;
  }
}

class WorkoutWeek {
  int? weekNumber;
  String? weekName;
  List<Workoutday>? days;

  WorkoutWeek({this.weekNumber, this.weekName, this.days});

  WorkoutWeek.fromJson(Map<String, dynamic> json) {
    weekNumber = _toInt(json['week_number']);
    weekName = json['week_name']?.toString();
    if (json['days'] is List) {
      days = <Workoutday>[];
      for (final dynamic v in json['days'] as List) {
        if (v is Map) {
          days!.add(Workoutday.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }
}

class Workoutday {
  int? id;
  int? workoutId;
  int? sequence;
  int? isRest;
  String? createdAt;
  String? updatedAt;

  int? weekNumber;
  String? weekName;
  String? name;
  String? nameAr;
  String? nameEn;
  String? weekday;
  int? dayNumber;
  List<WorkoutSection>? sections;
  List<WorkoutSectionExercise>? exercises;

  Workoutday({
    this.id,
    this.workoutId,
    this.sequence,
    this.isRest,
    this.createdAt,
    this.updatedAt,
    this.weekNumber,
    this.weekName,
    this.name,
    this.nameAr,
    this.nameEn,
    this.weekday,
    this.dayNumber,
    this.sections,
    this.exercises,
  });

  bool get isRestDay => isRest == 1;

  String displayName({required bool isAr}) {
    if (isAr && (nameAr?.isNotEmpty ?? false)) return nameAr!;
    if (nameEn?.isNotEmpty ?? false) return nameEn!;
    if (name?.isNotEmpty ?? false) return name!;
    return 'Day ${dayNumber ?? sequence ?? id ?? ''}';
  }

  Workoutday.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    workoutId = _toInt(json['workout_id']);
    sequence = _toInt(json['sequence']);
    isRest = _toInt(json['is_rest']);
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
    weekNumber = _toInt(json['week_number']);
    weekName = json['week_name']?.toString();
    name = json['name']?.toString();
    nameAr = json['name_ar']?.toString();
    nameEn = json['name_en']?.toString();
    weekday = json['weekday']?.toString();
    dayNumber = _toInt(json['day_number']);
    if (json['sections'] is List) {
      sections = <WorkoutSection>[];
      for (final dynamic v in json['sections'] as List) {
        if (v is Map) {
          sections!.add(WorkoutSection.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
    if (json['exercises'] is List) {
      exercises = <WorkoutSectionExercise>[];
      for (final dynamic v in json['exercises'] as List) {
        if (v is Map) {
          exercises!.add(
            WorkoutSectionExercise.fromJson(Map<String, dynamic>.from(v)),
          );
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['workout_id'] = workoutId;
    data['sequence'] = sequence;
    data['is_rest'] = isRest;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class WorkoutSection {
  int? id;
  String? title;
  String? repsType;
  int? sets;
  int? repsMin;
  int? repsMax;
  String? reps;
  String? time;
  String? rest;
  bool? restMax;
  String? technique;
  String? notes;
  int? sequence;
  List<WorkoutSectionExercise>? exercises;

  WorkoutSection({
    this.id,
    this.title,
    this.repsType,
    this.sets,
    this.repsMin,
    this.repsMax,
    this.reps,
    this.time,
    this.rest,
    this.restMax,
    this.technique,
    this.notes,
    this.sequence,
    this.exercises,
  });

  WorkoutSection.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    title = json['title']?.toString();
    repsType = json['reps_type']?.toString();
    sets = _toInt(json['sets']);
    repsMin = _toInt(json['reps_min']);
    repsMax = _toInt(json['reps_max']);
    reps = json['reps']?.toString();
    time = json['time']?.toString();
    rest = json['rest']?.toString();
    restMax = json['rest_max'] == null ? null : _toBool(json['rest_max']);
    technique = json['technique']?.toString();
    notes = json['notes']?.toString();
    sequence = _toInt(json['sequence']);
    if (json['exercises'] is List) {
      exercises = <WorkoutSectionExercise>[];
      for (final dynamic v in json['exercises'] as List) {
        if (v is Map) {
          exercises!.add(
            WorkoutSectionExercise.fromJson(Map<String, dynamic>.from(v)),
          );
        }
      }
    }
  }
}

class WorkoutSectionExercise {
  int? id;
  int? exerciseId;
  int? videoGalleryId;
  String? title;
  String? image;
  String? videoUrl;
  int? setsCount;
  String? reps;
  String? rest;
  bool? isCompleted;
  String? instruction;
  String? tips;
  int? sequence;
  List<WorkoutExerciseSet>? sets;

  WorkoutSectionExercise({
    this.id,
    this.exerciseId,
    this.videoGalleryId,
    this.title,
    this.image,
    this.videoUrl,
    this.setsCount,
    this.reps,
    this.rest,
    this.isCompleted,
    this.instruction,
    this.tips,
    this.sequence,
    this.sets,
  });

  WorkoutSectionExercise.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    exerciseId = _toInt(json['exercise_id']);
    videoGalleryId = _toInt(json['video_gallery_id']);
    title = json['title']?.toString();
    image = json['image']?.toString() ?? json['exercise_image']?.toString();
    videoUrl = json['video_url']?.toString();
    setsCount = _toInt(json['sets_count']);
    reps = json['reps']?.toString();
    rest = json['rest']?.toString();
    isCompleted =
        json['is_completed'] == null ? null : _toBool(json['is_completed']);
    instruction = json['instruction']?.toString();
    tips = json['tips']?.toString();
    sequence = _toInt(json['sequence']);
    if (json['sets'] is List) {
      sets = <WorkoutExerciseSet>[];
      for (final dynamic v in json['sets'] as List) {
        if (v is Map) {
          sets!.add(
            WorkoutExerciseSet.fromJson(Map<String, dynamic>.from(v)),
          );
        }
      }
    }
  }
}

class WorkoutExerciseSet {
  int? set;
  String? reps;
  String? maxReps;
  String? time;
  String? weight;
  String? rest;
  String? rpe;

  WorkoutExerciseSet({
    this.set,
    this.reps,
    this.maxReps,
    this.time,
    this.weight,
    this.rest,
    this.rpe,
  });

  WorkoutExerciseSet.fromJson(Map<String, dynamic> json) {
    set = _toInt(json['set']);
    reps = json['reps']?.toString();
    maxReps = json['max_reps']?.toString();
    time = json['time']?.toString();
    weight = json['weight']?.toString();
    rest = json['rest']?.toString();
    rpe = json['rpe']?.toString();
  }
}
