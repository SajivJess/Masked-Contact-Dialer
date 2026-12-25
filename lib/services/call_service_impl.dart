import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../models/contact_model.dart';
import '../models/call_history_entry.dart';
import 'call_service.dart';
import 'storage_service.dart';

/// Concrete [CallService] implementation using native Android calling.
///
/// This service makes calls using ACTION_CALL which initiates calls directly.
class CallServiceImpl implements CallService {
  final StorageService _storageService;
  static const _uuid = Uuid();
  static const platform = MethodChannel('com.example.masked_contact_dialer/call');

  CallServiceImpl(this._storageService);

  @override
  Future<bool> makeCall(ContactModel contact) async {
    try {
      // Check and request permission
      final hasPermission = await _checkAndRequestPermission();
      if (!hasPermission) {
        return false;
      }
      
      // Log the call in history BEFORE making the call
      await _logCall(contact.id);

      // Return true to indicate we're ready to show the call screen
      // The actual call will be initiated from the call screen
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> makeDirectCall(String phoneNumber) async {
    try {
      // Check and request permission
      final hasPermission = await _checkAndRequestPermission();
      if (!hasPermission) {
        return false;
      }
      
      final result = await platform.invokeMethod('makeCall', {
        'phoneNumber': phoneNumber,
      });
      
      return result as bool;
    } catch (e) {
      return false;
    }
  }

  Future<bool> _checkAndRequestPermission() async {
    // Check if permission is already granted
    var status = await Permission.phone.status;
    
    if (status.isGranted) {
      return true;
    }
    
    // Request permission
    status = await Permission.phone.request();
    
    return status.isGranted;
  }

  @override
  Future<bool> sendSMS(ContactModel contact, {String? body}) async {
    return false;
  }

  @override
  Future<bool> sendDirectSMS(String phoneNumber, {String? body}) async {
    return false;
  }

  @override
  ContactModel? getContactByMaskedNumber(String maskedNumber) {
    final allContacts = _storageService.getAllContacts();
    try {
      return allContacts.firstWhere(
        (contact) => contact.displayNumber == maskedNumber,
      );
    } catch (e) {
      return null;
    }
  }

  @override
  ContactModel? getContactByRealNumber(String realNumber) {
    final allContacts = _storageService.getAllContacts();
    try {
      return allContacts.firstWhere(
        (contact) => contact.realNumber == realNumber,
      );
    } catch (e) {
      return null;
    }
  }

  /// Logs a call in the call history.
  Future<void> _logCall(String contactId) async {
    final entry = CallHistoryEntry(
      id: _uuid.v4(),
      contactId: contactId,
      timestamp: DateTime.now(),
      callMode: 'ACTION_CALL',
    );
    
    await _storageService.logCall(entry);
  }
  
  /// Check if the app can make calls
  Future<bool> canMakeCalls() async {
    try {
      final result = await platform.invokeMethod('canMakeCalls');
      return result as bool;
    } catch (e) {
      return false;
    }
  }
}
