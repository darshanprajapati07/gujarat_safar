import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/verification_status.dart';

/// Whether unverified content may be shown. Debug builds only, so the field
/// team can preview drafts; release builds never show them.
final showDraftContentProvider = Provider<bool>((ref) => kDebugMode);

abstract final class ContentPolicy {
  static bool isPublishable(VerificationStatus status) =>
      status == VerificationStatus.verified;

  static bool isVisible(
      VerificationStatus status, {
        required bool showDrafts,
      }) =>
      isPublishable(status) || showDrafts;
  /// Contact details need the artisan's consent AND a verified record.
  static bool canShowContact(
      VerificationStatus status, {
        required bool consent,
      }) =>
      consent && isPublishable(status);
  /// Price and availability appear only on verified products.
  static bool canShowPrice(VerificationStatus status) => isPublishable(status);
}