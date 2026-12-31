import '../utils/shared_import.dart';

class AssignScreen extends StatefulWidget {
  static String tag = '/AssignScreen';

  const AssignScreen({super.key});

  @override
  AssignScreenState createState() => AssignScreenState();
}

class AssignScreenState extends State<AssignScreen> {
  bool select = true;

  @override
  void setState(fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: appBarWidget(
      languages.lblPlan,
      context: context,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(45),
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.dividerColor)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 1.5,
                      color: select ? primaryColor : Colors.transparent,
                    ),
                  ),
                ),
                child: Text(
                  languages.lblWorkouts,
                  style: boldTextStyle(
                    color: select ? primaryColor : textSecondaryColorGlobal,
                  ),
                ).center(),
              ).onTap(() {
                setState(() {
                  select = !select;
                });
              }).expand(),
              Container(
                padding: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 1.5,
                      color: select ? Colors.transparent : primaryColor,
                    ),
                  ),
                ),
                child: Text(
                  languages.lblDiet,
                  style: boldTextStyle(
                    color: select ? textSecondaryColorGlobal : primaryColor,
                  ),
                ).center(),
              ).onTap(() {
                setState(() {
                  select = !select;
                });
              }).expand(),
            ],
          ).paddingSymmetric(horizontal: 16),
        ),
      ),
    ),
    body: select
        ? const ViewWorkoutsScreen(isAssign: true, showAppbar: false)
        : const ViewAllDiet(isAssign: true, showAppBar: false),
    floatingActionButton: hasActiveSubscription
        ? FloatingActionButton.extended(
            onPressed: () {
              const RequestProgramScreen().launch<void>(context);
            },
            backgroundColor: primaryColor,
            icon: const Icon(Icons.add_task_rounded, color: Colors.white),
            label: Text(
              languages.lblRequestProgram,
              style: boldTextStyle(color: Colors.white, size: 13),
            ),
          )
        : null,
  );
}
