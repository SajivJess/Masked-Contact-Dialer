import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../models/contact_model.dart';

class OutgoingCallScreen extends StatefulWidget {
  final ContactModel contact;
  
  const OutgoingCallScreen({
    super.key,
    required this.contact,
  });

  @override
  State<OutgoingCallScreen> createState() => _OutgoingCallScreenState();
}

class _OutgoingCallScreenState extends State<OutgoingCallScreen> {
  static const platform = MethodChannel('com.example.masked_contact_dialer/call');
  
  bool _callInitiated = false;
  int _callDuration = 0;
  Timer? _callTimer;
  String _callState = 'Calling...';

  @override
  void initState() {
    super.initState();
    // Wait a moment to show the UI, then initiate the call
    Future.delayed(const Duration(milliseconds: 500), () {
      _initiateCall();
    });
    _startCallTimer();
  }

  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_callInitiated) {
        setState(() {
          _callDuration++;
        });
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _initiateCall() async {
    try {
      setState(() {
        _callInitiated = true;
        _callState = 'Connecting...';
      });
      
      // Make the actual call
      await platform.invokeMethod('makeCall', {
        'phoneNumber': widget.contact.realNumber,
      });
      
      // Keep the screen open for a bit to show the UI
      await Future.delayed(const Duration(seconds: 2));
      
      // Close this screen after the system call UI appears
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _callState = 'Call Failed';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to make call: $e')),
        );
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.of(context).pop();
        });
      }
    }
  }

  Future<void> _endCall() async {
    _callTimer?.cancel();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            
            // Call state indicator
            Text(
              _callState,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
            
            // Caller avatar
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.blue,
              child: Text(
                widget.contact.displayName.isNotEmpty 
                    ? widget.contact.displayName[0].toUpperCase() 
                    : '?',
                style: const TextStyle(
                  fontSize: 48,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Caller name (MASKED)
            Text(
              widget.contact.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 8),
            
            // Phone number (MASKED - showing displayNumber, NOT realNumber)
            Text(
              widget.contact.displayNumber,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            
            // Call duration
            if (_callInitiated && _callDuration > 0)
              Text(
                _formatDuration(_callDuration),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 20,
                ),
              ),
            
            const Spacer(),
            
            // Privacy indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock, color: Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Calling via masked number',
                    style: TextStyle(
                      color: Colors.green[300],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // End call button
            Column(
              children: [
                Material(
                  color: Colors.red,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: _endCall,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 70,
                      height: 70,
                      child: Icon(Icons.call_end, color: Colors.white, size: 35),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'End Call',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
