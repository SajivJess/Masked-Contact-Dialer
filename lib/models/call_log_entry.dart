// Type alias and extensions for call history
import 'call_history_entry.dart';

enum CallType {
  incoming,
  outgoing,
  missed,
}

// Extension to provide additional functionality
extension CallLogEntryExtension on CallHistoryEntry {
  CallType get callType {
    // For now, all calls are outgoing since we're initiating them
    return CallType.outgoing;
  }

  String? get phoneNumber => null; // Will be looked up from contact
  String? get contactName => null; // Will be looked up from contact
  Duration? get duration => null; // Not tracked yet
}
