import '../utils/shared_import.dart';

class ViewAllDiet extends StatefulWidget {
  final bool? isFeatured;
  final bool? isCategory;
  final int? mCategoryId;
  final String? mTitle;
  final bool? isAssign;
  final bool? isFav;
  final bool? showAppBar;
  final bool showCatalogTabs;

  const ViewAllDiet({
    super.key,
    this.isFeatured = false,
    this.isCategory,
    this.mCategoryId,
    this.mTitle,
    this.isFav = false,
    this.isAssign = false,
    this.showAppBar = true,
    this.showCatalogTabs = true,
  });

  @override
  _ViewAllDietState createState() => _ViewAllDietState();
}

class _ViewAllDietState extends State<ViewAllDiet>
    with SingleTickerProviderStateMixin {
  TabController? _tabs;

  bool get _useTabs =>
      widget.isFav != true &&
      widget.isAssign != true &&
      widget.isCategory != true &&
      widget.isFeatured != true &&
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
    final String title = widget.mTitle.validate().isNotEmpty
        ? widget.mTitle!
        : widget.isAssign == true
            ? languages.lblMyPlans
            : languages.lblDiet;

    return Scaffold(
      appBar: widget.showAppBar == false
          ? const PreferredSize(
              preferredSize: Size.fromHeight(0),
              child: SizedBox(),
            )
          : appBarWidget(
              title,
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
                _DietListBody(isAssign: true),
                _DietListBody(programKind: 'catalog'),
              ],
            )
          : _DietListBody(
              isFav: widget.isFav == true,
              isAssign: widget.isAssign == true,
              isFeatured: widget.isFeatured == true,
              isCategory: widget.isCategory == true,
              categoryId: widget.mCategoryId,
            ),
      bottomNavigationBar:
          userStore.adsBannerDetailShowBannerAdsOnDiet == 1 &&
                  userStore.isSubscribe == 0
              ? showBannerAds(context)
              : const SizedBox(),
    );
  }
}

class _DietListBody extends StatefulWidget {
  final bool isFav;
  final bool isAssign;
  final bool isFeatured;
  final bool isCategory;
  final int? categoryId;
  final String? programKind;

  const _DietListBody({
    this.isFav = false,
    this.isAssign = false,
    this.isFeatured = false,
    this.isCategory = false,
    this.categoryId,
    this.programKind,
  });

  @override
  State<_DietListBody> createState() => _DietListBodyState();
}

class _DietListBodyState extends State<_DietListBody> {
  final ScrollController scrollController = ScrollController();
  List<DietModel> mDietList = [];
  int page = 1;
  int? numPage;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    getDietData();
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
              scrollController.position.maxScrollExtent &&
          !_loading) {
        if (numPage != null && page < numPage!) {
          page++;
          getDietData();
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Future<void> getDietData() async {
    setState(() => _loading = true);
    appStore.setLoading(true);
    try {
      final DietResponse value = await getDietApi(
        widget.isFeatured ? 'yes' : 'no',
        widget.isCategory,
        page: page,
        isAssign: widget.isAssign,
        isFav: widget.isFav,
        categoryId: widget.categoryId,
        programKind: widget.programKind,
      );
      if (!mounted) return;
      numPage = value.pagination?.totalPages;
      if (page == 1) mDietList.clear();
      mDietList.addAll(value.data ?? []);
      setState(() {});
    } on Object catch (_) {}
    if (mounted) setState(() => _loading = false);
    appStore.setLoading(false);
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          mDietList.isNotEmpty
              ? AnimatedListView(
                  controller: scrollController,
                  itemCount: mDietList.length,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  shrinkWrap: true,
                  itemBuilder: (context, index) => FeaturedDietComponent(
                    isList: true,
                    mDietModel: mDietList[index],
                    onCall: () {
                      if (widget.isFav) {
                        mDietList.clear();
                        page = 1;
                        getDietData();
                      }
                    },
                  ),
                )
              : NoDataScreen(
                  mTitle: languages.lblNoFoundData,
                ).visible(!_loading),
          const Loader().center().visible(_loading && page == 1),
        ],
      );
}
