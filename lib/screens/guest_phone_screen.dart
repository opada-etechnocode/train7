import '../utils/guest_device_id.dart';
import '../utils/shared_import.dart';

/// First-launch guest lead capture (phone) for ads / dashboard guests list.
class GuestPhoneScreen extends StatefulWidget {
  const GuestPhoneScreen({super.key});

  @override
  State<GuestPhoneScreen> createState() => _GuestPhoneScreenState();
}

class _GuestPhoneScreenState extends State<GuestPhoneScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneCont = TextEditingController();
  String _dialCode = countryDail ?? '971';
  String _countryIso = getStringAsync(COUNTRY_CODE, defaultValue: 'AE');
  bool _saving = false;

  @override
  void dispose() {
    _phoneCont.dispose();
    super.dispose();
  }

  Future<void> _continue({bool skip = false}) async {
    if (_saving) return;
    if (skip) {
      await setValue(HAS_CAPTURED_GUEST_PHONE, true);
      if (!mounted) return;
      _goNext();
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final String national = _phoneCont.text.trim().replaceAll(RegExp(r'\D'), '');
    final String phoneNumber = '+$_dialCode$national';
    final String playerId = getStringAsync(PLAYER_ID).validate();
    final String deviceId = await getOrCreateDeviceId();

    try {
      final GuestPhoneResponse res = await saveGuestPhoneApi({
        'phone_number': phoneNumber,
        if (playerId.isNotEmpty) 'player_id': playerId,
        'device_id': deviceId,
      });

      final String savedPhone =
          res.data?.phoneNumber.validate(value: phoneNumber) ?? phoneNumber;
      await setValue(GUEST_PHONE, savedPhone);
      await setValue(GUEST_PHONE_NUMBER, savedPhone);
      if (res.data?.id != null) {
        await setValue(GUEST_ID, res.data!.id.toString());
      }
      final String savedDevice =
          res.data?.deviceId.validate(value: deviceId) ?? deviceId;
      await setValue(DEVICE_ID, savedDevice);
      await setValue(GUEST_COUNTRY_CODE, _countryIso);
      await setValue(GUEST_DIAL_CODE, _dialCode);
      await setValue(HAS_CAPTURED_GUEST_PHONE, true);

      if (res.message.validate().isNotEmpty) {
        toast(res.message);
      }
      if (!mounted) return;
      _goNext();
    } on Object catch (e) {
      log('guest-phone: $e');
      toast(e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _goNext() {
    if (userStore.loginRequired) {
      const SignInScreen(showBack: false).launch<void>(context, isNewTask: true);
    } else {
      const DashboardScreen().launch<void>(context, isNewTask: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      body: SafeArea(
        child: Stack(
          children: [
            Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                children: [
                  Text(
                    languages.lblGuestPhoneTitle,
                    style: boldTextStyle(size: 22),
                  ),
                  8.height,
                  Text(
                    languages.lblGuestPhoneSubtitle,
                    style: secondaryTextStyle(size: 13),
                  ),
                  28.height,
                  Text(
                    languages.lblPhoneNumber,
                    style: secondaryTextStyle(color: textPrimaryColorGlobal),
                  ),
                  6.height,
                  AppTextField(
                    controller: _phoneCont,
                    textFieldType: TextFieldType.PHONE,
                    isValidationRequired: true,
                    keyboardType: TextInputType.phone,
                    decoration: defaultInputDecoration(
                      context,
                      label: languages.lblEnterPhoneNumber,
                      mPrefix: IntrinsicHeight(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CountryCodePicker(
                              initialSelection: _countryIso,
                              showFlag: true,
                              showFlagDialog: true,
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              onChanged: (c) {
                                setState(() {
                                  _dialCode = c.dialCode
                                          ?.replaceAll('+', '') ??
                                      _dialCode;
                                  _countryIso = c.code ?? _countryIso;
                                });
                                setValue(COUNTRY_CODE, _countryIso);
                              },
                              onInit: (c) {
                                if (c == null) return;
                                _dialCode =
                                    c.dialCode?.replaceAll('+', '') ??
                                        _dialCode;
                                _countryIso = c.code ?? _countryIso;
                              },
                            ),
                            VerticalDivider(
                              color: context.dividerColor,
                              thickness: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                    validator: (v) {
                      final String value =
                          (v ?? '').replaceAll(RegExp(r'\D'), '');
                      if (value.isEmpty) return errorThisFieldRequired;
                      if (value.length < 8) {
                        return languages.lblGuestPhoneInvalid;
                      }
                      return null;
                    },
                  ),
                  28.height,
                  AppButton(
                    text: languages.lblContinue,
                    color: primaryColor,
                    width: context.width(),
                    onTap: () => _continue(),
                  ),
                  12.height,
                  TextButton(
                    onPressed: () => _continue(skip: true),
                    child: Text(
                      languages.lblSkip,
                      style: secondaryTextStyle(color: primaryColor),
                    ),
                  ),
                ],
              ),
            ),
            if (_saving) const Loader().center(),
          ],
        ),
      ),
    );
  }
}
