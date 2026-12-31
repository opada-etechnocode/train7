import '../utils/shared_import.dart';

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

class DietResponse {
  Pagination? pagination;
  List<DietModel>? data;

  DietResponse({this.pagination, this.data});

  DietResponse.fromJson(Map<String, dynamic> json) {
    pagination = json['pagination'] != null
        ? Pagination.fromJson(json['pagination'])
        : null;
    if (json['data'] != null) {
      data = <DietModel>[];
      json['data'].forEach((dynamic v) {
        data!.add(DietModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (pagination != null) {
      data['pagination'] = pagination!.toJson();
    }
    if (this.data != null) {
      data['data'] = this.data!.map((dynamic v) => v.toJson()).toList();
    }
    return data;
  }
}

/// Full diet-detail payload: data + days + meals.
class DietDetailResponse {
  DietModel? data;
  List<DietDay>? days;
  List<DietMeal>? meals;

  DietDetailResponse({this.data, this.days, this.meals});

  DietDetailResponse.fromJson(Map<String, dynamic> json) {
    if (json['data'] is Map) {
      data = DietModel.fromJson(Map<String, dynamic>.from(json['data'] as Map));
    } else if (json['id'] != null) {
      data = DietModel.fromJson(json);
    }
    if (json['days'] is List) {
      days = <DietDay>[];
      for (final dynamic v in json['days'] as List) {
        if (v is Map) {
          days!.add(DietDay.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
    List<DietMeal>? rootMeals;
    if (json['meals'] is List) {
      rootMeals = <DietMeal>[];
      for (final dynamic v in json['meals'] as List) {
        if (v is Map) {
          rootMeals.add(DietMeal.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
    meals = rootMeals;
    // Prefer root meals; fall back to data.meals
    if ((meals == null || meals!.isEmpty) &&
        data?.meals != null &&
        data!.meals!.isNotEmpty) {
      meals = data!.meals;
    } else if (meals != null && meals!.isNotEmpty && data != null) {
      data!.meals = meals;
    }
  }

  /// Build day calendar from days[] or duration_days / total_time.
  List<DietDay> get allDays {
    if (days != null && days!.isNotEmpty) return days!;
    final int n = data?.durationDays ??
        int.tryParse(data?.totalTime ?? '') ??
        0;
    if (n <= 0) return [];
    return List.generate(
      n,
      (i) => DietDay(
        dayNumber: i + 1,
        name: 'Day ${i + 1}',
        sameMeals: true,
      ),
    );
  }
}

class DietDay {
  int? dayNumber;
  String? name;
  bool? sameMeals;

  DietDay({this.dayNumber, this.name, this.sameMeals});

  DietDay.fromJson(Map<String, dynamic> json) {
    dayNumber = _toInt(json['day_number']);
    name = json['name']?.toString();
    sameMeals =
        json['same_meals'] == null ? true : _toBool(json['same_meals']);
  }
}

class DietModel {
  int? id;
  String? title;
  String? calories;
  String? carbs;
  String? protein;
  String? fat;
  String? servings;
  String? totalTime;
  int? durationDays;
  String? endsAt;
  String? isFeatured;
  String? status;
  String? ingredients;
  String? description;
  String? dietImage;
  int? isPremium;
  int? categorydietId;
  String? categorydietTitle;
  String? createdAt;
  String? updatedAt;
  int? isFavourite;

  String? programKind;
  bool? hasFollowUp;
  int? checkInEveryDays;
  int? checkInId;
  String? visibility;
  num? price;
  List<DietMeal>? meals;

  DietModel({
    this.id,
    this.title,
    this.calories,
    this.carbs,
    this.protein,
    this.fat,
    this.servings,
    this.totalTime,
    this.durationDays,
    this.endsAt,
    this.isFeatured,
    this.status,
    this.ingredients,
    this.description,
    this.dietImage,
    this.isPremium,
    this.categorydietId,
    this.categorydietTitle,
    this.createdAt,
    this.updatedAt,
    this.isFavourite,
    this.programKind,
    this.hasFollowUp,
    this.checkInEveryDays,
    this.checkInId,
    this.visibility,
    this.price,
    this.meals,
  });

  ProgramMeta get meta => ProgramMeta(
        programKind: programKind,
        hasFollowUp: hasFollowUp,
        checkInEveryDays: checkInEveryDays,
        checkInId: checkInId,
        visibility: visibility,
        price: price,
      );

  int get planDaysCount =>
      durationDays ?? int.tryParse(totalTime ?? '') ?? 0;

  DietModel.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    title = json['title']?.toString();
    calories = json['calories']?.toString();
    carbs = json['carbs']?.toString();
    protein = json['protein']?.toString();
    fat = json['fat']?.toString();
    servings = json['servings']?.toString();
    totalTime = json['total_time']?.toString();
    durationDays = _toInt(json['duration_days']);
    endsAt = json['ends_at']?.toString();
    isFeatured = json['is_featured']?.toString();
    status = json['status']?.toString();
    ingredients = json['ingredients']?.toString();
    description = json['description']?.toString();
    dietImage = json['diet_image']?.toString();
    isPremium = _toInt(json['is_premium']);
    categorydietId = _toInt(json['categorydiet_id']);
    categorydietTitle = json['categorydiet_title']?.toString();
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
    isFavourite = _toInt(json['is_favourite']);

    programKind = json['program_kind']?.toString();
    hasFollowUp =
        json['has_follow_up'] == null ? null : _toBool(json['has_follow_up']);
    checkInEveryDays = _toInt(json['check_in_every_days']);
    checkInId = _toInt(json['check_in_id']);
    visibility = json['visibility']?.toString();
    price = _toNum(json['price']);

    if (json['meals'] is List) {
      meals = <DietMeal>[];
      for (final dynamic v in json['meals'] as List) {
        if (v is Map) {
          meals!.add(DietMeal.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['calories'] = calories;
    data['carbs'] = carbs;
    data['protein'] = protein;
    data['fat'] = fat;
    data['servings'] = servings;
    data['total_time'] = totalTime;
    data['duration_days'] = durationDays;
    data['ends_at'] = endsAt;
    data['is_featured'] = isFeatured;
    data['status'] = status;
    data['ingredients'] = ingredients;
    data['description'] = description;
    data['diet_image'] = dietImage;
    data['is_premium'] = isPremium;
    data['categorydiet_id'] = categorydietId;
    data['categorydiet_title'] = categorydietTitle;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['is_favourite'] = isFavourite;
    data['program_kind'] = programKind;
    data['has_follow_up'] = hasFollowUp;
    data['check_in_every_days'] = checkInEveryDays;
    data['check_in_id'] = checkInId;
    data['visibility'] = visibility;
    data['price'] = price;
    if (meals != null) {
      data['meals'] = meals!.map((e) => e.toJson()).toList();
    }
    return data;
  }
}

class DietMeal {
  int? id;
  int? dietId;
  String? name;
  int? sortOrder;
  String? calories;
  String? carbs;
  String? protein;
  String? fat;
  String? servings;
  List<DietMealFood>? foods;

  DietMeal({
    this.id,
    this.dietId,
    this.name,
    this.sortOrder,
    this.calories,
    this.carbs,
    this.protein,
    this.fat,
    this.servings,
    this.foods,
  });

  DietMeal.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    dietId = _toInt(json['diet_id']);
    name = json['name']?.toString();
    sortOrder = _toInt(json['sort_order']);
    calories = json['calories']?.toString();
    carbs = json['carbs']?.toString();
    protein = json['protein']?.toString();
    fat = json['fat']?.toString();
    servings = json['servings']?.toString();
    if (json['foods'] is List) {
      foods = <DietMealFood>[];
      for (final dynamic v in json['foods'] as List) {
        if (v is Map) {
          foods!.add(DietMealFood.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'diet_id': dietId,
        'name': name,
        'sort_order': sortOrder,
        'calories': calories,
        'carbs': carbs,
        'protein': protein,
        'fat': fat,
        'servings': servings,
        'foods': (foods ?? []).map((e) => e.toJson()).toList(),
      };
}

class DietMealFood {
  int? id;
  int? dietMealId;
  int? foodId;
  String? name;
  num? grams;
  int? sortOrder;
  String? imageUrl;
  num? baseGrams;
  num? baseCalories;
  num? baseCarbs;
  num? baseProtein;
  num? baseFat;
  String? calories;
  String? carbs;
  String? protein;
  String? fat;
  num? servingsUsed;

  DietMealFood({
    this.id,
    this.dietMealId,
    this.foodId,
    this.name,
    this.grams,
    this.sortOrder,
    this.imageUrl,
    this.baseGrams,
    this.baseCalories,
    this.baseCarbs,
    this.baseProtein,
    this.baseFat,
    this.calories,
    this.carbs,
    this.protein,
    this.fat,
    this.servingsUsed,
  });

  DietMealFood.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    dietMealId = _toInt(json['diet_meal_id']);
    foodId = _toInt(json['food_id']);
    name = json['name']?.toString();
    grams = _toNum(json['grams']);
    sortOrder = _toInt(json['sort_order']);
    imageUrl = json['image_url']?.toString();
    baseGrams = _toNum(json['base_grams']);
    baseCalories = _toNum(json['base_calories']);
    baseCarbs = _toNum(json['base_carbs']);
    baseProtein = _toNum(json['base_protein']);
    baseFat = _toNum(json['base_fat']);
    calories = json['calories']?.toString();
    carbs = json['carbs']?.toString();
    protein = json['protein']?.toString();
    fat = json['fat']?.toString();
    servingsUsed = _toNum(json['servings_used']);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'diet_meal_id': dietMealId,
        'food_id': foodId,
        'name': name,
        'grams': grams,
        'sort_order': sortOrder,
        'image_url': imageUrl,
        'base_grams': baseGrams,
        'base_calories': baseCalories,
        'base_carbs': baseCarbs,
        'base_protein': baseProtein,
        'base_fat': baseFat,
        'calories': calories,
        'carbs': carbs,
        'protein': protein,
        'fat': fat,
        'servings_used': servingsUsed,
      };
}
