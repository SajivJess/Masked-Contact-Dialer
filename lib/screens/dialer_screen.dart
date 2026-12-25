import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/service_providers.dart';
import '../services/call_service.dart';

class DialerScreen extends ConsumerStatefulWidget {
  const DialerScreen({super.key});

  @override
  ConsumerState<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends ConsumerState<DialerScreen> {
  String _phoneNumber = '';

  void _addDigit(String digit) {
    setState(() {
      _phoneNumber += digit;
    });
  }

  void _deleteDigit() {
    if (_phoneNumber.isNotEmpty) {
      setState(() {
        _phoneNumber = _phoneNumber.substring(0, _phoneNumber.length - 1);
      });
    }
  }

  void _clearAll() {
    setState(() {
      _phoneNumber = '';
    });
  }

  Future<void> _makeCall(BuildContext context, CallService callService) async {
    if (_phoneNumber.isEmpty) return;

    final success = await callService.makeDirectCall(_phoneNumber);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to make call')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final callService = ref.read(callServiceProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dialer'),
        actions: [
          if (_phoneNumber.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: _clearAll,
              tooltip: 'Clear',
            ),
        ],
      ),
      body: Column(
        children: [
          // Phone number display
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _phoneNumber.isEmpty ? 'Enter number' : _phoneNumber,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontSize: 32,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 2,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Dialpad
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildDialRow(['1', '2', '3']),
                  _buildDialRow(['4', '5', '6']),
                  _buildDialRow(['7', '8', '9']),
                  _buildDialRow(['*', '0', '#']),
                ],
              ),
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Backspace button
                IconButton(
                  icon: const Icon(Icons.backspace_outlined),
                  iconSize: 32,
                  onPressed: _phoneNumber.isNotEmpty ? _deleteDigit : null,
                ),

                // Call button
                FloatingActionButton.large(
                  onPressed: _phoneNumber.isNotEmpty 
                      ? () => _makeCall(context, callService)
                      : null,
                  backgroundColor: _phoneNumber.isNotEmpty
                      ? Colors.green
                      : Colors.grey,
                  child: const Icon(Icons.call, size: 32),
                ),

                // Add to contacts button
                IconButton(
                  icon: const Icon(Icons.person_add_outlined),
                  iconSize: 32,
                  onPressed: _phoneNumber.isNotEmpty
                      ? () {
                          // TODO: Implement add to contacts
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Add to contacts - Coming soon'),
                            ),
                          );
                        }
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map((digit) => _buildDialButton(digit)).toList(),
    );
  }

  Widget _buildDialButton(String digit) {
    final subText = _getSubText(digit);

    return SizedBox(
      width: 80,
      height: 80,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _addDigit(digit),
          customBorder: const CircleBorder(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                digit,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w300,
                ),
              ),
              if (subText != null)
                Text(
                  subText,
                  style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String? _getSubText(String digit) {
    const Map<String, String> subTexts = {
      '2': 'ABC',
      '3': 'DEF',
      '4': 'GHI',
      '5': 'JKL',
      '6': 'MNO',
      '7': 'PQRS',
      '8': 'TUV',
      '9': 'WXYZ',
      '0': '+',
    };
    return subTexts[digit];
  }
}
