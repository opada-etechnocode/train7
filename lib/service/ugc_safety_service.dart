import '../utils/shared_import.dart';

/// Local + server-side helpers for App Store Guideline 1.2 (UGC safety).
class UgcSafetyService {
  UgcSafetyService._();

  static List<int> get blockedUserIds {
    final String raw = getStringAsync(BLOCKED_USER_IDS);
    if (raw.isEmpty) return <int>[];
    return raw
        .split(',')
        .map((e) => int.tryParse(e.trim()) ?? 0)
        .where((id) => id > 0)
        .toList();
  }

  static Future<void> _persist(List<int> ids) async {
    final unique = ids.toSet().toList()..sort();
    await setValue(BLOCKED_USER_IDS, unique.join(','));
  }

  static bool isUserBlocked(int? userId) {
    if (userId == null || userId <= 0) return false;
    return blockedUserIds.contains(userId);
  }

  static bool isPostBlocked(PostData post) {
    final int? uid = post.userId ?? post.users?.id;
    return isUserBlocked(uid);
  }

  static List<PostData> filterPosts(Iterable<PostData> posts) =>
      posts.where((p) => !isPostBlocked(p)).toList();

  /// Blocks a user locally (instant feed hide) and notifies the developer.
  static Future<void> blockUser({
    required int userId,
    String? userName,
    int? postingId,
    String? reason,
  }) async {
    if (userId <= 0 || userId == userStore.userId) return;

    final List<int> ids = List<int>.from(blockedUserIds);
    if (!ids.contains(userId)) {
      ids.add(userId);
      await _persist(ids);
    }

    final String reportReason = reason.validate(
      value:
          'Blocked abusive user #$userId'
          '${userName.validate().isNotEmpty ? ' ($userName)' : ''}. '
          'Zero tolerance for objectionable / abusive behavior.',
    );

    try {
      await reportApi({
        'posting_id': postingId ?? 0,
        'reason': reportReason,
        'blocked_user_id': userId,
        'type': 'block_user',
      });
    } on Object catch (e) {
      log('UgcSafetyService.blockUser notify error: $e');
    }

    LiveStream().emit(UGC_USER_BLOCKED, userId);
  }

  static Future<void> unblockUser(int userId) async {
    final List<int> ids = List<int>.from(blockedUserIds)..remove(userId);
    await _persist(ids);
    LiveStream().emit(UGC_USER_BLOCKED, userId);
  }

  /// Reports objectionable content and notifies the developer via API.
  static Future<bool> reportContent({
    required int postingId,
    required String reason,
    int? authorUserId,
  }) async {
    try {
      final FitnessBaseResponse value = await reportApi({
        'posting_id': postingId,
        'reason': reason,
        if (authorUserId != null) 'reported_user_id': authorUserId,
        'type': 'report_content',
      });
      toast(value.message.validate(value: languages.lblReportSubmitted));
      LiveStream().emit(UGC_CONTENT_REPORTED, postingId);
      return true;
    } on Object catch (e) {
      toast(e.toString());
      return false;
    }
  }

  static Future<void> acceptUgcTerms() async {
    await setValue(HAS_ACCEPTED_UGC_TERMS, true);
  }

  static bool get hasAcceptedUgcTerms => getBoolAsync(HAS_ACCEPTED_UGC_TERMS);
}
