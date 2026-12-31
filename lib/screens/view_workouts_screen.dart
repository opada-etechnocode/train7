import '../utils/shared_import.dart';

class ViewWorkoutsScreen extends StatefulWidget {
  final bool? isFav;
  final bool? isAssign;
  final bool? showAppbar;

  /// When true (and not fav/assign-only), show My Plans + Catalog tabs.
  final bool showCatalogTabs;

  const ViewWorkoutsScreen({
    super.key,
    this.isFav = false,
    this.isAssign = false,
    this.showAppbar = true,
    this.showCatalogTabs = true,
  });

  @override
  _ViewWorkoutsScreenState createState() => _ViewWorkoutsScreenState();
}

class _ViewWorkoutsScreenState extends State<ViewWorkoutsScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabs;

  bool get _useTabs =>
      widget.isFav != true &&
      widget.isAssign != true &&
      widget.showCatalogTabs;

  @override
  void initState() {
    super.initState();
    if (_useTabs) {
      _tabs = TabController(length: 2, vsync: this);
    }
  }

  @override
  void dispose() {
    _tabs?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.isFav == true
        ? languages.lblWorkouts
        : widget.isAssign == true
            ? languages.lblMyPlans
            : languages.lblWorkouts;

    return Scaffold(
      appBar: widget.showAppbar == false
          ? const PreferredSize(
              preferredSize: Size.fromHeight(0),
              child: SizedBox(),
            )
          : appBarWidget(
              title,
              elevation: 0,
              context: context,
              bottom: _useTabs
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(46),
                      child: TabBar(
                        controller: _tabs,
                        labelColor: primaryColor,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: primaryColor,
                        tabs: [
                          Tab(text: languages.lblMyPlans),
                          Tab(text: languages.lblCatalog),
                        ],
                      ),
                    )
                  : null,
            ),
      body: _useTabs
          ? TabBarView(
              controller: _tabs,
              children: const [
                _WorkoutListBody(isAssign: true),
                _WorkoutListBody(programKind: 'catalog'),
              ],
            )
          : _WorkoutListBody(
              isFav: widget.isFav == true,
              isAssign: widget.isAssign == true,
            ),
      bottomNavigationBar:
          userStore.adsBannerDetailShowBannerOnWorkouts == 1 &&
                  userStore.isSubscribe == 0
              ? showBannerAds(context)
              : const SizedBox(),
    );
  }
}

class _WorkoutListBody extends StatefulWidget {
  final bool isFav;
  final bool isAssign;
  final String? programKind;

  const _WorkoutListBody({
    this.isFav = false,
    this.isAssign = false,
    this.programKind,
  });

  @override
  State<_WorkoutListBody> createState() => _WorkoutListBodyState();
}

class _WorkoutListBodyState extends State<_WorkoutListBody> {
  final ScrollController scrollController = ScrollController();
  List<WorkoutDetailModel> mWorkoutList = [];
  int page = 1;
  int? numPage;
  bool isLastPage = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    getWorkoutData();
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
              scrollController.position.maxScrollExtent &&
          !_loading) {
        if (numPage != null && page < numPage!) {
          page++;
          getWorkoutData();
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Future<void> getWorkoutData() async {
    setState(() => _loading = true);
    appStore.setLoading(true);
    try {
      final WorkoutResponse value = await getWorkoutListApi(
        widget.isFav,
        widget.isAssign,
        page: page,
        programKind: widget.programKind,
      );
      if (!mounted) return;
      numPage = value.pagination?.totalPages;
      isLastPage = false;
      if (page == 1) mWorkoutList.clear();
      mWorkoutList.addAll(value.data ?? []);
      setState(() {});
    } catch (_) {
      isLastPage = true;
    }
    if (mounted) setState(() => _loading = false);
    appStore.setLoading(false);
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          mWorkoutList.isNotEmpty
              ? AnimatedListView(
                  shrinkWrap: true,
                  controller: scrollController,
                  itemCount: mWorkoutList.length,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  itemBuilder: (context, int i) => WorkoutComponent(
                    mWorkoutModel: mWorkoutList[i],
                    isView: true,
                    onCall: () {
                      if (widget.isFav) {
                        mWorkoutList.clear();
                        page = 1;
                        getWorkoutData();
                      }
                    },
                  ),
                )
              : NoDataScreen(
                  mTitle: languages.lblWorkoutNoFound,
                ).visible(!_loading),
          const Loader().center().visible(_loading && page == 1),
        ],
      );
}
