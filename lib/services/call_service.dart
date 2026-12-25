import '../models/contact_model.dart';

/// Abstract interface for making phone calls and sending SMS.
///
/// Implementations handle the actual platform-specific call/SMS logic.
abstract class CallService {
  /// Makes a call to a contact using their real number.
  ///
  /// The UI shows the masked number, but the actual call is made to the real number.
  /// Returns true if the call was initiated successfully.
  Future<bool> makeCall(ContactModel contact);

  /// Makes a call to a phone number directly (from dialer).
  ///
  /// This is used when dialing a number manually without a contact.
  Future<bool> makeDirectCall(String phoneNumber);

  /// Sends an SMS to a contact using their real number.
  Future<bool> sendSMS(ContactModel contact, {String? body});

  /// Sends an SMS to a phone number directly.
  Future<bool> sendDirectSMS(String phoneNumber, {String? body});

  /// Gets the contact by masked number.
  ContactModel? getContactByMaskedNumber(String maskedNumber);

  /// Gets the contact by real number.
  ContactModel? getContactByRealNumber(String realNumber);
}
