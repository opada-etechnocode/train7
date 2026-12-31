import '../utils/shared_import.dart';

class ActiveSubscriptionComponent extends StatelessWidget {
  final SubscriptionPlan plan;
  final VoidCallback onCancel;

  const ActiveSubscriptionComponent({
    super.key,
    required this.plan,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    String dateLine = languages.lblMySubscription;
    try {
      dateLine =
          '${languages.lblYourPlanValid} ${parseDocumentDate(DateTime.parse(plan.subscriptionStartDate.validate()))} ${languages.lblTo} ${parseDocumentDate(DateTime.parse(plan.subscriptionEndDate.validate()))}';
    } catch (_) {}

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: boxDecorationWithRoundedCorners(
            backgroundColor: appStore.isDarkMode
                ? cardDarkColor
                : GreenColor.withValues(alpha: 0.10),
            borderRadius: radius(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.programName.validate(value: languages.lblMySubscription),
                    style: boldTextStyle(),
                  ).expand(),
                  PriceWidget(
                    price: plan.totalAmount?.validate().toStringAsFixed(2),
                    color: primaryColor,
                    textStyle: boldTextStyle(color: primaryColor, size: 18),
                  ),
                ],
              ),
              6.height,
              Text(
                dateLine,
                style: primaryTextStyle(color: primaryColor, size: 12),
              ),
              if (plan.isFollowUp == true) ...[
                8.height,
                Text(
                  languages.lblFollowUpIncluded,
                  style: secondaryTextStyle(size: 12, color: primaryColor),
                ),
              ],
              if (plan.foodRecognitionLimit != null) ...[
                4.height,
                Text(
                  '${languages.lblFoodRecognitionLimit}: ${plan.foodRecognitionLimit}',
                  style: secondaryTextStyle(size: 12),
                ),
              ],
              if (plan.programData?.description.validate().isNotEmpty ==
                  true) ...[
                10.height,
                HtmlWidget(
                  postContent: plan.programData!.description.validate(),
                ),
              ],
            ],
          ),
        ),
        12.height,
        AppButton(
          text: languages.lblCancelSubscription,
          width: context.width(),
          color: primaryOpacity,
          textColor: primaryColor,
          onTap: onCancel,
        ),
      ],
    );
  }
}
