import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

class InCallScreen extends StatefulWidget {
  const InCallScreen({super.key});

  @override
  State<InCallScreen> createState() => _InCallScreenState();
}

class _InCallScreenState extends State<InCallScreen> {
  static const platform = MethodChannel('com.example.masked_contact_dialer/call');
  
  String _callState = 'unknown';
  String _phoneNumber = '';
  String _callerName = '';
  bool _isMuted = false;
  bool _isOnHold = false;
  Timer? _callTimer;
  int _callDuration = 0;

  @override
  void initState() {
    super.initState();
    _initializeCall();
    _startCallTimer();
    
    // Listen for call state changes
    platform.setMethodCallHandler((call) async {
      if (call.method == 'onCallStateChanged') {
        setState(() {
          _callState = call.arguments as String;
        });
        
        if (_callState == 'disconnected') {
          _endCall();
        }
      }
    });
  }

  Future<void> _initializeCall() async {
    try {
      final info = await platform.invokeMethod('getCallerInfo');
      setState(() {
        _phoneNumber = info['phoneNumber'] ?? '';
        _callerName = info['callerName'] ?? '';
        _callState = info['state'] ?? 'unknown';
      });
    } catch (e) {
      print('Error getting caller info: $e');
    }
  }

  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_callState == 'active') {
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

  Future<void> _answerCall() async {
    try {
      await platform.invokeMethod('answerCall');
    } catch (e) {
      print('Error answering call: $e');
    }
  }

  Future<void> _endCall() async {
    try {
      await platform.invokeMethod('endCall');
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('Error ending call: $e');
    }
  }

  Future<void> _toggleMute() async {
    try {
      setState(() {
        _isMuted = !_isMuted;
      });
      await platform.invokeMethod('muteCall', {'mute': _isMuted});
    } catch (e) {
      print('Error toggling mute: $e');
    }
  }

  Future<void> _toggleHold() async {
    try {
      setState(() {
        _isOnHold = !_isOnHold;
      });
      await platform.invokeMethod('holdCall', {'hold': _isOnHold});
    } catch (e) {
      print('Error toggling hold: $e');
    }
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
              _getCallStateText(),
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
                _callerName.isNotEmpty ? _callerName[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 48,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Caller name
            Text(
              _callerName.isNotEmpty ? _callerName : _phoneNumber,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 8),
            
            // Phone number (if name exists)
            if (_callerName.isNotEmpty)
              Text(
                _phoneNumber,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                ),
              ),
            const SizedBox(height: 16),
            
            // Call duration
            if (_callState == 'active')
              Text(
                _formatDuration(_callDuration),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 20,
                ),
              ),
            
            const Spacer(),
            
            // Call controls
            if (_callState == 'ringing')
              _buildRingingControls()
            else if (_callState == 'active' || _callState == 'holding')
              _buildActiveCallControls(),
            
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildRingingControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Decline button
        _buildCallButton(
          icon: Icons.call_end,
          color: Colors.red,
          onPressed: _endCall,
          label: 'Decline',
        ),
        // Answer button
        _buildCallButton(
          icon: Icons.call,
          color: Colors.green,
          onPressed: _answerCall,
          label: 'Answer',
        ),
      ],
    );
  }

  Widget _buildActiveCallControls() {
    return Column(
      children: [
        // Top row controls
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildControlButton(
              icon: _isMuted ? Icons.mic_off : Icons.mic,
              label: 'Mute',
              isActive: _isMuted,
              onPressed: _toggleMute,
            ),
            _buildControlButton(
              icon: Icons.dialpad,
              label: 'Keypad',
              onPressed: () {
                // TODO: Show keypad
              },
            ),
            _buildControlButton(
              icon: Icons.volume_up,
              label: 'Speaker',
              onPressed: () {
                // TODO: Toggle speaker
              },
            ),
          ],
        ),
        const SizedBox(height: 40),
        
        // Bottom row controls
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildControlButton(
              icon: _isOnHold ? Icons.play_arrow : Icons.pause,
              label: _isOnHold ? 'Resume' : 'Hold',
              isActive: _isOnHold,
              onPressed: _toggleHold,
            ),
            _buildControlButton(
              icon: Icons.person_add,
              label: 'Add call',
              onPressed: () {
                // TODO: Add call
              },
            ),
            _buildControlButton(
              icon: Icons.videocam,
              label: 'Video',
              onPressed: () {
                // TODO: Start video
              },
            ),
          ],
        ),
        const SizedBox(height: 60),
        
        // End call button
        _buildCallButton(
          icon: Icons.call_end,
          color: Colors.red,
          onPressed: _endCall,
          label: 'End Call',
          size: 70,
        ),
      ],
    );
  }

  Widget _buildCallButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required String label,
    double size = 70,
  }) {
    return Column(
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, color: Colors.white, size: size * 0.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
    bool isActive = false,
  }) {
    return Column(
      children: [
        Material(
          color: isActive ? Colors.white : Colors.white24,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 60,
              height: 60,
              child: Icon(
                icon,
                color: isActive ? Colors.black : Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  String _getCallStateText() {
    switch (_callState) {
      case 'dialing':
        return 'Calling...';
      case 'ringing':
        return 'Incoming call';
      case 'active':
        return 'Call in progress';
      case 'holding':
        return 'Call on hold';
      case 'disconnected':
        return 'Call ended';
      default:
        return '';
    }
  }
}
