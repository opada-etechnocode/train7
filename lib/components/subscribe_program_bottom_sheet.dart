import '../service/myfatoorah_payment_service.dart';
import '../utils/shared_import.dart';

class SubscribeProgramBottomSheet extends StatefulWidget {
  final ProgramModel program;
  final bool popOnSuccess;

  const SubscribeProgramBottomSheet({
    super.key,
    required this.program,
    this.popOnSuccess = false,
  });

  @override
  State<SubscribeProgramBottomSheet> createState() =>
      _SubscribeProgramBottomSheetState();
}

class _SubscribeProgramBottomSheetState
    extends State<SubscribeProgramBottomSheet> {
  bool isFollowUp = false;
  bool isSubmitting = false;

  num get basePrice => widget.program.price ?? 0;

  num get followUpPrice => widget.program.followUpPrice ?? 0;

  bool get hasFollowUpOption => widget.program.offersFollowUpAddon;

  bool get followUpIncluded => widget.program.includesFollowUp == true;

  num get totalPrice =>
      widget.program.totalPrice(withFollowUp: isFollowUp);

  Future<void> _confirmSubscribe() async {
    if (isSubmitting) return;
    if (!userStore.isLoggedIn) {
      const SignInScreen().launch<void>(context);
      return;
    }

    final bool followUp = followUpIncluded || (hasFollowUpOption && isFollowUp);
    final ProgramModel program = widget.program;
    final bool popOnSuccess = widget.popOnSuccess;
    final num amount = totalPrice;

    if (amount <= 0) {
      setState(() => isSubmitting = true);
      await _subscribePackage(
        program: program,
        followUp: followUp,
        paymentType: 'free',
        txnId: '',
        popOnSuccess: popOnSuccess,
        closeSheetFirst: true,
      );
      return;
    }

    setState(() => isSubmitting = true);
    Navigator.pop(context);

    final BuildContext? payContext = navigatorKey.currentContext;
    if (payContext == null || !payContext.mounted) return;

    appStore.setLoading(true);
    final MyFatoorahPaymentResult? result = await MyFatoorahPaymentService.pay(
      context: payContext,
      amount: amount,
    );
    appStore.setLoading(false);

    if (result == null) return;

    if (!result.success) {
      toast(result.message ?? languages.lblPaymentFailed);
      return;
    }

    await _subscribePackage(
      program: program,
      followUp: followUp,
      paymentType: PAYMENT_TYPE_MYFATOORAH,
      txnId: result.invoiceId ?? '',
      popOnSuccess: popOnSuccess,
      closeSheetFirst: false,
      hostContext: payContext,
    );
  }

  Future<void> _subscribePackage({
    required ProgramModel program,
    required bool followUp,
    required String paymentType,
    required String txnId,
    required bool popOnSuccess,
    required bool closeSheetFirst,
    BuildContext? hostContext,
  }) async {
    appStore.setLoading(true);

    final Map<String, dynamic> req = {
      'package_id': program.id,
      'is_follow_up': followUp ? 1 : 0,
      'payment_status': 'paid',
      'payment_type': paymentType,
      'txn_id': txnId,
      'transaction_detail': {
        'gateway': paymentType,
      },
    };

    await subscribeProgramApi(req)
        .then((value) async {
          toast(value.message);
          final BuildContext? ctx = hostContext ??
              (mounted ? context : navigatorKey.currentContext);
          if (ctx == null || !ctx.mounted) {
            appStore.setLoading(false);
            return;
          }

          // Refresh profile so is_subscribe + subscription_plan are current.
          await getUSerDetail(ctx, userStore.userId).whenComplete(() async {
            appStore.setLoading(false);
            LiveStream().emit(PAYMENT);

            if (closeSheetFirst && ctx.mounted) {
              Navigator.pop(ctx);
            }

            if (!ctx.mounted) return;
            if (userStore.isSubscribe == 1) {
              toast(languages.lblSubscriptionSuccess);
              if (popOnSuccess && ctx.mounted) finish(ctx);
              if (ctx.mounted) {
                const RequestProgramScreen().launch<void>(ctx);
              }
            } else {
              toast(languages.lblSubscriptionPending);
            }
          });
        })
        .catchError((Object e) {
          if (mounted) setState(() => isSubmitting = false);
          appStore.setLoading(false);
          toast(e.toString());
          log(e.toString());
        });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: context.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.dividerColor,
                  borderRadius: radius(8),
                ),
              ),
            ),
            16.height,
            Text(
              widget.program.name.validate(),
              style: boldTextStyle(size: 20),
            ),
            8.height,
            _packageLimitsSummary(widget.program),
            12.height,
            Row(
              children: [
                Text(
                  languages.lblTotal,
                  style: secondaryTextStyle(size: 14),
                ),
                const Spacer(),
                PriceWidget(
                  price: totalPrice.toStringAsFixed(2),
                  color: primaryColor,
                  textStyle: boldTextStyle(color: primaryColor, size: 22),
                ),
              ],
            ),
            if (isFollowUp && hasFollowUpOption) ...[
              4.height,
              Text(
                '${languages.lblProgramPrice}: ${basePrice.toStringAsFixed(2)} + ${languages.lblFollowUp}: ${followUpPrice.toStringAsFixed(2)}',
                style: secondaryTextStyle(size: 12),
              ),
            ],
            if (followUpIncluded) ...[
              12.height,
              Row(
                children: [
                  const Icon(Icons.verified, size: 18, color: primaryColor),
                  8.width,
                  Text(
                    languages.lblFollowUpIncluded,
                    style: secondaryTextStyle(color: primaryColor),
                  ),
                ],
              ),
            ],
            if (hasFollowUpOption) ...[
              20.height,
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: boxDecorationWithRoundedCorners(
                  borderRadius: radius(12),
                  backgroundColor: context.cardColor,
                  border: Border.all(color: context.dividerColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              languages.lblAddFollowUp,
                              style: boldTextStyle(size: 16),
                            ),
                          ),
                          6.width,
                          Icon(
                            Icons.help_outline,
                            size: 18,
                            color: textSecondaryColorGlobal,
                          ).withTooltip(msg: languages.lblFollowUpTooltip),
                          8.width,
                          Text(
                            '+${followUpPrice.toStringAsFixed(2)}',
                            style: secondaryTextStyle(
                              color: primaryColor,
                              size: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isFollowUp,
                      activeThumbColor: primaryColor,
                      onChanged: (value) {
                        setState(() => isFollowUp = value);
                      },
                    ),
                  ],
                ),
              ),
            ],
            24.height,
            AppButton(
              text: languages.lblConfirm,
              width: context.width(),
              color: primaryColor,
              enabled: !isSubmitting,
              onTap: _confirmSubscribe,
            ),
          ],
        ),
      ),
    );
  }

  Widget _packageLimitsSummary(ProgramModel p) {
    final List<String> lines = [
      '${languages.lblWorkoutProgramsLimit}: ${p.limitLabel(p.workoutProgramsLimit)}',
      '${languages.lblDietProgramsLimit}: ${p.limitLabel(p.dietProgramsLimit)}',
      if (p.foodRecognitionLimit != null)
        '${languages.lblFoodRecognitionLimit}: ${p.foodRecognitionLimit}',
      if (p.canEditWorkout == true) languages.lblCanEditWorkout,
      if (p.canEditWorkout == false) languages.lblCannotEditWorkout,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines
          .map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(e, style: secondaryTextStyle(size: 12)),
            ),
          )
          .toList(),
    );
  }
}

Future<void> showSubscribeProgramBottomSheet(
  BuildContext context,
  ProgramModel program, {
  bool popOnSuccess = false,
}) async {
  if (!isPurchaseEnabled) {
    toast(languages.lblPurchasesDisabled);
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => SubscribeProgramBottomSheet(
      program: program,
      popOnSuccess: popOnSuccess,
    ),
  );
}
