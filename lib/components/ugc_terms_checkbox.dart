import '../utils/shared_import.dart';

/// Mandatory EULA / community guidelines acceptance (Guideline 1.2).
class UgcTermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const UgcTermsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 24,
          width: 24,
          child: Checkbox(
            fillColor: WidgetStatePropertyAll(
              value ? primaryColor : Colors.transparent,
            ),
            shape: RoundedRectangleBorder(borderRadius: radius(4)),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            side: const BorderSide(color: primaryColor),
            activeColor: primaryColor,
            value: value,
            onChanged: (bool? v) => onChanged(v ?? false),
          ),
        ),
        8.width,
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(!value),
            child: RichText(
              text: TextSpan(
                style: secondaryTextStyle(size: 13),
                children: [
                  TextSpan(text: '${languages.lblUgcAgreePrefix} '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: () {
                        const UgcEulaScreen().launch<void>(context);
                      },
                      child: Text(
                        languages.lblUgcEulaTitle,
                        style: boldTextStyle(size: 13, color: primaryColor),
                      ),
                    ),
                  ),
                  TextSpan(text: ' ${languages.lblUgcAgreeSuffix}'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static bool ensureAccepted(bool accepted) {
    if (accepted) return true;
    toast(languages.lblUgcMustAcceptTerms);
    return false;
  }
}
