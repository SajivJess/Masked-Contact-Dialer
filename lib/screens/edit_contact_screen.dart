import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/contact_model.dart';
import '../providers/contact_provider.dart';

class EditContactScreen extends ConsumerStatefulWidget {
  final ContactModel contact;

  const EditContactScreen({super.key, required this.contact});

  @override
  ConsumerState<EditContactScreen> createState() => _EditContactScreenState();
}

class _EditContactScreenState extends ConsumerState<EditContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _maskedNumberController;
  late final TextEditingController _realNumberController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.contact.displayName);
    _maskedNumberController = TextEditingController(text: widget.contact.displayNumber);
    _realNumberController = TextEditingController(text: widget.contact.realNumber);
    _notesController = TextEditingController(text: widget.contact.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _maskedNumberController.dispose();
    _realNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveContact() {
    if (_formKey.currentState!.validate()) {
      final updatedContact = widget.contact.copyWith(
        displayName: _nameController.text.trim(),
        displayNumber: _maskedNumberController.text.trim(),
        realNumber: _realNumberController.text.trim(),
        notes: () => _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        updatedAt: DateTime.now(),
      );

      ref.read(contactProvider.notifier).update(updatedContact);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${updatedContact.displayName} updated')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Contact'),
        actions: [
          TextButton(
            onPressed: _saveContact,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Avatar
            Center(
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  widget.contact.displayName.isNotEmpty
                      ? widget.contact.displayName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 48,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Name field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Enter contact name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Masked number field
            TextFormField(
              controller: _maskedNumberController,
              decoration: const InputDecoration(
                labelText: 'Masked Number',
                hintText: 'Enter masked phone number',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
                helperText: 'The number that will be displayed',
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a masked number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Real number field
            TextFormField(
              controller: _realNumberController,
              decoration: const InputDecoration(
                labelText: 'Real Number',
                hintText: 'Enter actual phone number',
                prefixIcon: Icon(Icons.phone_android),
                border: OutlineInputBorder(),
                helperText: 'The actual number (kept private)',
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter the real number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Notes field
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Add notes about this contact',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 32),

            // Save button
            FilledButton.icon(
              onPressed: _saveContact,
              icon: const Icon(Icons.save),
              label: const Text('Save Changes'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
