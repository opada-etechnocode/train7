import '../utils/shared_import.dart';

/// Day view: same daily meals → foods with grams + macros.
class DietDayPlanScreen extends StatelessWidget {
  final DietDay day;
  final List<DietMeal> meals;
  final String? dietTitle;

  const DietDayPlanScreen({
    super.key,
    required this.day,
    required this.meals,
    this.dietTitle,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    final String title = day.name.validate(
      value: '${languages.lblDay} ${day.dayNumber ?? ''}',
    );

    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      appBar: appBarWidget(title, context: context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (dietTitle.validate().isNotEmpty)
            Text(dietTitle!, style: secondaryTextStyle()),
          if (day.sameMeals == true) ...[
            4.height,
            Text(
              languages.lblSameMealsEveryDay,
              style: secondaryTextStyle(size: 12, color: primaryColor),
            ),
          ],
          14.height,
          if (meals.isEmpty)
            NoDataScreen(mTitle: languages.lblNoMealsYet)
          else
            ...meals.map((m) => _mealCard(m, isDark)),
        ],
      ),
    );
  }

  Widget _mealCard(DietMeal meal, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? darkCardColor : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : lightDividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name.validate(value: languages.lblMeals),
                  style: boldTextStyle(size: 15),
                ),
                6.height,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (meal.calories.validate().isNotEmpty)
                      _chip('${meal.calories} ${languages.lblKcal}'),
                    if (meal.protein.validate().isNotEmpty)
                      _chip('P ${meal.protein}${languages.lblG}'),
                    if (meal.carbs.validate().isNotEmpty)
                      _chip('C ${meal.carbs}${languages.lblG}'),
                    if (meal.fat.validate().isNotEmpty)
                      _chip('F ${meal.fat}${languages.lblG}'),
                  ],
                ),
              ],
            ),
          ),
          ...(meal.foods ?? []).map((f) => _foodTile(f, isDark)),
          if ((meal.foods ?? []).isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Text(
                languages.lblNoFoodsInMeal,
                style: secondaryTextStyle(size: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _foodTile(DietMealFood food, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : lightDividerColor,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: cachedImage(
              food.imageUrl,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
          ),
          12.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(food.name.validate(), style: boldTextStyle(size: 14)),
                4.height,
                Text(
                  '${food.grams ?? '-'} ${languages.lblGrams}',
                  style: secondaryTextStyle(size: 12, color: primaryColor),
                ),
                4.height,
                Text(
                  [
                    if (food.calories.validate().isNotEmpty)
                      '${food.calories} ${languages.lblKcal}',
                    if (food.protein.validate().isNotEmpty)
                      'P ${food.protein}${languages.lblG}',
                    if (food.carbs.validate().isNotEmpty)
                      'C ${food.carbs}${languages.lblG}',
                    if (food.fat.validate().isNotEmpty)
                      'F ${food.fat}${languages.lblG}',
                  ].join(' · '),
                  style: secondaryTextStyle(size: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: secondaryTextStyle(size: 11, color: primaryColor),
        ),
      );
}
