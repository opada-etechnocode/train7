import '../utils/shared_import.dart';

class CheckInPendingScreen extends StatefulWidget {
  /// Optional filter: `workout` | `diet`
  final String? planType;

  const CheckInPendingScreen({super.key, this.planType});

  @override
  State<CheckInPendingScreen> createState() => _CheckInPendingScreenState();
}

class _CheckInPendingScreenState extends State<CheckInPendingScreen> {
  bool _loading = true;
  List<CheckInSchedule> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final CheckInPendingResponse res = await getCheckInPendingApi();
      if (!mounted) return;
      final List<CheckInSchedule> all = res.data ?? [];
      setState(() {
        _items = widget.planType == null
            ? all
            : all
                .where(
                  (e) =>
                      (e.planType ?? '').toLowerCase() ==
                      widget.planType!.toLowerCase(),
                )
                .toList();
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(languages.lblCheckInPending, context: context),
      body: _loading
          ? const Loader().center()
          : _items.isEmpty
              ? NoDataScreen(mTitle: languages.lblNoCheckIn).center()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => 10.height,
                    itemBuilder: (_, i) {
                      final CheckInSchedule s = _items[i];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: radius(12),
                          side: BorderSide(color: context.dividerColor),
                        ),
                        title: Text(
                          s.checkIn?.name.validate(
                                value: languages.lblCheckIn,
                              ) ??
                              languages.lblCheckIn,
                          style: boldTextStyle(),
                        ),
                        subtitle: Text(
                          '${s.planType.validate()} · ${s.dueAt.validate()}\n'
                          '${languages.lblCheckInEveryDays} ${s.everyDays ?? '-'} ${languages.lblDaysUnit}',
                          style: secondaryTextStyle(size: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final bool? done =
                              await CheckInFormScreen(scheduleId: s.id!)
                                  .launch<bool>(context);
                          if (done == true) _load();
                        },
                      );
                    },
                  ),
                ),
    );
  }
}

class CheckInFormScreen extends StatefulWidget {
  final int scheduleId;
  final bool isPlanEnd;

  const CheckInFormScreen({
    super.key,
    required this.scheduleId,
    this.isPlanEnd = false,
  });

  @override
  State<CheckInFormScreen> createState() => _CheckInFormScreenState();
}

class _CheckInFormScreenState extends State<CheckInFormScreen> {
  bool _loading = true;
  bool _submitting = false;
  CheckInSchedule? _schedule;
  final Map<int, TextEditingController> _textAnswers = {};
  final Map<int, String> _choiceAnswers = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _textAnswers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final CheckInDetailResponse res =
          await getCheckInDetailApi(widget.scheduleId);
      if (!mounted) return;
      setState(() {
        _schedule = res.data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(e.toString());
    }
  }

  TextEditingController _controllerFor(int questionId) {
    return _textAnswers.putIfAbsent(
      questionId,
      () => TextEditingController(),
    );
  }

  Future<void> _submit() async {
    if (_schedule == null || _submitting) return;
    final List<Map<String, dynamic>> answers = [];
    for (final CheckInForm form in _schedule!.checkIn?.forms ?? []) {
      for (final CheckInQuestion q in form.questions ?? []) {
        final int qid = q.id ?? 0;
        String answer = '';
        if (q.hasOptions) {
          answer = _choiceAnswers[qid] ?? '';
        } else {
          answer = _controllerFor(qid).text.trim();
        }
        if (answer.isEmpty) {
          toast(errorThisFieldRequired);
          return;
        }
        answers.add({
          'question_id': qid,
          'form_id': form.id,
          'answer': answer,
        });
      }
    }

    setState(() => _submitting = true);
    try {
      await submitCheckInApi({
        'schedule_id': widget.scheduleId,
        'answers': answers,
      });
      toast(languages.lblCheckInSuccess);
      if (mounted) finish(context, true);
    } catch (e) {
      toast(e.toString());
    }
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      appBar: appBarWidget(
        widget.isPlanEnd ? languages.lblPlanEnd : languages.lblCheckIn,
        context: context,
      ),
      body: _loading
          ? const Loader().center()
          : _schedule == null
              ? NoDataScreen(mTitle: languages.lblNoCheckIn).center()
              : Stack(
                  children: [
                    ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      children: [
                        if (widget.isPlanEnd) ...[
                          Text(
                            languages.lblPlanEndSubtitle,
                            style: secondaryTextStyle(),
                          ),
                          16.height,
                        ],
                        Text(
                          _schedule!.checkIn?.name.validate(
                                value: languages.lblCheckIn,
                              ) ??
                              languages.lblCheckIn,
                          style: boldTextStyle(size: 18),
                        ),
                        6.height,
                        Text(
                          '${_schedule!.planType.validate()} · ${_schedule!.dueAt.validate()}',
                          style: secondaryTextStyle(size: 12),
                        ),
                        16.height,
                        ...(_schedule!.checkIn?.forms ?? []).expand((form) {
                          return [
                            Text(
                              form.name.validate(),
                              style: boldTextStyle(size: 15),
                            ),
                            10.height,
                            ...(form.questions ?? []).map((q) {
                              final int qid = q.id ?? 0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      q.title.validate(),
                                      style: primaryTextStyle(size: 14),
                                    ),
                                    8.height,
                                    if (q.hasOptions)
                                      Wrap(
                                        spacing: 8,
                                        children: q.options!.map((opt) {
                                          final bool selected =
                                              _choiceAnswers[qid] == opt;
                                          return ChoiceChip(
                                            selected: selected,
                                            label: Text(opt),
                                            selectedColor: primaryColor,
                                            labelStyle: primaryTextStyle(
                                              color: selected
                                                  ? Colors.white
                                                  : null,
                                            ),
                                            onSelected: (_) {
                                              setState(
                                                () => _choiceAnswers[qid] = opt,
                                              );
                                            },
                                          );
                                        }).toList(),
                                      )
                                    else
                                      AppTextField(
                                        controller: _controllerFor(qid),
                                        textFieldType: q.isNumber
                                            ? TextFieldType.PHONE
                                            : TextFieldType.MULTILINE,
                                        keyboardType: q.isNumber
                                            ? TextInputType.number
                                            : TextInputType.multiline,
                                        minLines: q.isNumber ? 1 : 2,
                                        maxLines: q.isNumber ? 1 : 4,
                                        decoration: defaultInputDecoration(
                                          context,
                                          hint: q.title.validate(),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            }),
                            12.height,
                          ];
                        }),
                      ],
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: SafeArea(
                        child: AppButton(
                          text: languages.lblCheckInSubmit,
                          color: primaryColor,
                          width: context.width(),
                          onTap: _submitting ? null : _submit,
                        ),
                      ),
                    ),
                    if (_submitting) const Loader().center(),
                  ],
                ),
    );
  }
}

