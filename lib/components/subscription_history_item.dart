import '../utils/shared_import.dart';

class SubscriptionHistoryItem extends StatelessWidget {
  final SubscriptionPlan plan;
  final Color Function(String?) getTextColor;
  final Color Function(String?) getBgColor;
  final VoidCallback? onCancel;

  const SubscriptionHistoryItem({
    super.key,
    required this.plan,
    required this.getTextColor,
    required this.getBgColor,
    this.onCancel,
  });

  String get _dateRange {
    try {
      return '${parseDocumentDate(DateTime.parse(plan.subscriptionStartDate.validate()))} — ${parseDocumentDate(DateTime.parse(plan.subscriptionEndDate.validate()))}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor = getTextColor(plan.status.validate());

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: appStore.isDarkMode
          ? boxDecorationWithRoundedCorners(borderRadius: radius(16))
          : boxDecorationRoundedWithShadow(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.15),
                    borderRadius: radius(12),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: primaryColor,
                    size: 22,
                  ),
                ),
                12.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.programName.validate(),
                        style: boldTextStyle(size: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      4.height,
                      Text(
                        plan.paymentType.validate().capitalizeFirstLetter(),
                        style: secondaryTextStyle(size: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: radius(20),
                  ),
                  child: Text(
                    plan.status.validate().capitalizeFirstLetter(),
                    style: boldTextStyle(size: 11, color: statusColor),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 16,
                      color: textSecondaryColorGlobal,
                    ),
                    6.width,
                    Expanded(
                      child: Text(
                        _dateRange,
                        style: secondaryTextStyle(size: 12),
                      ),
                    ),
                    PriceWidget(
                      price: plan.totalAmount.validate().toStringAsFixed(2),
                      color: primaryColor,
                      textStyle: boldTextStyle(color: primaryColor, size: 16),
                    ),
                  ],
                ),
                if (plan.isFollowUp == true) ...[
                  10.height,
                  Row(
                    children: [
                      Icon(
                        Icons.support_agent_rounded,
                        size: 16,
                        color: primaryColor,
                      ),
                      6.width,
                      Text(
                        languages.lblFollowUp,
                        style: secondaryTextStyle(
                          size: 12,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
                14.height,
                if (plan.isActive) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        const RequestProgramScreen().launch<void>(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: const BorderSide(color: primaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: radius(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        languages.lblRequestProgram,
                        style: boldTextStyle(color: primaryColor, size: 14),
                      ),
                    ),
                  ),
                  8.height,
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        const AssignScreen().launch<void>(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: BorderSide(
                          color: primaryColor.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: radius(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        languages.lblMyPlans,
                        style: boldTextStyle(color: primaryColor, size: 14),
                      ),
                    ),
                  ),
                  if (onCancel != null) ...[
                    8.height,
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: onCancel,
                        child: Text(
                          languages.lblCancelSubscription,
                          style: boldTextStyle(color: RedColor, size: 13),
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
