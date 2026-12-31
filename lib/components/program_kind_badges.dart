import '../models/check_in_models.dart';
import '../utils/shared_import.dart';

class ProgramKindBadges extends StatelessWidget {
  final ProgramMeta meta;
  final bool showPrice;

  const ProgramKindBadges({
    super.key,
    required this.meta,
    this.showPrice = true,
  });

  @override
  Widget build(BuildContext context) {
    final List<Widget> chips = [];
    final String? kind = meta.programKind;
    if (kind == 'assigned') {
      chips.add(_chip(languages.lblProgramAssigned, Icons.assignment_ind));
    } else if (kind == 'follow_up') {
      chips.add(_chip(languages.lblProgramFollowUp, Icons.support_agent));
    } else if (kind == 'catalog') {
      chips.add(_chip(languages.lblProgramCatalog, Icons.storefront));
    }
    if (meta.hasFollowUp == true) {
      chips.add(_chip(languages.lblFollowUpBadge, Icons.verified_user));
    }
    if (meta.checkInEveryDays != null && meta.checkInEveryDays! > 0) {
      chips.add(
        _chip(
          '${languages.lblCheckInEveryDays} ${meta.checkInEveryDays} ${languages.lblDaysUnit}',
          Icons.event_repeat,
        ),
      );
    }
    if (showPrice && meta.isCatalog && meta.price != null) {
      chips.add(
        _chip(
          '${meta.price} ${userStore.currencyCode.validate(value: 'AED')}',
          Icons.payments_outlined,
        ),
      );
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 6, runSpacing: 6, children: chips);
  }

  Widget _chip(String text, IconData icon) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: primaryColor),
            4.width,
            Text(
              text,
              style: secondaryTextStyle(size: 11, color: primaryColor),
            ),
          ],
        ),
      );
}
