import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/call_history_entry.dart';
import '../models/contact_model.dart';
import '../providers/call_history_provider.dart';
import '../providers/contact_provider.dart';
import '../providers/service_providers.dart';
import '../services/call_service.dart';

class CallHistoryScreen extends ConsumerWidget {
  const CallHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callLogs = ref.watch(callHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Call History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              _showClearHistoryDialog(context, ref);
            },
            tooltip: 'Clear history',
          ),
        ],
      ),
      body: callLogs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 80,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No call history',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your call history will appear here',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: callLogs.length,
              itemBuilder: (context, index) {
                final log = callLogs[index];
                return CallLogTile(log: log);
              },
            ),
    );
  }

  void _showClearHistoryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear call history?'),
        content: const Text(
          'This will permanently delete all call history. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(callHistoryProvider.notifier).clearHistory();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Call history cleared')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class CallLogTile extends ConsumerWidget {
  final CallHistoryEntry log;

  const CallLogTile({super.key, required this.log});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Look up the contact
    final contacts = ref.watch(contactProvider);
    final callService = ref.read(callServiceProvider);
    final contact = contacts.cast<ContactModel?>().firstWhere(
          (c) => c?.id == log.contactId,
          orElse: () => null,
        );

    final displayName = contact?.displayName ?? 'Unknown';
    final displayNumber = contact?.displayNumber ?? 'Unknown';

    return ListTile(
      leading: const CircleAvatar(
        backgroundColor: Colors.blue,
        child: Icon(
          Icons.call_made,
          color: Colors.white,
          size: 20,
        ),
      ),
      title: Text(displayName),
      subtitle: Text(
        '$displayNumber • ${DateFormat('h:mm a').format(log.timestamp)}',
      ),
      trailing: IconButton(
        icon: const Icon(Icons.call),
        onPressed: contact != null 
            ? () => _makeCall(context, callService, contact) 
            : null,
        tooltip: 'Call back',
      ),
    );
  }

  Future<void> _makeCall(
    BuildContext context,
    CallService callService,
    ContactModel contact,
  ) async {
    final success = await callService.makeCall(contact);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to make call')),
      );
    }
  }
}
