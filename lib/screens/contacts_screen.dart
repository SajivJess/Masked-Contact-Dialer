import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/contact_model.dart';
import '../providers/contact_provider.dart';
import '../providers/service_providers.dart';
import '../services/call_service.dart';
import 'contact_detail_screen.dart';
import 'add_contact_screen.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(contactProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Masked Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ContactSearchDelegate(ref),
              );
            },
          ),
        ],
      ),
      body: contacts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.contacts_outlined,
                    size: 80,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No contacts yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first masked contact',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];
                return ContactListTile(contact: contact);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddContactScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Contact'),
      ),
    );
  }
}

class ContactListTile extends ConsumerWidget {
  final ContactModel contact;

  const ContactListTile({super.key, required this.contact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callService = ref.read(callServiceProvider);
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Text(
          contact.displayName.isNotEmpty ? contact.displayName[0].toUpperCase() : '?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(contact.displayName),
      subtitle: Text(contact.displayNumber),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () => _makeCall(context, callService),
            tooltip: 'Call',
          ),
          IconButton(
            icon: const Icon(Icons.message),
            onPressed: () => _sendSMS(context, callService),
            tooltip: 'Message',
          ),
        ],
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ContactDetailScreen(contact: contact),
          ),
        );
      },
    );
  }

  Future<void> _makeCall(BuildContext context, CallService callService) async {
    print('=== CALL BUTTON PRESSED (Contacts Screen) ===');
    
    // Check phone permission first
    final hasPhonePermission = await Permission.phone.request();
    print('Phone permission status: ${hasPhonePermission.isGranted}');
    
    if (!hasPhonePermission.isGranted) {
      print('Phone permission denied!');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Phone permission required to make calls'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    
    // Check overlay permission
    try {
      final platform = MethodChannel('com.example.masked_contact_dialer/call');
      final hasOverlayPermission = await platform.invokeMethod('checkOverlayPermission');
      
      if (!hasOverlayPermission) {
        print('Requesting overlay permission...');
        if (context.mounted) {
          final shouldRequest = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Permission Required'),
              content: const Text(
                'This app needs permission to display over other apps to show masked numbers during calls.\n\n'
                'Please enable "Display over other apps" permission in the next screen.'
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Grant Permission'),
                ),
              ],
            ),
          );
          
          if (shouldRequest == true) {
            await platform.invokeMethod('requestOverlayPermission');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please enable the permission and try again'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        }
        return;
      }
      
      print('Showing overlay...');
      // Show overlay FIRST
      await platform.invokeMethod('showOverlay', {
        'contactName': contact.displayName,
        'maskedNumber': contact.displayNumber,
      });
      
      // Small delay to ensure overlay is visible
      await Future.delayed(const Duration(milliseconds: 500));
      
      print('Making call to real number...');
      // Make the actual call
      await platform.invokeMethod('makeCall', {
        'phoneNumber': contact.realNumber,
      });
      
      print('Call initiated with overlay');
      
      // Listen for call end to hide overlay
      // The overlay will auto-hide when call ends via phone state monitoring
      
    } catch (e) {
      print('Error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _sendSMS(BuildContext context, CallService callService) async {
    final success = await callService.sendSMS(contact);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to send message')),
      );
    }
  }
}

class ContactSearchDelegate extends SearchDelegate<ContactModel?> {
  final WidgetRef ref;

  ContactSearchDelegate(this.ref);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final contacts = ref.watch(contactProvider);
    final results = contacts.where((contact) {
      return contact.displayName.toLowerCase().contains(query.toLowerCase()) ||
          contact.displayNumber.contains(query);
    }).toList();

    if (results.isEmpty) {
      return const Center(child: Text('No contacts found'));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final contact = results[index];
        return ContactListTile(contact: contact);
      },
    );
  }
}
