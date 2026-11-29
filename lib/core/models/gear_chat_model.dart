/// Supported verified Drift UI workflows Gear can propose (with explicit user confirmation).
enum GearSuggestedAction {
  addReminder,
  logCost,
  editPuc,
  editInsurance,
  editDl,
  openCheckups,
  openRenewals,
}

GearSuggestedAction? parseGearSuggestedAction(String? raw) {
  switch (raw) {
    case 'add_reminder':
      return GearSuggestedAction.addReminder;
    case 'log_cost':
      return GearSuggestedAction.logCost;
    case 'edit_puc':
      return GearSuggestedAction.editPuc;
    case 'edit_insurance':
      return GearSuggestedAction.editInsurance;
    case 'edit_dl':
      return GearSuggestedAction.editDl;
    case 'open_checkups':
      return GearSuggestedAction.openCheckups;
    case 'open_renewals':
      return GearSuggestedAction.openRenewals;
    default:
      return null;
  }
}

/// Single chat message displayed in the Gear assistant sheet.
class GearMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isError;
  final GearSuggestedAction? suggestedAction;
  final String? actionLabel;
  final List<String> quickReplies;

  const GearMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
    this.suggestedAction,
    this.actionLabel,
    this.quickReplies = const [],
  });
}

/// Structured response returned by the Gear backend Edge Function (`gear-chat`).
class GearChatResponse {
  final String reply;
  final String? scopedUserId;
  final GearSuggestedAction? suggestedAction;
  final String? actionLabel;
  final List<String> quickReplies;

  const GearChatResponse({
    required this.reply,
    this.scopedUserId,
    this.suggestedAction,
    this.actionLabel,
    this.quickReplies = const [],
  });

  factory GearChatResponse.fromJson(Map<String, dynamic> json) {
    final rawReplies = json['quickReplies'];
    return GearChatResponse(
      reply: json['reply']?.toString() ?? '',
      scopedUserId: json['scopedUserId']?.toString(),
      suggestedAction:
          parseGearSuggestedAction(json['suggestedAction']?.toString()),
      actionLabel: json['actionLabel']?.toString(),
      quickReplies: rawReplies is List
          ? rawReplies.map((e) => e.toString()).toList()
          : const [],
    );
  }
}
