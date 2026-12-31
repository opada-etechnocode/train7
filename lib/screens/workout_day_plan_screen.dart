import '../utils/shared_import.dart';

/// Day view: sections → exercises → sets, with video + complete.
class WorkoutDayPlanScreen extends StatefulWidget {
  final Workoutday day;
  final int workoutId;
  final String? workoutTitle;

  const WorkoutDayPlanScreen({
    super.key,
    required this.day,
    required this.workoutId,
    this.workoutTitle,
  });

  @override
  State<WorkoutDayPlanScreen> createState() => _WorkoutDayPlanScreenState();
}

class _WorkoutDayPlanScreenState extends State<WorkoutDayPlanScreen> {
  late Workoutday _day;
  final Set<int> _completing = {};

  @override
  void initState() {
    super.initState();
    _day = widget.day;
  }

  Future<void> _toggleComplete(WorkoutSectionExercise ex) async {
    final int? exerciseId = ex.exerciseId ?? ex.id;
    if (exerciseId == null || _day.id == null) return;
    if (_completing.contains(exerciseId)) return;
    setState(() => _completing.add(exerciseId));
    final bool markDone = !(ex.isCompleted ?? false);
    try {
      final Map<String, dynamic> req = {
        'exercise_id': exerciseId,
        'workout_id': widget.workoutId,
        'workout_day_id': _day.id,
        if (!markDone) 'status': 'incomplete',
      };
      await storeUserWorkoutExercise(req);
      setState(() => ex.isCompleted = markDone);
    } catch (e) {
      toast(e.toString());
    }
    if (mounted) setState(() => _completing.remove(exerciseId));
  }

  void _openVideo(WorkoutSectionExercise ex) {
    final String url = ex.videoUrl.validate();
    if (url.isEmpty) {
      final int? id = ex.exerciseId;
      if (id != null) {
        ExerciseDetailScreen(
          mExerciseId: id,
          mExerciseName: ex.title,
        ).launch<void>(context);
      }
      return;
    }
    ChewieScreen(url: url, image: ex.image).launch<void>(context);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    final bool isAr = appStore.selectedLanguageCode == 'ar';
    final List<WorkoutSection> sections = _day.sections ?? [];

    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      appBar: appBarWidget(
        _day.displayName(isAr: isAr),
        context: context,
      ),
      body: _day.isRestDay
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.hotel_rounded, size: 56, color: primaryColor),
                  12.height,
                  Text(languages.lblUgcRestDay, style: boldTextStyle(size: 18)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (widget.workoutTitle.validate().isNotEmpty)
                  Text(widget.workoutTitle!, style: secondaryTextStyle()),
                if (_day.weekday.validate().isNotEmpty) ...[
                  4.height,
                  Text(_day.weekday!, style: secondaryTextStyle(size: 12)),
                ],
                14.height,
                if (sections.isEmpty)
                  NoDataScreen(mTitle: languages.lblNoFoundData)
                else
                  ...sections.map((s) => _sectionCard(s, isDark)),
              ],
            ),
    );
  }

  Widget _sectionCard(WorkoutSection section, bool isDark) {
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
                  section.title.validate(value: languages.lblExercises),
                  style: boldTextStyle(size: 15),
                ),
                6.height,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (section.sets != null)
                      _miniChip('${section.sets} ${languages.lblUgcSet}'),
                    if (section.reps.validate().isNotEmpty)
                      _miniChip('${languages.lblUgcReps}: ${section.reps}'),
                    if (section.rest.validate().isNotEmpty)
                      _miniChip('${languages.lblRest}: ${section.rest}'),
                    if (section.time.validate().isNotEmpty)
                      _miniChip('${languages.lblTime}: ${section.time}'),
                    if (section.technique.validate().isNotEmpty)
                      _miniChip(section.technique!),
                  ],
                ),
                if (section.notes.validate().isNotEmpty) ...[
                  6.height,
                  Text(section.notes!, style: secondaryTextStyle(size: 12)),
                ],
              ],
            ),
          ),
          ...(section.exercises ?? []).map((ex) => _exerciseTile(ex, isDark)),
        ],
      ),
    );
  }

  Widget _exerciseTile(WorkoutSectionExercise ex, bool isDark) {
    final bool done = ex.isCompleted == true;
    final int? keyId = ex.exerciseId ?? ex.id;
    final bool busy = keyId != null && _completing.contains(keyId);
    final String setsLine = (ex.sets ?? [])
        .map((s) {
          final parts = <String>[];
          if (s.reps.validate().isNotEmpty) {
            parts.add('${s.reps}${s.maxReps.validate().isNotEmpty ? '-${s.maxReps}' : ''} ${languages.lblUgcReps}');
          }
          if (s.weight.validate().isNotEmpty && s.weight != '0') {
            parts.add('${s.weight} ${languages.lblUgcWeight}');
          }
          if (s.time.validate().isNotEmpty) parts.add('${s.time}s');
          if (s.rest.validate().isNotEmpty) {
            parts.add('${languages.lblRest} ${s.rest}');
          }
          return parts.join(' · ');
        })
        .where((e) => e.isNotEmpty)
        .join('\n');

    return InkWell(
      onTap: () => _openVideo(ex),
      child: Container(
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
              child: Stack(
                alignment: Alignment.center,
                children: [
                  cachedImage(
                    ex.image,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                  ),
                  if (ex.videoUrl.validate().isNotEmpty)
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
            12.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ex.title.validate(),
                    style: boldTextStyle(size: 14),
                    maxLines: 2,
                  ),
                  if (ex.reps.validate().isNotEmpty ||
                      ex.rest.validate().isNotEmpty) ...[
                    4.height,
                    Text(
                      [
                        if (ex.reps.validate().isNotEmpty)
                          '${languages.lblUgcReps}: ${ex.reps}',
                        if (ex.rest.validate().isNotEmpty)
                          '${languages.lblRest}: ${ex.rest}',
                        if (ex.setsCount != null)
                          '${ex.setsCount} ${languages.lblUgcSet}',
                      ].join(' · '),
                      style: secondaryTextStyle(size: 12),
                    ),
                  ],
                  if (setsLine.isNotEmpty) ...[
                    6.height,
                    Text(setsLine, style: secondaryTextStyle(size: 11)),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: busy ? null : () => _toggleComplete(ex),
              icon: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      done
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      color: done ? Colors.green : Colors.grey,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniChip(String text) => Container(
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
