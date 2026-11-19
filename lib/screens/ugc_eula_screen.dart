import '../utils/shared_import.dart';

/// In-app EULA / community guidelines for Guideline 1.2 review.
class UgcEulaScreen extends StatelessWidget {
  const UgcEulaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      appBar: appBarWidget(
        languages.lblUgcEulaTitle,
        context: context,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(languages.lblUgcEulaIntro, style: primaryTextStyle(size: 14)),
          16.height,
          _section(
            title: languages.lblUgcZeroToleranceTitle,
            body: languages.lblUgcZeroToleranceBody,
          ),
          _section(
            title: languages.lblUgcReportTitle,
            body: languages.lblUgcReportBody,
          ),
          _section(
            title: languages.lblUgcBlockTitle,
            body: languages.lblUgcBlockBody,
          ),
          _section(
            title: languages.lblUgcEnforcementTitle,
            body: languages.lblUgcEnforcementBody,
          ),
          if (userStore.termsCondition.validate().isNotEmpty) ...[
            12.height,
            Text(
              languages.lblTermsOfServices,
              style: boldTextStyle(size: 16),
            ),
            8.height,
            HtmlWidget(postContent: userStore.termsCondition),
          ],
        ],
      ),
    );
  }

  Widget _section({required String title, required String body}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: boldTextStyle(size: 15)),
            6.height,
            Text(body, style: secondaryTextStyle(size: 13)),
          ],
        ),
      );
}
