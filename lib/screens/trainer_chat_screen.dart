import '../utils/shared_import.dart';

class TrainerChatScreen extends StatefulWidget {
  final String? planType;
  final int? planId;

  const TrainerChatScreen({super.key, this.planType, this.planId});

  @override
  State<TrainerChatScreen> createState() => _TrainerChatScreenState();
}

class _TrainerChatScreenState extends State<TrainerChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  List<TrainerChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _loadUnread();
  }

  Future<void> _loadUnread() async {
    try {
      final TrainerChatUnreadResponse res = await getTrainerChatUnreadApi();
      if (!mounted) return;
      setState(() => _unread = res.unreadCount);
    } catch (_) {}
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final TrainerChatListResponse res = await getTrainerChatListApi(
        planType: widget.planType,
        planId: widget.planId,
      );
      if (!mounted) return;
      setState(() {
        _messages = res.data ?? [];
        _loading = false;
        _unread = 0;
      });
      _jumpBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(e.toString());
    }
  }

  void _jumpBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final String body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await sendTrainerChatApi({
        'body': body,
        if (widget.planType != null) 'plan_type': widget.planType,
        if (widget.planId != null) 'plan_id': widget.planId,
      });
      _input.clear();
      await _load();
    } catch (e) {
      toast(e.toString());
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appStore.isDarkMode;
    return Scaffold(
      backgroundColor: isDark ? darkScaffoldBg : lightScaffoldColor,
      appBar: appBarWidget(
        languages.lblTrainerChat,
        context: context,
        actions: _unread > 0
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(
                    child: Text(
                      '$_unread ${languages.lblUnreadMessages}',
                      style: secondaryTextStyle(size: 12, color: primaryColor),
                    ),
                  ),
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Loader().center()
                : _messages.isEmpty
                    ? NoDataScreen(mTitle: languages.lblNoChatYet).center()
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) {
                          final TrainerChatMessage m = _messages[i];
                          final bool mine = m.isMine;
                          return Align(
                            alignment: mine
                                ? AlignmentDirectional.centerEnd
                                : AlignmentDirectional.centerStart,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              constraints: BoxConstraints(
                                maxWidth: context.width() * 0.75,
                              ),
                              decoration: BoxDecoration(
                                color: mine
                                    ? primaryColor
                                    : (isDark
                                        ? darkCardColor
                                        : Colors.white),
                                borderRadius: BorderRadius.circular(14),
                                border: mine
                                    ? null
                                    : Border.all(
                                        color: isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.08)
                                            : lightDividerColor,
                                      ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!mine)
                                    Text(
                                      languages.lblTrainer,
                                      style: secondaryTextStyle(
                                        size: 11,
                                        color: primaryColor,
                                      ),
                                    ),
                                  Text(
                                    m.body.validate(),
                                    style: primaryTextStyle(
                                      color: mine ? Colors.white : null,
                                      size: 14,
                                    ),
                                  ),
                                  4.height,
                                  Text(
                                    m.createdAt.validate(),
                                    style: secondaryTextStyle(
                                      size: 10,
                                      color: mine
                                          ? Colors.white70
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: BoxDecoration(
                color: isDark ? darkCardColor : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _input,
                      textFieldType: TextFieldType.MULTILINE,
                      minLines: 1,
                      maxLines: 4,
                      decoration: defaultInputDecoration(
                        context,
                        hint: languages.lblTypeMessage,
                      ),
                    ),
                  ),
                  8.width,
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded, color: primaryColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
