import '../utils/shared_import.dart';

class DietDetailScreen extends StatefulWidget {
  final DietModel? dietModel;
  final Function? onCall;
  final bool? isCategory;
  final bool? isFeatured;

  const DietDetailScreen({
    super.key,
    this.dietModel,
    this.onCall,
    this.isFeatured,
    this.isCategory,
  });

  @override
  _DietDetailScreenState createState() => _DietDetailScreenState();
}

class _DietDetailScreenState extends State<DietDetailScreen> {
  bool select = true;
  DietModel? _detail;
  List<DietDay> _days = [];
  List<DietMeal> _meals = [];
  bool _loadingDetail = false;

  DietModel get diet => _detail ?? widget.dietModel!;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    loadInterstitialAds();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final int? id = widget.dietModel?.id;
    if (id == null) return;
    setState(() => _loadingDetail = true);
    try {
      final DietDetailResponse res = await getDietDetailApi(id);
      if (!mounted) return;
      setState(() {
        _detail = res.data ?? widget.dietModel;
        _meals = res.meals ?? res.data?.meals ?? [];
        _days = res.allDays;
        _loadingDetail = false;
      });
    } on Object catch (e) {
      log('diet-detail: $e');
      if (mounted) setState(() => _loadingDetail = false);
    }
  }

  @override
  void setState(fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  Future<void> setDiet(int? id) async {
    appStore.setLoading(true);
    final Map<String, dynamic> req = {"diet_id": id};
    await setDietFavApi(req)
        .then((value) {
          toast(value.message);
          appStore.setLoading(false);
          final DietModel model = diet;
          model.isFavourite = model.isFavourite == 1 ? 0 : 1;
          widget.dietModel?.isFavourite = model.isFavourite;
          setState(() {});
        })
        .catchError((Object e) {
          appStore.setLoading(false);
          setState(() {});
        });
  }

  void _openDay(DietDay day) {
    DietDayPlanScreen(
      day: day,
      meals: _meals,
      dietTitle: diet.title,
    ).launch<void>(context);
  }

  @override
  void dispose() {
    if (userStore.adsBannerDetailShowAdsOnDietDetail == 1) {
      showInterstitialAds();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
              appStore.isDarkMode ? Brightness.light : Brightness.dark,
          systemNavigationBarIconBrightness:
              appStore.isDarkMode ? Brightness.light : Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Colors.black45,
          body: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        cachedImage(
                          diet.dietImage.validate(),
                          width: context.width(),
                          height: context.height() * 0.37,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          color: Colors.black45,
                          height: context.height() * 0.37,
                          width: context.width(),
                        ),
                      ],
                    ),
                    PositionedDirectional(
                      top: context.statusBarHeight,
                      start: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            onPressed: () => finish(context),
                            icon: Icon(
                              appStore.selectedLanguageCode == 'ar'
                                  ? MaterialIcons.arrow_forward_ios
                                  : Octicons.chevron_left,
                              color: whiteColor,
                            ),
                          ),
                          if (isSubscriptionEnabled && diet.isPremium == 1)
                            mPro().paddingOnly(left: 16, top: 8),
                        ],
                      ),
                    ),
                    PositionedDirectional(
                      top: context.statusBarHeight + 10,
                      end: 8,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (userStore.isLoggedIn) ...[
                            IconButton(
                              tooltip: languages.lblCheckIn,
                              onPressed: () {
                                const CheckInPendingScreen(planType: 'diet')
                                    .launch<void>(context);
                              },
                              icon: const Icon(
                                Icons.event_available_outlined,
                                color: Colors.white,
                              ),
                            ),
                            IconButton(
                              tooltip: languages.lblTrainerChat,
                              onPressed: () {
                                TrainerChatScreen(
                                  planType: 'diet',
                                  planId: diet.id,
                                ).launch<void>(context);
                              },
                              icon: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ],
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: boxDecorationWithRoundedCorners(
                              boxShape: BoxShape.circle,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.5),
                            ),
                            child: Image.asset(
                              diet.isFavourite == 1
                                  ? ic_favorite_fill
                                  : ic_favorite,
                              height: 20,
                              width: 20,
                              color: diet.isFavourite == 1
                                  ? primaryColor
                                  : Colors.white,
                            ),
                          ).onTap(() {
                            setDiet(diet.id.validate());
                            setState(() {});
                          }),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 40,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            diet.title.validate(),
                            style: boldTextStyle(color: Colors.white, size: 20),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ).expand(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            margin: const EdgeInsets.only(left: 16),
                            decoration: boxDecorationWithRoundedCorners(
                              backgroundColor: appStore.isDarkMode
                                  ? Colors.black.withValues(alpha: 0.6)
                                  : whiteColor.withValues(alpha: 0.3),
                              borderRadius: radius(8),
                            ),
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  WidgetSpan(
                                    child: const Icon(
                                      Feather.clock,
                                      color: Colors.white,
                                      size: 16,
                                    ).paddingRight(4),
                                  ),
                                  TextSpan(
                                    text: diet.planDaysCount > 0
                                        ? '${diet.planDaysCount} ${languages.lblDaysUnit}'
                                        : diet.totalTime.validate(),
                                    style: secondaryTextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              DraggableScrollableSheet(
                initialChildSize: 0.65,
                minChildSize: 0.65,
                maxChildSize: 0.9,
                builder: (context, controller) => Container(
                  width: context.width(),
                  decoration: boxDecorationWithRoundedCorners(
                    borderRadius: radiusOnly(topLeft: 20, topRight: 20),
                    backgroundColor: context.scaffoldBackgroundColor,
                  ),
                  child: RefreshIndicator(
                    onRefresh: _loadDetail,
                    child: SingleChildScrollView(
                      controller: controller,
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          8.height,
                          ProgramKindBadges(meta: diet.meta)
                              .paddingSymmetric(horizontal: 16),
                          if (diet.categorydietTitle.validate().isNotEmpty ||
                              diet.endsAt.validate().isNotEmpty) ...[
                            8.height,
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (diet.categorydietTitle
                                    .validate()
                                    .isNotEmpty)
                                  _infoChip(
                                    Icons.category_outlined,
                                    diet.categorydietTitle!,
                                  ),
                                if (diet.planDaysCount > 0)
                                  _infoChip(
                                    Icons.calendar_today_outlined,
                                    '${diet.planDaysCount} ${languages.lblDaysUnit}',
                                  ),
                                if (diet.endsAt.validate().isNotEmpty)
                                  _infoChip(Icons.event, diet.endsAt!),
                              ],
                            ).paddingSymmetric(horizontal: 16),
                          ],
                          8.height,
                          Row(
                            children: [
                              getVitamins(
                                ic_calories,
                                "${diet.calories.validate()} ${languages.lblKcal}",
                                languages.lblCalories,
                              ).expand(),
                              dividerHorizontalLine(),
                              getVitamins(
                                ic_carbs,
                                "${diet.carbs.validate()} ${languages.lblG}",
                                languages.lblCarbs,
                              ).expand(),
                              dividerHorizontalLine(),
                              getVitamins(
                                ic_fat,
                                "${diet.fat.validate()} ${languages.lblG}",
                                languages.lblFat,
                              ).expand(),
                              dividerHorizontalLine(),
                              getVitamins(
                                ic_protein,
                                "${diet.protein.validate()} ${languages.lblG}",
                                languages.lblProtein,
                              ).expand(),
                            ],
                          ).paddingSymmetric(horizontal: 10, vertical: 8),
                          if (_loadingDetail) ...[
                            12.height,
                            const Loader().center(),
                          ] else ...[
                            12.height,
                            Text(
                              languages.lblProgramDays,
                              style: boldTextStyle(size: 16),
                            ).paddingSymmetric(horizontal: 16),
                            8.height,
                            if (_days.isEmpty && _meals.isEmpty)
                              NoDataScreen(mTitle: languages.lblNoMealsYet)
                                  .paddingSymmetric(horizontal: 16)
                            else if (_days.isEmpty && _meals.isNotEmpty)
                              _dayTile(
                                DietDay(
                                  dayNumber: 1,
                                  name: languages.lblMeals,
                                  sameMeals: true,
                                ),
                              )
                            else
                              ..._days.map(_dayTile),
                          ],
                          8.height,
                          Divider(
                            color: appStore.isDarkMode
                                ? Colors.white
                                : context.dividerColor,
                            indent: 16,
                            endIndent: 16,
                            height: 0.5,
                          ),
                          8.height,
                          Container(
                            padding: const EdgeInsets.only(top: 22),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: appStore.isDarkMode
                                      ? whiteColor
                                      : context.dividerColor,
                                  width: 0.5,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        width: 1.5,
                                        color: select
                                            ? primaryColor
                                            : Colors.transparent,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    languages.lblIngredients,
                                    style: boldTextStyle(
                                      color: select
                                          ? primaryColor
                                          : textSecondaryColorGlobal,
                                    ),
                                  ).center(),
                                ).onTap(() {
                                  setState(() => select = true);
                                }).expand(),
                                Container(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        width: 1.5,
                                        color: select
                                            ? Colors.transparent
                                            : primaryColor,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    languages.lblInstruction,
                                    style: boldTextStyle(
                                      color: select
                                          ? textSecondaryColorGlobal
                                          : primaryColor,
                                    ),
                                  ).center(),
                                ).onTap(() {
                                  setState(() => select = false);
                                }).expand(),
                              ],
                            ).paddingSymmetric(horizontal: 16),
                          ),
                          16.height,
                          select ? ingredients() : instruction(),
                        ],
                      ).paddingOnly(bottom: 16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _dayTile(DietDay day) {
    final bool isDark = appStore.isDarkMode;
    return InkWell(
      onTap: () => _openDay(day),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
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
              child: const Icon(
                Icons.restaurant_menu_rounded,
                color: primaryColor,
              ),
            ),
            12.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.name.validate(
                      value: '${languages.lblDay} ${day.dayNumber ?? ''}',
                    ),
                    style: boldTextStyle(size: 14),
                  ),
                  4.height,
                  Text(
                    '${_meals.length} ${languages.lblMeals}',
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

  Widget getVitamins(String image, String title, String subTitle) => Column(
        children: [
          Image.asset(
            image,
            height: 26,
            width: 26,
            fit: BoxFit.contain,
            color: primaryColor,
          ),
          8.height,
          Text(title, style: boldTextStyle(), textAlign: TextAlign.center),
          4.height,
          Text(subTitle, style: secondaryTextStyle()),
        ],
      );

  Widget ingredients() => HtmlWidget(
        postContent: diet.ingredients.toString(),
      ).paddingSymmetric(horizontal: 8);

  Widget instruction() => HtmlWidget(
        postContent: diet.description.toString(),
      ).paddingSymmetric(horizontal: 8);

  Widget dividerHorizontalLine() => SizedBox(
        height: 65,
        child: VerticalDivider(
          color: context.dividerColor,
          width: 10,
          thickness: 1,
          indent: 10,
          endIndent: 10,
        ),
      );
}
