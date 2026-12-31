import '../service/ugc_plan_sync_service.dart';
import '../utils/shared_import.dart';

/// Single-form program creator: basics + per-day workout/diet with customize.
class UgcProgramFormScreen extends StatefulWidget {
  final UgcProgramModel? program;

  const UgcProgramFormScreen({super.key, this.program});

  @override
  State<UgcProgramFormScreen> createState() => _UgcProgramFormScreenState();
}

class _UgcProgramFormScreenState extends State<UgcProgramFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameCont;
  late TextEditingController objectiveCont;
  late TextEditingController weeksCont;
  late TextEditingController startDateCont;

  /// daily | weekly | custom
  String frequency = 'daily';
  bool loadingLists = true;
  final List<_DayDraft> days = [];

  List<WorkoutDetailModel> workouts = [];
  List<DietModel> diets = [];
  List<ExerciseModel> exercises = [];

  bool get isEdit => widget.program?.id != null;

  static const List<String> _dayNamesEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const List<String> _dayNamesAr = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  @override
  void initState() {
    super.initState();
    final UgcProgramModel? p = widget.program;
    nameCont = TextEditingController(text: p?.name);
    objectiveCont = TextEditingController(text: p?.objective);
    weeksCont = TextEditingController(text: '${p?.durationWeeks ?? 4}');
    startDateCont = TextEditingController(
      text: p?.startDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    frequency = (p?.frequency ?? 'daily').toLowerCase();
    if (frequency != 'daily' && frequency != 'weekly' && frequency != 'custom') {
      frequency = (p?.isRecurring == false) ? 'custom' : 'weekly';
    }
    if (p?.days != null) {
      for (final d in p!.days!) {
        days.add(_DayDraft.fromModel(d));
      }
    }
    if (days.isEmpty) {
      days.add(_DayDraft(type: 'workout', dayOfWeek: 1));
    }
    _loadPickers();
  }

  Future<void> _loadPickers() async {
    setState(() => loadingLists = true);
    try {
      final results = await Future.wait([
        getWorkoutListApi(false, false, page: 1),
        getSearchDietApi(mSearch: '', page: 1),
        getExerciseListApi(page: 1),
      ]);
      workouts = (results[0] as WorkoutResponse).data ?? [];
      diets = (results[1] as DietResponse).data ?? [];
      exercises = (results[2] as ExerciseResponse).data ?? [];
    } catch (e) {
      toast(e.toString());
    }
    if (mounted) setState(() => loadingLists = false);
  }

  @override
  void dispose() {
    nameCont.dispose();
    objectiveCont.dispose();
    weeksCont.dispose();
    startDateCont.dispose();
    for (final d in days) {
      d.dispose();
    }
    super.dispose();
  }

  bool get _isRecurring => frequency == 'daily' || frequency == 'weekly';

  String _typeLabel(String type) {
    switch (type) {
      case 'rest':
        return languages.lblUgcRestDay;
      case 'cardio':
        return languages.lblUgcCardio;
      default:
        return languages.lblUgcWorkouts;
    }
  }

  String _dayLabel(int day) {
    final int i = (day.clamp(1, 7)) - 1;
    return appStore.selectedLanguageCode == 'ar'
        ? _dayNamesAr[i]
        : _dayNamesEn[i];
  }

  String get _daysHint {
    switch (frequency) {
      case 'weekly':
        return languages.lblUgcWeeklyDayHint;
      case 'custom':
        return languages.lblUgcCustomDayHint;
      default:
        return languages.lblUgcDailyDayHint;
    }
  }

  String _exerciseTitle(int? id) {
    if (id == null) return languages.lblUgcSelectExercise;
    for (final ExerciseModel e in exercises) {
      if (e.id == id) return e.title.validate(value: '#$id');
    }
    return '#$id';
  }

  String _dietTitle(int? id) {
    if (id == null) return '-';
    for (final DietModel d in diets) {
      if (d.id == id) return d.title.validate(value: '#$id');
    }
    return '#$id';
  }

  Future<void> _pickStartDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(startDateCont.text) ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() {
        startDateCont.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _pickDayDate(_DayDraft d) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(d.dateCont.text) ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() {
        d.dateCont.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _pickMealTime(_MealDraft meal) async {
    final TimeOfDay initial =
        _parseTime(meal.timeCont.text) ?? const TimeOfDay(hour: 8, minute: 0);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      setState(() {
        meal.timeCont.text =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  TimeOfDay? _parseTime(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return null;
    final int? h = int.tryParse(parts[0]);
    final int? m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  void _onFrequencyChanged(String next) {
    setState(() {
      frequency = next;
      if (frequency == 'daily') {
        while (days.length > 1) {
          days.removeLast().dispose();
        }
        if (days.isEmpty) {
          days.add(_DayDraft(type: 'workout', dayOfWeek: 1));
        }
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (days.isEmpty) {
      toast(languages.lblUgcAddDay);
      return;
    }
    if (frequency == 'daily' && days.length != 1) {
      toast(languages.lblUgcDailyDayHint);
      return;
    }

    final Map<String, dynamic> req = {
      if (isEdit) 'id': widget.program!.id,
      'name': nameCont.text.trim(),
      'objective': objectiveCont.text.trim(),
      'duration_weeks': int.tryParse(weeksCont.text.trim()) ?? 1,
      'is_recurring': _isRecurring,
      'frequency': frequency,
      if (frequency != 'custom') 'start_date': startDateCont.text.trim(),
      'days': days.map((e) => e.toJson(frequency: frequency)).toList(),
    };

    appStore.setLoading(true);
    try {
      final FitnessBaseResponse res = isEdit
          ? await updateUgcProgramApi(req)
          : await saveUgcProgramApi(req);
      toast(res.message.validate(value: languages.lblDone));

      UgcProgramModel? toActivate;
      if (isEdit && widget.program?.id != null) {
        toActivate = UgcProgramModel(
          id: widget.program!.id,
          name: nameCont.text.trim(),
          objective: objectiveCont.text.trim(),
          durationWeeks: int.tryParse(weeksCont.text.trim()),
          isRecurring: _isRecurring,
          frequency: frequency,
          startDate: startDateCont.text.trim(),
          days: days
              .map(
                (e) => UgcProgramDay.fromJson(e.toJson(frequency: frequency)),
              )
              .toList(),
        );
      } else {
        try {
          final list = await getUgcProgramList(page: 1, perPage: 20);
          final String name = nameCont.text.trim();
          for (final UgcProgramModel p in list.data ?? []) {
            if (p.name == name) {
              toActivate = p;
              break;
            }
          }
          toActivate ??=
              (list.data?.isNotEmpty ?? false) ? list.data!.first : null;
        } catch (_) {}
      }
      if (toActivate?.id != null) {
        await UgcPlanSyncService.activateProgram(toActivate!);
      }

      if (mounted) finish(context, true);
    } catch (e) {
      toast(e.toString());
    }
    appStore.setLoading(false);
  }

  Widget _fieldLabel(String text) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(text, style: boldTextStyle(size: 13)),
        ),
      );

  Widget _sectionCard({required String title, required List<Widget> children}) {
    final bool isDark = appStore.isDarkMode;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? darkCardColor : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : lightDividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: boldTextStyle(size: 15)),
          14.height,
          ...children,
        ],
      ),
    );
  }

  Widget _freqChip(String key, String label) {
    final bool selected = frequency == key;
    return Expanded(
      child: InkWell(
        onTap: () => _onFrequencyChanged(key),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? primaryColor
                : primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              size: 13,
              color: selected ? Colors.white : primaryColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? primaryColor
                : primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              size: 12,
              color: selected ? Colors.white : primaryColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _pickerField<T>({
    required String hint,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    IconData icon = Icons.list_alt_rounded,
  }) {
    final T? safeValue =
        value != null && items.any((e) => e.value == value) ? value : null;
    return DropdownButtonFormField<T>(
      value: safeValue,
      isExpanded: true,
      hint: Text(hint, style: secondaryTextStyle()),
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor),
      decoration: defaultInputDecoration(context, hint: hint).copyWith(
        prefixIcon: Icon(icon, color: primaryColor, size: 20),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  Future<void> _pickExistingDiets(_MealDraft meal) async {
    if (diets.isEmpty) {
      toast(languages.lblNoFoundData);
      return;
    }
    final Set<int> selected = {...meal.dietIds};
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return SafeArea(
              child: SizedBox(
                height: context.height() * 0.65,
                child: Column(
                  children: [
                    12.height,
                    Text(languages.lblUgcPickDiets, style: boldTextStyle()),
                    8.height,
                    Expanded(
                      child: ListView.builder(
                        itemCount: diets.length,
                        itemBuilder: (_, i) {
                          final DietModel d = diets[i];
                          final int id = d.id ?? 0;
                          final bool checked = selected.contains(id);
                          return CheckboxListTile(
                            value: checked,
                            activeColor: primaryColor,
                            title: Text(
                              d.title.validate(value: '#$id'),
                              style: primaryTextStyle(),
                            ),
                            subtitle: Text(
                              '${languages.lblCalories}: ${d.calories.validate()}',
                              style: secondaryTextStyle(size: 12),
                            ),
                            onChanged: (v) {
                              setModal(() {
                                if (v == true) {
                                  selected.add(id);
                                } else {
                                  selected.remove(id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    AppButton(
                      text: languages.lblDone,
                      color: primaryColor,
                      width: context.width(),
                      onTap: () {
                        setState(() {
                          meal.dietIds
                            ..clear()
                            ..addAll(selected);
                        });
                        finish(ctx);
                      },
                    ).paddingAll(16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickExercise(_ExerciseDraft ex) async {
    if (exercises.isEmpty) {
      toast(languages.lblNoFoundData);
      return;
    }
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SizedBox(
            height: context.height() * 0.7,
            child: Column(
              children: [
                12.height,
                Text(languages.lblUgcSelectExercise, style: boldTextStyle()),
                8.height,
                Expanded(
                  child: ListView.builder(
                    itemCount: exercises.length,
                    itemBuilder: (_, i) {
                      final ExerciseModel e = exercises[i];
                      return ListTile(
                        leading: cachedImage(
                          e.exerciseImage,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ).cornerRadiusWithClipRRect(8),
                        title: Text(
                          e.title.validate(value: '#${e.id}'),
                          style: primaryTextStyle(),
                        ),
                        onTap: () => Navigator.pop(ctx, e.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) {
      setState(() => ex.exerciseId = picked);
    }
  }

  Widget _mealCard(_DayDraft day, int mealIndex) {
    final _MealDraft meal = day.meals[mealIndex];
    final bool isDark = appStore.isDarkMode;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : primaryColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : lightDividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${languages.lblUgcMeals} ${mealIndex + 1}',
                style: boldTextStyle(size: 13),
              ).expand(),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  setState(() {
                    day.meals.removeAt(mealIndex).dispose();
                  });
                },
                icon: const Icon(Icons.close, size: 18, color: Colors.red),
              ),
            ],
          ),
          _fieldLabel(languages.lblUgcMealTitle),
          AppTextField(
            controller: meal.titleCont,
            textFieldType: TextFieldType.NAME,
            decoration: defaultInputDecoration(
              context,
              hint: languages.lblUgcMealTitle,
            ),
          ),
          10.height,
          _fieldLabel(languages.lblUgcMealTime),
          AppTextField(
            controller: meal.timeCont,
            textFieldType: TextFieldType.OTHER,
            readOnly: true,
            onTap: () => _pickMealTime(meal),
            decoration: defaultInputDecoration(
              context,
              hint: '08:00',
            ).copyWith(
              suffixIcon: const Icon(Icons.access_time, color: primaryColor),
            ),
          ),
          10.height,
          AppButton(
            text: languages.lblUgcPickDiets,
            color: primaryColor.withValues(alpha: 0.12),
            textColor: primaryColor,
            elevation: 0,
            height: 38,
            width: context.width(),
            onTap: () => _pickExistingDiets(meal),
          ),
          if (meal.dietIds.isNotEmpty) ...[
            8.height,
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: meal.dietIds.map((id) {
                return Chip(
                  label: Text(
                    _dietTitle(id),
                    style: secondaryTextStyle(size: 11),
                  ),
                  deleteIcon: const Icon(Icons.close, size: 14),
                  onDeleted: () => setState(() => meal.dietIds.remove(id)),
                );
              }).toList(),
            ),
          ],
          10.height,
          Text(
            languages.lblUgcCustomizeDiet,
            style: secondaryTextStyle(size: 12),
          ),
          6.height,
          ...List.generate(meal.newDiets.length, (ni) {
            final _NewDietDraft nd = meal.newDiets[ni];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : lightDividerColor,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        '${languages.lblUgcAddNewDiet} ${ni + 1}',
                        style: boldTextStyle(size: 12),
                      ).expand(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          setState(() {
                            meal.newDiets.removeAt(ni).dispose();
                          });
                        },
                        icon: const Icon(Icons.close, size: 16),
                      ),
                    ],
                  ),
                  AppTextField(
                    controller: nd.titleCont,
                    textFieldType: TextFieldType.NAME,
                    decoration: defaultInputDecoration(
                      context,
                      hint: languages.lblName,
                    ),
                  ),
                  8.height,
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: nd.calCont,
                          textFieldType: TextFieldType.PHONE,
                          keyboardType: TextInputType.number,
                          decoration: defaultInputDecoration(
                            context,
                            hint: languages.lblCalories,
                          ),
                        ),
                      ),
                      8.width,
                      Expanded(
                        child: AppTextField(
                          controller: nd.proteinCont,
                          textFieldType: TextFieldType.PHONE,
                          keyboardType: TextInputType.number,
                          decoration: defaultInputDecoration(
                            context,
                            hint: languages.lblProtein,
                          ),
                        ),
                      ),
                    ],
                  ),
                  8.height,
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: nd.carbsCont,
                          textFieldType: TextFieldType.PHONE,
                          keyboardType: TextInputType.number,
                          decoration: defaultInputDecoration(
                            context,
                            hint: languages.lblCarbs,
                          ),
                        ),
                      ),
                      8.width,
                      Expanded(
                        child: AppTextField(
                          controller: nd.fatCont,
                          textFieldType: TextFieldType.PHONE,
                          keyboardType: TextInputType.number,
                          decoration: defaultInputDecoration(
                            context,
                            hint: languages.lblFat,
                          ),
                        ),
                      ),
                    ],
                  ),
                  8.height,
                  AppTextField(
                    controller: nd.descCont,
                    textFieldType: TextFieldType.MULTILINE,
                    minLines: 2,
                    maxLines: 3,
                    decoration: defaultInputDecoration(
                      context,
                      hint: languages.lblDescription,
                    ),
                  ),
                  8.height,
                  AppTextField(
                    controller: nd.ingredientsCont,
                    textFieldType: TextFieldType.MULTILINE,
                    minLines: 1,
                    maxLines: 2,
                    decoration: defaultInputDecoration(
                      context,
                      hint: languages.lblUgcIngredients,
                    ),
                  ),
                ],
              ),
            );
          }),
          TextButton.icon(
            onPressed: () => setState(() => meal.newDiets.add(_NewDietDraft())),
            icon: const Icon(Icons.add, size: 16, color: primaryColor),
            label: Text(
              languages.lblUgcAddNewDiet,
              style: boldTextStyle(size: 12, color: primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _exerciseEditor(_DayDraft day) {
    final bool isDark = appStore.isDarkMode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...List.generate(day.customExercises.length, (ei) {
          final _ExerciseDraft ex = day.customExercises[ei];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : lightDividerColor,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${languages.lblExercises} ${ei + 1}',
                      style: boldTextStyle(size: 13),
                    ).expand(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        setState(() {
                          day.customExercises.removeAt(ei).dispose();
                        });
                      },
                      icon: const Icon(Icons.close, size: 18, color: Colors.red),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => _pickExercise(ex),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : lightDividerColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.fitness_center_rounded,
                          color: primaryColor,
                          size: 18,
                        ),
                        8.width,
                        Expanded(
                          child: Text(
                            _exerciseTitle(ex.exerciseId),
                            style: primaryTextStyle(size: 13),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: primaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
                10.height,
                ...List.generate(ex.sets.length, (si) {
                  final _SetDraft set = ex.sets[si];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Text(
                          '${languages.lblUgcSet} ${si + 1}',
                          style: secondaryTextStyle(size: 12),
                        ).paddingRight(8),
                        Expanded(
                          child: AppTextField(
                            controller: set.repsCont,
                            textFieldType: TextFieldType.PHONE,
                            keyboardType: TextInputType.number,
                            decoration: defaultInputDecoration(
                              context,
                              hint: languages.lblUgcReps,
                            ),
                          ),
                        ),
                        8.width,
                        Expanded(
                          child: AppTextField(
                            controller: set.weightCont,
                            textFieldType: TextFieldType.PHONE,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: defaultInputDecoration(
                              context,
                              hint: languages.lblUgcWeight,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            if (ex.sets.length <= 1) return;
                            setState(() => ex.sets.removeAt(si).dispose());
                          },
                          icon: const Icon(Icons.remove_circle_outline, size: 18),
                        ),
                      ],
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () => setState(() => ex.sets.add(_SetDraft())),
                  icon: const Icon(Icons.add, size: 16, color: primaryColor),
                  label: Text(
                    languages.lblUgcAddSet,
                    style: boldTextStyle(size: 12, color: primaryColor),
                  ),
                ),
              ],
            ),
          );
        }),
        AppButton(
          text: languages.lblUgcAddExercise,
          color: primaryColor.withValues(alpha: 0.12),
          textColor: primaryColor,
          elevation: 0,
          height: 40,
          width: context.width(),
          onTap: () => setState(() => day.customExercises.add(_ExerciseDraft())),
        ),
      ],
    );
  }

  Widget _dayCard(int i) {
    final _DayDraft d = days[i];
    final bool isDark = appStore.isDarkMode;
    final bool needsWorkout = d.type == 'workout' || d.type == 'cardio';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? darkCardColor : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : lightDividerColor,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
            child: Row(
              children: [
                Text(
                  frequency == 'daily'
                      ? languages.lblUgcDay
                      : '${languages.lblUgcDay} ${i + 1}',
                  style: boldTextStyle(size: 14),
                ).expand(),
                if (frequency != 'daily' || days.length > 1)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        days.removeAt(i).dispose();
                      });
                    },
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (frequency == 'weekly') ...[
                  _fieldLabel(languages.lblUgcDayOfWeek),
                  _pickerField<int>(
                    hint: languages.lblUgcDayOfWeek,
                    value: d.dayOfWeek,
                    icon: Icons.calendar_view_week_rounded,
                    items: List.generate(
                      7,
                      (idx) => DropdownMenuItem(
                        value: idx + 1,
                        child: Text(_dayLabel(idx + 1)),
                      ),
                    ),
                    onChanged: (v) =>
                        setState(() => d.dayOfWeek = v ?? d.dayOfWeek),
                  ),
                  12.height,
                ],
                if (frequency == 'custom') ...[
                  _fieldLabel(languages.lblUgcSpecificDate),
                  AppTextField(
                    controller: d.dateCont,
                    textFieldType: TextFieldType.OTHER,
                    readOnly: true,
                    onTap: () => _pickDayDate(d),
                    decoration: defaultInputDecoration(
                      context,
                      hint: languages.lblUgcPickDate,
                    ).copyWith(
                      suffixIcon: const Icon(
                        Icons.calendar_month_rounded,
                        color: primaryColor,
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? languages.lblUgcPickDate
                        : null,
                  ),
                  12.height,
                ],
                _fieldLabel(languages.lblType),
                _pickerField<String>(
                  hint: languages.lblType,
                  value: d.type,
                  icon: Icons.category_outlined,
                  items: [
                    DropdownMenuItem(
                      value: 'workout',
                      child: Text(_typeLabel('workout')),
                    ),
                    DropdownMenuItem(
                      value: 'cardio',
                      child: Text(_typeLabel('cardio')),
                    ),
                    DropdownMenuItem(
                      value: 'rest',
                      child: Text(_typeLabel('rest')),
                    ),
                  ],
                  onChanged: (v) => setState(() => d.type = v ?? 'workout'),
                ),
                if (needsWorkout) ...[
                  14.height,
                  _fieldLabel(languages.lblUgcWorkoutMode),
                  Row(
                    children: [
                      _modeChip(
                        label: languages.lblUgcExistingWorkout,
                        selected: !d.useCustomExercises,
                        onTap: () => setState(() {
                          d.useCustomExercises = false;
                        }),
                      ),
                      8.width,
                      _modeChip(
                        label: languages.lblUgcCustomizeExercises,
                        selected: d.useCustomExercises,
                        onTap: () => setState(() {
                          d.useCustomExercises = true;
                          if (d.customExercises.isEmpty) {
                            d.customExercises.add(_ExerciseDraft());
                          }
                        }),
                      ),
                    ],
                  ),
                  12.height,
                  if (!d.useCustomExercises)
                    _pickerField<int>(
                      hint: languages.lblUgcSelectWorkout,
                      value: d.workoutId,
                      icon: Icons.fitness_center_rounded,
                      items: workouts
                          .where((w) => w.id != null)
                          .map(
                            (w) => DropdownMenuItem(
                              value: w.id,
                              child: Text(
                                w.title.validate(value: '#${w.id}'),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => d.workoutId = v),
                    )
                  else
                    _exerciseEditor(d),
                ],
                14.height,
                _fieldLabel(languages.lblUgcDayDiet),
                _pickerField<int>(
                  hint: languages.lblUgcDayDiet,
                  value: d.dietId,
                  icon: Icons.restaurant_menu_rounded,
                  items: diets
                      .where((x) => x.id != null)
                      .map(
                        (x) => DropdownMenuItem(
                          value: x.id,
                          child: Text(
                            x.title.validate(value: '#${x.id}'),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => d.dietId = v),
                ),
                if (d.dietId != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () => setState(() => d.dietId = null),
                      child: Text(
                        languages.lblCancel,
                        style: secondaryTextStyle(color: primaryColor),
                      ),
                    ),
                  ),
                12.height,
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _fieldLabel(languages.lblUgcWaterMl),
                          AppTextField(
                            controller: d.waterCont,
                            textFieldType: TextFieldType.PHONE,
                            keyboardType: TextInputType.number,
                            decoration: defaultInputDecoration(
                              context,
                              hint: languages.lblUgcWaterMl,
                            ),
                          ),
                        ],
                      ),
                    ),
                    10.width,
                    Expanded(
                      child: Column(
                        children: [
                          _fieldLabel(languages.lblUgcSteps),
                          AppTextField(
                            controller: d.stepsCont,
                            textFieldType: TextFieldType.PHONE,
                            keyboardType: TextInputType.number,
                            decoration: defaultInputDecoration(
                              context,
                              hint: languages.lblUgcSteps,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                16.height,
                Row(
                  children: [
                    Text(
                      languages.lblUgcMealsSection,
                      style: boldTextStyle(size: 14),
                    ).expand(),
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => d.meals.add(_MealDraft())),
                      icon: const Icon(Icons.add, size: 16, color: primaryColor),
                      label: Text(
                        languages.lblUgcAddMeal,
                        style: boldTextStyle(size: 12, color: primaryColor),
                      ),
                    ),
                  ],
                ),
                ...List.generate(d.meals.length, (mi) => _mealCard(d, mi)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      appBar: appBarWidget(
        isEdit ? languages.lblEdit : languages.lblUgcCreateProgram,
        context: context,
        color: isDark ? darkScaffoldBg : lightScaffoldColor,
      ),
      body: Stack(
        children: [
          if (loadingLists)
            const Loader().center()
          else
            Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  children: [
                    _sectionCard(
                      title: languages.lblUgcProgramInfo,
                      children: [
                        _fieldLabel(languages.lblName),
                        AppTextField(
                          controller: nameCont,
                          textFieldType: TextFieldType.NAME,
                          decoration: defaultInputDecoration(
                            context,
                            hint: languages.lblName,
                          ),
                        ),
                        12.height,
                        _fieldLabel(languages.lblUgcObjective),
                        AppTextField(
                          controller: objectiveCont,
                          textFieldType: TextFieldType.MULTILINE,
                          minLines: 2,
                          maxLines: 4,
                          decoration: defaultInputDecoration(
                            context,
                            hint: languages.lblUgcObjective,
                          ),
                        ),
                        12.height,
                        _fieldLabel(languages.lblUgcWeeks),
                        AppTextField(
                          controller: weeksCont,
                          textFieldType: TextFieldType.PHONE,
                          keyboardType: TextInputType.number,
                          decoration: defaultInputDecoration(
                            context,
                            hint: languages.lblUgcWeeks,
                          ),
                        ),
                        12.height,
                        _fieldLabel(languages.lblUgcFrequency),
                        Row(
                          children: [
                            _freqChip('daily', languages.lblUgcFreqDaily),
                            8.width,
                            _freqChip('weekly', languages.lblUgcFreqWeekly),
                            8.width,
                            _freqChip('custom', languages.lblUgcFreqCustom),
                          ],
                        ),
                        if (frequency != 'custom') ...[
                          12.height,
                          _fieldLabel(languages.lblUgcStartDate),
                          AppTextField(
                            controller: startDateCont,
                            textFieldType: TextFieldType.OTHER,
                            readOnly: true,
                            onTap: _pickStartDate,
                            decoration: defaultInputDecoration(
                              context,
                              hint: languages.lblUgcStartDate,
                            ).copyWith(
                              suffixIcon: const Icon(
                                Icons.calendar_month_rounded,
                                color: primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              languages.lblUgcDays,
                              style: boldTextStyle(size: 16),
                            ),
                            2.height,
                            Text(_daysHint, style: secondaryTextStyle(size: 11)),
                          ],
                        ).expand(),
                        if (frequency != 'daily')
                          Material(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                setState(() {
                                  days.add(
                                    _DayDraft(
                                      type: 'workout',
                                      dayOfWeek: (days.length % 7) + 1,
                                    ),
                                  );
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.add,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    4.width,
                                    Text(
                                      languages.lblAdd,
                                      style: boldTextStyle(
                                        color: Colors.white,
                                        size: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    12.height,
                    ...List.generate(days.length, _dayCard),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: AppButton(
                text: languages.lblSave,
                color: primaryColor,
                width: context.width(),
                height: 42,
                elevation: 0,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onTap: loadingLists ? null : _save,
              ),
            ),
          ),
          Observer(
            builder: (_) =>
                const Loader().center().visible(appStore.isLoading),
          ),
        ],
      ),
    );
  }
}

class _DayDraft {
  String type;
  int dayOfWeek;
  int? workoutId;
  int? dietId;
  bool useCustomExercises;
  late TextEditingController dateCont;
  late TextEditingController waterCont;
  late TextEditingController stepsCont;
  final List<_MealDraft> meals = [];
  final List<_ExerciseDraft> customExercises = [];

  _DayDraft({
    required this.type,
    this.dayOfWeek = 1,
    String? specificDate,
    this.workoutId,
    this.dietId,
    this.useCustomExercises = false,
    int? water,
    int? steps,
    List<_MealDraft>? initialMeals,
    List<_ExerciseDraft>? initialExercises,
  }) {
    dateCont = TextEditingController(text: specificDate ?? '');
    waterCont = TextEditingController(text: '${water ?? 3000}');
    stepsCont = TextEditingController(text: '${steps ?? 10000}');
    if (initialMeals != null) meals.addAll(initialMeals);
    if (initialExercises != null) customExercises.addAll(initialExercises);
  }

  factory _DayDraft.fromModel(UgcProgramDay d) {
    final bool custom = (d.exercises?.isNotEmpty ?? false);
    return _DayDraft(
      type: d.type ?? 'workout',
      dayOfWeek: d.dayOfWeek ?? 1,
      specificDate: d.specificDate,
      workoutId: d.workoutId,
      dietId: d.dietId,
      useCustomExercises: custom,
      water: d.waterGoalMl,
      steps: d.stepsGoal,
      initialMeals: (d.dailyMails ?? []).map(_MealDraft.fromModel).toList(),
      initialExercises:
          (d.exercises ?? []).map(_ExerciseDraft.fromModel).toList(),
    );
  }

  Map<String, dynamic> toJson({required String frequency}) {
    final Map<String, dynamic> data = {
      'type': type,
      'water_goal_ml': int.tryParse(waterCont.text.trim()),
      'steps_goal': int.tryParse(stepsCont.text.trim()),
    };
    if (dietId != null) data['diet_id'] = dietId;

    if (type != 'rest') {
      if (useCustomExercises) {
        final List<Map<String, dynamic>> exJson = customExercises
            .map((e) => e.toJson())
            .where((e) => e['exercise_id'] != null)
            .toList();
        if (exJson.isNotEmpty) data['exercises'] = exJson;
      } else if (workoutId != null) {
        data['workout_id'] = workoutId;
      }
    }

    if (frequency == 'weekly') {
      data['day_of_week'] = dayOfWeek;
    } else if (frequency == 'custom') {
      data['specific_date'] = dateCont.text.trim();
    }

    final List<Map<String, dynamic>> mealJson =
        meals.map((e) => e.toJson()).where((m) {
      final hasTitle = (m['title']?.toString() ?? '').trim().isNotEmpty;
      final hasDiets = (m['diet_ids'] as List?)?.isNotEmpty == true;
      final hasNew = (m['new_diets'] as List?)?.isNotEmpty == true;
      return hasTitle || hasDiets || hasNew;
    }).toList();
    if (mealJson.isNotEmpty) {
      data['daily_mails'] = mealJson;
    }
    return data;
  }

  void dispose() {
    dateCont.dispose();
    waterCont.dispose();
    stepsCont.dispose();
    for (final m in meals) {
      m.dispose();
    }
    for (final e in customExercises) {
      e.dispose();
    }
  }
}

class _ExerciseDraft {
  int? exerciseId;
  final List<_SetDraft> sets;

  _ExerciseDraft({this.exerciseId, List<_SetDraft>? initialSets})
      : sets = initialSets ?? [_SetDraft()];

  factory _ExerciseDraft.fromModel(UgcWorkoutExercise e) => _ExerciseDraft(
        exerciseId: e.exerciseId,
        initialSets: (e.sets == null || e.sets!.isEmpty)
            ? [_SetDraft()]
            : e.sets!
                .map(
                  (s) => _SetDraft(
                    reps: s.reps?.toString(),
                    weight: s.weight?.toString(),
                  ),
                )
                .toList(),
      );

  Map<String, dynamic> toJson() => {
        'exercise_id': exerciseId,
        'sets': sets.map((s) => s.toJson()).toList(),
      };

  void dispose() {
    for (final s in sets) {
      s.dispose();
    }
  }
}

class _SetDraft {
  late TextEditingController repsCont;
  late TextEditingController weightCont;

  _SetDraft({String? reps, String? weight}) {
    repsCont = TextEditingController(text: reps ?? '10');
    weightCont = TextEditingController(text: weight ?? '0');
  }

  Map<String, dynamic> toJson() => {
        'reps': int.tryParse(repsCont.text.trim()) ?? 0,
        'weight': num.tryParse(weightCont.text.trim()) ?? 0,
      };

  void dispose() {
    repsCont.dispose();
    weightCont.dispose();
  }
}

class _MealDraft {
  late TextEditingController titleCont;
  late TextEditingController timeCont;
  final List<int> dietIds = [];
  final List<_NewDietDraft> newDiets = [];

  _MealDraft({
    String? title,
    String? time,
    List<int>? ids,
    List<_NewDietDraft>? news,
  }) {
    titleCont = TextEditingController(text: title ?? '');
    timeCont = TextEditingController(text: time ?? '08:00');
    if (ids != null) dietIds.addAll(ids);
    if (news != null) newDiets.addAll(news);
  }

  factory _MealDraft.fromModel(UgcDailyMeal m) => _MealDraft(
        title: m.title,
        time: m.time,
        ids: m.dietIds,
        news: (m.newDiets ?? []).map(_NewDietDraft.fromModel).toList(),
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'title': titleCont.text.trim(),
      'time': timeCont.text.trim(),
    };
    if (dietIds.isNotEmpty) data['diet_ids'] = List<int>.from(dietIds);
    final List<Map<String, dynamic>> news = newDiets
        .map((e) => e.toJson())
        .where((e) => (e['title']?.toString() ?? '').trim().isNotEmpty)
        .toList();
    if (news.isNotEmpty) data['new_diets'] = news;
    return data;
  }

  void dispose() {
    titleCont.dispose();
    timeCont.dispose();
    for (final n in newDiets) {
      n.dispose();
    }
  }
}

class _NewDietDraft {
  late TextEditingController titleCont;
  late TextEditingController calCont;
  late TextEditingController proteinCont;
  late TextEditingController carbsCont;
  late TextEditingController fatCont;
  late TextEditingController descCont;
  late TextEditingController ingredientsCont;

  _NewDietDraft({
    String? title,
    String? cal,
    String? protein,
    String? carbs,
    String? fat,
    String? description,
    String? ingredients,
  }) {
    titleCont = TextEditingController(text: title ?? '');
    calCont = TextEditingController(text: cal ?? '');
    proteinCont = TextEditingController(text: protein ?? '');
    carbsCont = TextEditingController(text: carbs ?? '');
    fatCont = TextEditingController(text: fat ?? '');
    descCont = TextEditingController(text: description ?? '');
    ingredientsCont = TextEditingController(text: ingredients ?? '');
  }

  factory _NewDietDraft.fromModel(UgcNewDiet d) => _NewDietDraft(
        title: d.title,
        cal: d.calories?.toString(),
        protein: d.protein?.toString(),
        carbs: d.carbs?.toString(),
        fat: d.fat?.toString(),
        description: d.description,
        ingredients: d.ingredients,
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {'title': titleCont.text.trim()};
    final num? cal = num.tryParse(calCont.text.trim());
    final num? protein = num.tryParse(proteinCont.text.trim());
    final num? carbs = num.tryParse(carbsCont.text.trim());
    final num? fat = num.tryParse(fatCont.text.trim());
    if (cal != null) data['calories'] = cal;
    if (protein != null) data['protein'] = protein;
    if (carbs != null) data['carbs'] = carbs;
    if (fat != null) data['fat'] = fat;
    if (descCont.text.trim().isNotEmpty) {
      data['description'] = descCont.text.trim();
    }
    if (ingredientsCont.text.trim().isNotEmpty) {
      data['ingredients'] = ingredientsCont.text.trim();
    }
    return data;
  }

  void dispose() {
    titleCont.dispose();
    calCont.dispose();
    proteinCont.dispose();
    carbsCont.dispose();
    fatCont.dispose();
    descCont.dispose();
    ingredientsCont.dispose();
  }
}