class CheckInHistoryScreen extends StatefulWidget {
  /// Optional filter: `workout` | `diet`
  final String? planType;

  const CheckInHistoryScreen({super.key, this.planType});

  @override
  State<CheckInHistoryScreen> createState() => _CheckInHistoryScreenState();
}

class _CheckInHistoryScreenState extends State<CheckInHistoryScreen> {
  bool _loading = true;
  List<CheckInSchedule> _items = [];
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final CheckInPendingResponse res = await getCheckInHistoryApi(
        status: _status,
        planType: widget.planType,
      );
      if (!mounted) return;
      setState(() {
        _items = res.data ?? [];
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(languages.lblCheckInHistory, context: context),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                _filterChip(null, languages.lblAll),
                8.width,
                _filterChip('upcoming', 'upcoming'),
                8.width,
                _filterChip('submitted', 'submitted'),
                8.width,
                _filterChip('unsubmitted', 'unsubmitted'),
              ],
            ),
          ),
          8.height,
          Expanded(
            child: _loading
                ? const Loader().center()
                : _items.isEmpty
                    ? NoDataScreen(mTitle: languages.lblNoCheckIn).center()
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => 10.height,
                          itemBuilder: (_, i) {
                            final CheckInSchedule s = _items[i];
                            return ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: radius(12),
                                side: BorderSide(color: context.dividerColor),
                              ),
                              title: Text(
                                s.checkIn?.name.validate(
                                      value: languages.lblCheckIn,
                                    ) ??
                                    languages.lblCheckIn,
                                style: boldTextStyle(),
                              ),
                              subtitle: Text(
                                '${s.status.validate()} · ${s.planType.validate()}\n'
                                '${s.dueAt.validate()}',
                                style: secondaryTextStyle(size: 12),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                if (s.id == null) return;
                                CheckInFormScreen(scheduleId: s.id!)
                                    .launch<void>(context)
                                    .then((_) => _load());
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String? value, String label) {
    final bool selected = _status == value;
    return ChoiceChip(
      selected: selected,
      label: Text(label),
      selectedColor: primaryColor,
      labelStyle: primaryTextStyle(color: selected ? Colors.white : null),
      onSelected: (_) {
        setState(() => _status = value);
        _load();
      },
    );
  }
}

class PlanEndScreen extends StatefulWidget {
  final int? scheduleId;

  const PlanEndScreen({super.key, this.scheduleId});

  @override
  State<PlanEndScreen> createState() => _PlanEndScreenState();
}

class _PlanEndScreenState extends State<PlanEndScreen> {
  int? _openId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  Future<void> _resolve() async {
    if (widget.scheduleId != null) {
      setState(() {
        _openId = widget.scheduleId;
        _loading = false;
      });
      return;
    }
    try {
      final CheckInPendingResponse res = await getCheckInPendingApi();
      final CheckInSchedule? first =
          (res.data ?? []).isNotEmpty ? res.data!.first : null;
      if (!mounted) return;
      setState(() {
        _openId = first?.id;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(languages.lblPlanEnd, context: context),
      body: _loading
          ? const Loader().center()
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(languages.lblPlanEnd, style: boldTextStyle(size: 22)),
                  10.height,
                  Text(
                    languages.lblPlanEndSubtitle,
                    style: secondaryTextStyle(),
                  ),
                  const Spacer(),
                  if (_openId != null)
                    AppButton(
                      text: languages.lblCheckIn,
                      color: primaryColor,
                      width: context.width(),
                      onTap: () {
                        CheckInFormScreen(
                          scheduleId: _openId!,
                          isPlanEnd: true,
                        ).launch<void>(context);
                      },
                    ),
                  12.height,
                  AppButton(
                    text: languages.lblDone,
                    color: primaryColor.withValues(alpha: 0.15),
                    textColor: primaryColor,
                    elevation: 0,
                    width: context.width(),
                    onTap: () => finish(context),
                  ),
                ],
              ),
            ),
    );
  }
}
