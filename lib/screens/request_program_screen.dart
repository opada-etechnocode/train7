import '../utils/shared_import.dart';

/// Subscribed client requests a workout/diet plan within package limits.
class RequestProgramScreen extends StatefulWidget {
  const RequestProgramScreen({super.key});

  @override
  State<RequestProgramScreen> createState() => _RequestProgramScreenState();
}

class _RequestProgramScreenState extends State<RequestProgramScreen> {
  bool _loading = true;
  bool _sending = false;
  int _assignedWorkouts = 0;
  int _assignedDiets = 0;
  ProgramModel? _package;
  final TextEditingController _notes = TextEditingController();

  int? get _workoutLimit =>
      _package?.workoutProgramsLimit ??
      userStore.subscriptionDetail?.subscriptionPlan?.programData
          ?.workoutProgramsLimit;

  int? get _dietLimit =>
      _package?.dietProgramsLimit ??
      userStore.subscriptionDetail?.subscriptionPlan?.programData
          ?.dietProgramsLimit;

  String get _packageName =>
      _package?.name.validate() ??
      userStore.subscriptionDetail?.subscriptionPlan?.programName
          .validate(value: languages.lblMySubscription) ??
      languages.lblMySubscription;

  bool get _canRequestWorkout =>
      hasActiveSubscription &&
      (_workoutLimit == null || _assignedWorkouts < _workoutLimit!);

  bool get _canRequestDiet =>
      hasActiveSubscription &&
      (_dietLimit == null || _assignedDiets < _dietLimit!);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      if (userStore.isLoggedIn) {
        await getUSerDetail(context, userStore.userId);
      }
      final int? packageId =
          userStore.subscriptionDetail?.subscriptionPlan?.programId;
      final List<Future<void>> tasks = [
        getWorkoutListApi(false, true).then((r) {
          _assignedWorkouts = r.pagination?.totalItems ?? r.data?.length ?? 0;
        }),
        getDietApi('no', false, isAssign: true).then((r) {
          _assignedDiets = r.pagination?.totalItems ?? r.data?.length ?? 0;
        }),
        if (packageId != null)
          getPrograms().then((res) {
            final List<ProgramModel> matches = (res.data ?? [])
                .where((p) => p.id == packageId)
                .toList();
            if (matches.isNotEmpty) _package = matches.first;
          }),
      ];
      await Future.wait(tasks);
    } on Object catch (e) {
      log('request-program load: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  String _limitText(int used, int? limit) {
    if (limit == null) return '$used / ∞';
    return '$used / $limit';
  }

  Future<void> _request(String planType) async {
    if (_sending) return;
    if (!hasActiveSubscription) {
      toast(languages.lblNeedSubscription);
      openMonetizationEntry(context);
      return;
    }
    if (planType == 'workout' && !_canRequestWorkout) {
      toast(languages.lblProgramLimitReached);
      return;
    }
    if (planType == 'diet' && !_canRequestDiet) {
      toast(languages.lblProgramLimitReached);
      return;
    }

    setState(() => _sending = true);
    final String label = planType == 'workout'
        ? languages.lblWorkouts
        : languages.lblDiet;
    final String notes = _notes.text.trim();
    final String body = notes.isEmpty
        ? languages.lblProgramRequestDefaultMsg(label)
        : '${languages.lblProgramRequestDefaultMsg(label)}\n$notes';

    try {
      // Preferred dedicated endpoint when available on server.
      try {
        await requestProgramApi({
          'plan_type': planType,
          'notes': notes,
          'package_id':
              userStore.subscriptionDetail?.subscriptionPlan?.programId,
        });
      } on Object catch (_) {
        // Fallback: notify trainer via chat (visible in admin conversation).
        await sendTrainerChatApi({
          'body': body,
          'plan_type': planType,
        });
      }
      toast(languages.lblProgramRequestSent);
      _notes.clear();
      if (mounted) {
        TrainerChatScreen(planType: planType).launch<void>(context);
      }
    } on Object catch (e) {
      toast(e.toString());
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      appBar: appBarWidget(languages.lblRequestProgram, context: context),
      body: _loading
          ? const Loader().center()
          : !hasActiveSubscription
              ? _needSub()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    children: [
                      Text(_packageName, style: boldTextStyle(size: 18)),
                      6.height,
                      Text(
                        languages.lblRequestProgramSubtitle,
                        style: secondaryTextStyle(),
                      ),
                      16.height,
                      _limitCard(
                        icon: Icons.fitness_center_rounded,
                        title: languages.lblWorkoutProgramsLimit,
                        used: _assignedWorkouts,
                        limit: _workoutLimit,
                        canRequest: _canRequestWorkout,
                        onRequest: () => _request('workout'),
                      ),
                      12.height,
                      _limitCard(
                        icon: Icons.restaurant_menu_rounded,
                        title: languages.lblDietProgramsLimit,
                        used: _assignedDiets,
                        limit: _dietLimit,
                        canRequest: _canRequestDiet,
                        onRequest: () => _request('diet'),
                      ),
                      20.height,
                      Text(
                        languages.lblRequestNotesOptional,
                        style: boldTextStyle(size: 14),
                      ),
                      8.height,
                      AppTextField(
                        controller: _notes,
                        textFieldType: TextFieldType.MULTILINE,
                        minLines: 2,
                        maxLines: 4,
                        decoration: defaultInputDecoration(
                          context,
                          hint: languages.lblRequestNotesHint,
                        ),
                      ),
                      if (_sending) ...[
                        20.height,
                        const Loader().center(),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _needSub() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                languages.lblNeedSubscription,
                style: boldTextStyle(size: 16),
                textAlign: TextAlign.center,
              ),
              16.height,
              AppButton(
                text: languages.lblSubscriptionPlans,
                color: primaryColor,
                onTap: () => openMonetizationEntry(context),
              ),
            ],
          ),
        ),
      );

  Widget _limitCard({
    required IconData icon,
    required String title,
    required int used,
    required int? limit,
    required bool canRequest,
    required VoidCallback onRequest,
  }) {
    final bool isDark = appStore.isDarkMode;
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: primaryColor),
              ),
              12.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: boldTextStyle(size: 15)),
                    4.height,
                    Text(
                      '${languages.lblUsedOfLimit}: ${_limitText(used, limit)}',
                      style: secondaryTextStyle(size: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          14.height,
          AppButton(
            text: canRequest
                ? languages.lblRequestNow
                : languages.lblProgramLimitReached,
            width: context.width(),
            color: canRequest
                ? primaryColor
                : Colors.grey.withValues(alpha: 0.35),
            textColor: canRequest ? Colors.white : Colors.black54,
            enabled: canRequest && !_sending,
            onTap: canRequest ? onRequest : null,
          ),
        ],
      ),
    );
  }
}
