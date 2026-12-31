import '../utils/shared_import.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final int? id;
  final void Function(int status)? onCall;
  final WorkoutDetailModel? mWorkoutModel;

  const WorkoutDetailScreen({
    super.key,
    this.id,
    this.mWorkoutModel,
    this.onCall,
  });

  @override
  _WorkoutDetailScreenState createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  WorkoutDetailModel? mWorkoutDetailModel;
  List<WorkoutWeek> _weeks = [];
  List<Workoutday> _flatDays = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    if (userStore.adsBannerDetailShowAdsOnWorkoutDetail == 1) {
      loadInterstitialAds();
    }
    setState(() => _loading = true);
    try {
      final WorkoutDetailResponse value =
          await getWorkoutDetailApi(widget.id.validate());
      if (!mounted) return;
      setState(() {
        mWorkoutDetailModel = value.data ?? widget.mWorkoutModel;
        _weeks = value.weeks ?? [];
        _flatDays = value.allDays;
        _loading = false;
      });
    } catch (e) {
      log('workout-detail: $e');
      if (!mounted) return;
      setState(() {
        mWorkoutDetailModel = widget.mWorkoutModel;
        _loading = false;
      });
      toast(e.toString());
    }
  }

  @override
  void dispose() {
    if (userStore.adsBannerDetailShowAdsOnWorkoutDetail == 1) {
      showInterstitialAds();
    }
    super.dispose();
  }

  Future<void> setWorkout(int? id) async {
    appStore.setLoading(true);
    final Map<String, dynamic> req = {"workout_id": id};
    await setWorkoutFavApi(req)
        .then((value) {
          toast(value.message);
          appStore.setLoading(false);
          if (mWorkoutDetailModel?.isFavourite == 1) {
            mWorkoutDetailModel?.isFavourite = 0;
          } else {
            mWorkoutDetailModel?.isFavourite = 1;
          }
          widget.onCall?.call(mWorkoutDetailModel?.isFavourite ?? 0);
          setState(() {});
        })
        .catchError((Object e) {
          appStore.setLoading(false);
        });
  }

  void _openDay(Workoutday day) {
    WorkoutDayPlanScreen(
      day: day,
      workoutId: mWorkoutDetailModel?.id ?? widget.id ?? 0,
      workoutTitle: mWorkoutDetailModel?.title,
    ).launch<void>(context);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    final bool isAr = appStore.selectedLanguageCode == 'ar';
    final WorkoutDetailModel? w = mWorkoutDetailModel;

    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      body: _loading
          ? const Loader().center()
          : NestedScrollView(
              headerSliverBuilder: (context, inner) => [
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  backgroundColor: isDark ? darkScaffoldBg : Colors.white,
                  leading: IconButton(
                    icon: Icon(
                      isAr
                          ? MaterialIcons.arrow_forward_ios
                          : Octicons.chevron_left,
                      color: primaryColor,
                    ),
                    onPressed: () => finish(context),
                  ),
                  actions: [
                    if (userStore.isLoggedIn)
                      IconButton(
                        tooltip: languages.lblTrainerChat,
                        onPressed: () {
                          TrainerChatScreen(
                            planType: 'workout',
                            planId: w?.id ?? widget.id,
                          ).launch<void>(context);
                        },
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: primaryColor,
                        ),
                      ),
                    IconButton(
                      onPressed: () => setWorkout(w?.id ?? widget.id),
                      icon: Icon(
                        w?.isFavourite == 1
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: primaryColor,
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        cachedImage(
                          w?.workoutImage,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.1),
                                Colors.black.withValues(alpha: 0.65),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: Text(
                            w?.title.validate() ?? '',
                            style: boldTextStyle(size: 22, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              body: RefreshIndicator(
                onRefresh: init,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    if (w != null) ...[
                      ProgramKindBadges(meta: w.meta),
                      10.height,
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (w.levelTitle.validate().isNotEmpty)
                            _infoChip(Icons.stairs, w.levelTitle!),
                          if (w.planType.validate().isNotEmpty)
                            _infoChip(Icons.fitness_center, w.planType!),
                          if (w.workoutTypeTitle.validate().isNotEmpty)
                            _infoChip(Icons.category, w.workoutTypeTitle!),
                          if (w.endsAt.validate().isNotEmpty)
                            _infoChip(Icons.event, w.endsAt!),
                        ],
                      ),
                      if (w.description.validate().isNotEmpty) ...[
                        12.height,
                        Text(w.description!, style: secondaryTextStyle()),
                      ],
                      18.height,
                    ],
                    Text(languages.lblProgramDays, style: boldTextStyle(size: 16)),
                    10.height,
                    if (_weeks.isNotEmpty)
                      ..._weeks.map((week) => _weekBlock(week, isAr, isDark))
                    else if (_flatDays.isNotEmpty)
                      ..._flatDays.map((d) => _dayTile(d, isAr, isDark))
                    else
                      NoDataScreen(mTitle: languages.lblNoFoundData),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _weekBlock(WorkoutWeek week, bool isAr, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          week.weekName.validate(
            value: '${languages.lblUgcWeeks} ${week.weekNumber ?? ''}',
          ),
          style: boldTextStyle(size: 15, color: primaryColor),
        ),
        8.height,
        ...(week.days ?? []).map((d) => _dayTile(d, isAr, isDark)),
        12.height,
      ],
    );
  }

  Widget _dayTile(Workoutday day, bool isAr, bool isDark) {
    final int sectionsCount = day.sections?.length ?? 0;
    return InkWell(
      onTap: () => _openDay(day),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? darkCardColor : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : lightDividerColor,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                day.isRestDay
                    ? Icons.hotel_rounded
                    : Icons.fitness_center_rounded,
                color: primaryColor,
              ),
            ),
            12.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.displayName(isAr: isAr),
                    style: boldTextStyle(size: 14),
                  ),
                  4.height,
                  Text(
                    day.isRestDay
                        ? languages.lblUgcRestDay
                        : (day.weekday.validate().isNotEmpty
                            ? '${day.weekday} · $sectionsCount ${languages.lblExercises}'
                            : '$sectionsCount ${languages.lblExercises}'),
                    style: secondaryTextStyle(size: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: primaryColor),
            4.width,
            Text(
              text,
              style: secondaryTextStyle(size: 11, color: primaryColor),
            ),
          ],
        ),
      );
}
