import '../service/myfatoorah_payment_service.dart';
import '../utils/shared_import.dart';

/// Temporary Apple-mode screen: book a real trainer consultation (no digital packages).
class ConsultationBookingScreen extends StatefulWidget {
  const ConsultationBookingScreen({super.key});

  @override
  State<ConsultationBookingScreen> createState() =>
      _ConsultationBookingScreenState();
}

class _ConsultationBookingScreenState extends State<ConsultationBookingScreen> {
  bool _paying = false;

  Future<void> _book() async {
    if (_paying) return;
    if (!userStore.isLoggedIn) {
      const SignInScreen().launch<void>(context);
      return;
    }
    setState(() => _paying = true);
    try {
      final MyFatoorahPaymentResult? result =
          await MyFatoorahPaymentService.pay(
        context: context,
        amount: kConsultationFeeAed,
        allowConsultation: true,
      );
      if (!mounted) return;
      if (result == null) return; // cancelled
      if (result.success) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: radius(16)),
            title: Text(languages.lblDone, style: boldTextStyle()),
            content: Text(
              languages.lblConsultationSuccess,
              style: primaryTextStyle(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  languages.lblConfirm,
                  style: boldTextStyle(color: primaryColor),
                ),
              ),
            ],
          ),
        );
        if (mounted) finish(context);
      } else {
        toast(
          result.message.validate(value: languages.lblSomethingWentWrong),
        );
      }
    } on Object catch (e) {
      toast(e.toString());
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      appBar: appBarWidget(
        languages.lblConsultationBooking,
        context: context,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? darkCardColor : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : lightDividerColor,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.support_agent_rounded,
                            color: primaryColor,
                          ),
                        ),
                        12.width,
                        Expanded(
                          child: Text(
                            languages.lblConsultationBooking,
                            style: boldTextStyle(size: 18),
                          ),
                        ),
                      ],
                    ),
                    14.height,
                    Text(
                      languages.lblConsultationBookingSubtitle,
                      style: secondaryTextStyle(size: 13),
                    ),
                    12.height,
                    Text(
                      languages.lblConsultationIncludes,
                      style: primaryTextStyle(size: 13),
                    ),
                    10.height,
                    Text(
                      languages.lblConsultationDuration,
                      style: boldTextStyle(size: 13, color: primaryColor),
                    ),
                    16.height,
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            languages.lblConsultationFee,
                            style: secondaryTextStyle(),
                          ).expand(),
                          Text(
                            '${kConsultationFeeAed.toStringAsFixed(0)} $MYFATOORAH_CURRENCY',
                            style: boldTextStyle(size: 18, color: primaryColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: AppButton(
                text: languages.lblBookConsultation,
                color: primaryColor,
                width: context.width(),
                height: 46,
                elevation: 0,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: _paying ? null : _book,
              ),
            ),
          ),
          if (_paying) const Loader().center(),
        ],
      ),
    );
  }
}
