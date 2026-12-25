import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:masked_contact_dialer/models/call_history_entry.dart';
import 'package:masked_contact_dialer/models/category_model.dart';
import 'package:masked_contact_dialer/models/contact_model.dart';
import 'package:masked_contact_dialer/services/call_service_impl.dart';
import 'package:masked_contact_dialer/services/hive_storage_service.dart';
import 'package:masked_contact_dialer/utils/constants.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Box<ContactModel> contactBox;
  late Box<CallHistoryEntry> callHistoryBox;
  late Box<CategoryModel> categoryBox;
  late Box<dynamic> settingsBox;
  late HiveStorageService storageService;
  late CallServiceImpl callService;

  const callChannel = MethodChannel('com.example.masked_contact_dialer/call');
  const permissionChannel =
      MethodChannel('flutter.baseflow.com/permissions/methods');

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('call_service_test_');
    Hive.init(tempDir.path);

    if (!Hive.isAdapterRegistered(HiveTypeIds.contactModel)) {
      Hive.registerAdapter(ContactModelAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.callHistoryEntry)) {
      Hive.registerAdapter(CallHistoryEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.categoryModel)) {
      Hive.registerAdapter(CategoryModelAdapter());
    }

    contactBox = await Hive.openBox<ContactModel>(HiveBoxes.contacts);
    callHistoryBox =
        await Hive.openBox<CallHistoryEntry>(HiveBoxes.callHistory);
    categoryBox = await Hive.openBox<CategoryModel>(HiveBoxes.categories);
    settingsBox = await Hive.openBox<dynamic>(HiveBoxes.settings);

    storageService = HiveStorageService(
      contactBox: contactBox,
      callHistoryBox: callHistoryBox,
      categoryBox: categoryBox,
      settingsBox: settingsBox,
    );
    callService = CallServiceImpl(storageService);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(callChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionChannel, null);
    await contactBox.close();
    await callHistoryBox.close();
    await categoryBox.close();
    await settingsBox.close();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  ContactModel makeContact({
    String id = 'c1',
    String displayName = 'Alex Masked',
    String displayNumber = '555-0100',
    String realNumber = '+15551234567',
  }) {
    final now = DateTime.now();
    return ContactModel(
      id: id,
      displayName: displayName,
      displayNumber: displayNumber,
      realNumber: realNumber,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('Contact lookup', () {
    test('finds contact by masked displayNumber and realNumber', () async {
      final contact = makeContact();
      await storageService.addContact(contact);

      expect(callService.getContactByMaskedNumber('555-0100')?.id, 'c1');
      expect(callService.getContactByRealNumber('+15551234567')?.id, 'c1');
      expect(callService.getContactByMaskedNumber('000-0000'), isNull);
    });
  });

  group('Native channel calls & permissions', () {
    test('canMakeCalls returns platform channel value', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(callChannel, (call) async {
        if (call.method == 'canMakeCalls') return true;
        return null;
      });

      expect(await callService.canMakeCalls(), isTrue);
    });

    test('makeCall logs call history when permission granted', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(permissionChannel, (call) async {
        if (call.method == 'checkPermissionStatus') return 1; // granted
        return null;
      });

      final contact = makeContact();
      final result = await callService.makeCall(contact);

      expect(result, isTrue);
      final history = storageService.getCallHistory();
      expect(history.length, 1);
      expect(history.first.contactId, 'c1');
      expect(history.first.callMode, 'ACTION_CALL');
    });

    test('makeDirectCall invokes native makeCall with real number', () async {
      String? invokedNumber;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(permissionChannel, (call) async {
        if (call.method == 'checkPermissionStatus') return 1;
        return null;
      });
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(callChannel, (call) async {
        if (call.method == 'makeCall') {
          invokedNumber = (call.arguments as Map)['phoneNumber'] as String?;
          return true;
        }
        return null;
      });

      final ok = await callService.makeDirectCall('+15551234567');
      expect(ok, isTrue);
      expect(invokedNumber, '+15551234567');
    });
  });
}
