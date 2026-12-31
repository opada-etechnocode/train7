import '../utils/shared_import.dart';

class SubscriptionDetailScreen extends StatefulWidget {
  final SubscriptionPlan? mList;

  const SubscriptionDetailScreen({super.key, this.mList});

  @override
  State<SubscriptionDetailScreen> createState() =>
      _SubscriptionDetailScreenState();
}

class _SubscriptionDetailScreenState extends State<SubscriptionDetailScreen> {
  List<ProgramModel> mProgramList = [];
  List<SubscriptionPlan> mSubscriptionHistoryList = [];

  /// true = Packages tab, false = History tab
  bool select = true;
  bool isLoadingPrograms = false;
  bool isLoadingHistory = false;

  final ScrollController programScrollController = ScrollController();
  final ScrollController historyScrollController = ScrollController();

  int historyPage = 1;
  int? historyNumPage;

  @override
  void initState() {
    super.initState();
    if (!isPurchaseEnabled) {
      afterBuildCreated(() {
        if (isConsultationMode) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const ConsultationBookingScreen(),
            ),
          );
        } else {
          toast(languages.lblPurchasesDisabled);
          finish(context);
        }
      });
      return;
    }
    getProgramsList();
    getSubscriptionHistory();
    LiveStream().on(PAYMENT, (p0) {
      historyPage = 1;
      getSubscriptionHistory();
      getUSerDetail(context, userStore.userId);
    });
    historyScrollController.addListener(() {
      if (historyScrollController.position.pixels >=
              historyScrollController.position.maxScrollExtent - 40 &&
          !isLoadingHistory) {
        if (historyNumPage != null && historyPage < historyNumPage!) {
          historyPage++;
          getSubscriptionHistory();
        }
      }
    });
  }

  @override
  void dispose() {
    programScrollController.dispose();
    historyScrollController.dispose();
    LiveStream().dispose(PAYMENT);
    super.dispose();
  }

  Future<void> getProgramsList() async {
    setState(() => isLoadingPrograms = true);
    try {
      final ProgramResponse value = await getPrograms();
      mProgramList = (value.data ?? [])
          .where((p) => (p.status ?? 'active').toLowerCase() == 'active')
          .toList();
      if (mounted) setState(() => isLoadingPrograms = false);
    } on Object catch (e) {
      log('Programs error: $e');
      if (mounted) setState(() => isLoadingPrograms = false);
    }
  }

  Future<void> getSubscriptionHistory() async {
    setState(() => isLoadingHistory = true);
    try {
      final SubscriptionPlanResponse value =
          await getSubScriptionPlanList(page: historyPage);
      historyNumPage = value.pagination?.totalPages;
      if (historyPage == 1) {
        mSubscriptionHistoryList.clear();
      }
      if (value.data != null) {
        mSubscriptionHistoryList.addAll(value.data!);
      }
      if (mounted) setState(() => isLoadingHistory = false);
    } on Object catch (e) {
      log('History error: $e');
      if (mounted) setState(() => isLoadingHistory = false);
    }
  }

  SubscriptionPlan? get _activePlan {
    final SubscriptionPlan? fromProfile =
        userStore.subscriptionDetail?.subscriptionPlan;
    if (fromProfile != null && fromProfile.isActive) return fromProfile;
    try {
      return mSubscriptionHistoryList.firstWhere((e) => e.isActive);
    } catch (_) {
      return null;
    }
  }

  Future<void> _cancel(SubscriptionPlan plan) async {
    if (plan.id == null) return;
    appStore.setLoading(true);
    try {
      final SubscribeProgramResponse res =
          await cancelPlanApi({'id': plan.id});
      toast(res.message);
      await getUSerDetail(context, userStore.userId);
      historyPage = 1;
      await getSubscriptionHistory();
    } on Object catch (e) {
      toast(e.toString());
    }
    appStore.setLoading(false);
  }

  Color getTextColor(String? state) {
    switch (state) {
      case ACTIVE:
        return GreenColor;
      case INACTIVE:
        return Colors.grey;
      case CANCELLED:
        return RedColor;
      case EXPIRED:
        return YellowColor;
      default:
        return textPrimaryColorGlobal;
    }
  }

  Color getBgColor(String? state) {
    switch (state) {
      case ACTIVE:
        return GreenColor.withValues(alpha: 0.15);
      case INACTIVE:
        return Colors.grey.withValues(alpha: 0.10);
      case CANCELLED:
        return RedColor.withValues(alpha: 0.10);
      case EXPIRED:
        return YellowColor.withValues(alpha: 0.5);
      default:
        return context.cardColor;
    }
  }

  Widget _buildActiveBanner() {
    final SubscriptionPlan? plan = _activePlan;
    if (plan == null) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.all(14),
        decoration: boxDecorationWithRoundedCorners(
          backgroundColor: context.cardColor,
          borderRadius: radius(12),
          border: Border.all(color: context.dividerColor),
        ),
        child: Text(
          languages.lblNoActiveSubscription,
          style: secondaryTextStyle(),
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ActiveSubscriptionComponent(
        plan: plan,
        onCancel: () => _cancel(plan),
      ),
    );
  }

  Widget _buildProgramsTab() {
    if (isLoadingPrograms && mProgramList.isEmpty) {
      return const Loader().center();
    }

    if (mProgramList.isEmpty) {
      return SizedBox(
        height: context.height() * 0.65,
        child: const NoDataScreen().center(),
      );
    }

    return RefreshIndicator(
      onRefresh: getProgramsList,
      child: ListView.builder(
        controller: programScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: mProgramList.length,
        itemBuilder: (context, index) =>
            ProgramCardComponent(program: mProgramList[index]),
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (isLoadingHistory && mSubscriptionHistoryList.isEmpty) {
      return Column(
        children: [
          _buildActiveBanner(),
          Expanded(child: const Loader().center()),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        historyPage = 1;
        await getSubscriptionHistory();
        await getUSerDetail(context, userStore.userId);
      },
      child: ListView(
        controller: historyScrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildActiveBanner(),
          12.height,
          if (mSubscriptionHistoryList.isEmpty)
            SizedBox(
              height: context.height() * 0.4,
              child: const NoDataScreen().center(),
            )
          else
            ...mSubscriptionHistoryList.map(
              (plan) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SubscriptionHistoryItem(
                  plan: plan,
                  getTextColor: getTextColor,
                  getBgColor: getBgColor,
                  onCancel: plan.isActive ? () => _cancel(plan) : null,
                ),
              ),
            ),
          24.height,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: appBarWidget(
          languages.lblSubscriptionPlans,
          context: context,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(45),
            child: SubscriptionTabHeader(
              select: select,
              onTap: () {
                setState(() {
                  select = !select;
                });
              },
            ),
          ),
        ),
        body: select ? _buildProgramsTab() : _buildHistoryTab(),
      );
}
