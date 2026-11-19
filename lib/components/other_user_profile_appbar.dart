import '../utils/shared_import.dart';

class OtherUserProfileAppbar extends StatelessWidget {
  final String title;
  final Users? user;
  final VoidCallback? onBlocked;

  const OtherUserProfileAppbar({
    super.key,
    required this.title,
    this.user,
    this.onBlocked,
  });

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Icon(
              appStore.selectedLanguageCode == 'ar'
                  ? MaterialIcons.arrow_forward_ios
                  : Octicons.chevron_left,
              color: white,
              size: 28,
            ).onTap(() {
              Navigator.pop(context);
            }),
            16.width,
            Text(
              title,
              style: boldTextStyle(size: 20, color: white),
            ).expand(),
            if (user?.id != null && user!.id != userStore.userId)
              PopupMenuButton<int>(
                icon: const Icon(Icons.more_vert, color: white),
                color: primaryOpacity,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onSelected: (value) async {
                  final int uid = user!.id!;
                  if (value == 1) {
                    await Post().blockAuthor(
                      context: context,
                      userId: uid,
                      userName: user?.displayName ??
                          '${user?.firstName ?? ''} ${user?.lastName ?? ''}'
                              .trim(),
                      onDone: () {
                        onBlocked?.call();
                        if (context.mounted) Navigator.pop(context);
                      },
                    );
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 1,
                    child: Text(
                      languages.lblBlockUser,
                      style: primaryTextStyle(color: scaffoldColorDark),
                    ),
                  ),
                ],
              ),
          ],
        ).paddingOnly(
          top: context.statusBarHeight + 16,
          left: 16,
          right: 8,
        ),
      );
}
