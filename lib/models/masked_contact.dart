// This file provides a type alias for backward compatibility
// The actual model is ContactModel
import 'contact_model.dart';

// Type alias for convenience
typedef MaskedContact = ContactModel;

// Extension to provide familiar property names
extension MaskedContactExtension on ContactModel {
  String get name => displayName;
  String get maskedNumber => displayNumber;
}
