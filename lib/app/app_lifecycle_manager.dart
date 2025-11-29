import 'dart:async';

import 'package:flutter/material.dart';

class SecureAppLifecycleManager extends StatefulWidget {
  final Widget child;
  final VoidCallback onAppPaused;
  final VoidCallback? onAppResumed;
  final Duration? autoLockDuration;
  final bool clearStackOnBackground;
  final Widget? securityOverlay;

  const SecureAppLifecycleManager({
    super.key,
    required this.child,
    required this.onAppPaused,
    this.onAppResumed,
    this.autoLockDuration,
    this.clearStackOnBackground = true,
    this.securityOverlay,
  });

  @override
  State<SecureAppLifecycleManager> createState() =>
      _SecureAppLifecycleManagerState();
}

class _SecureAppLifecycleManagerState extends State<SecureAppLifecycleManager>
    with WidgetsBindingObserver {
  Timer? _autoLockTimer;
  Timer? _pauseDebounceTimer;
  DateTime? _pausedAt;
  bool _isExpectingSystemOverlay = false;
  bool _showSecurityOverlay = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _autoLockTimer?.cancel();
    _pauseDebounceTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.inactive:
        // App is transitioning - show security overlay immediately
        if (!_isExpectingSystemOverlay && widget.securityOverlay != null) {
          setState(() {
            _showSecurityOverlay = true;
          });
          debugPrint('🔒 Security overlay shown');
        }
        break;
      case AppLifecycleState.paused:
        _handleAppPaused();
        break;
      case AppLifecycleState.resumed:
        _handleAppResumed();
        break;
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _handleAppPaused() {
    _pausedAt = DateTime.now();
    debugPrint('🔒 App went to background at $_pausedAt');

    // Show security overlay immediately if not already shown
    if (!_isExpectingSystemOverlay &&
        widget.securityOverlay != null &&
        !_showSecurityOverlay) {
      setState(() {
        _showSecurityOverlay = true;
      });
    }

    // Cancel any existing timer
    _pauseDebounceTimer?.cancel();

    // Wait 500ms before clearing stack - if app resumes quickly (camera/gallery),
    // this will be cancelled
    _pauseDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (!_isExpectingSystemOverlay && widget.clearStackOnBackground) {
        debugPrint('🔒 Clearing navigation stack - app was truly backgrounded');
        widget.onAppPaused();
      }
    });

    if (widget.autoLockDuration != null) {
      _autoLockTimer?.cancel();
      _autoLockTimer = Timer(widget.autoLockDuration!, () {
        debugPrint('🔐 Auto-lock triggered');
      });
    }
  }

  void _handleAppResumed() {
    // Cancel the debounce timer - app came back quickly
    _pauseDebounceTimer?.cancel();
    _autoLockTimer?.cancel();

    if (_pausedAt != null) {
      final duration = DateTime.now().difference(_pausedAt!);
      debugPrint('🔓 App resumed after ${duration.inSeconds} seconds');

      // If resumed very quickly (< 500ms), it was likely camera/gallery
      if (duration.inMilliseconds < 500) {
        debugPrint('✅ Quick resume - likely system overlay (camera/gallery)');
      }

      // Optional: Require re-authentication if app was in background too long
      if (duration.inMinutes > 5) {
        debugPrint(
          '⚠️ App was in background for ${duration.inMinutes} minutes',
        );
        // You can trigger additional security here if needed
      }
    }

    // Hide security overlay
    if (_showSecurityOverlay) {
      setState(() {
        _showSecurityOverlay = false;
      });
      debugPrint('🔓 Security overlay hidden');
    }

    widget.onAppResumed?.call();
    _pausedAt = null;
    _isExpectingSystemOverlay = false;
  }

  // Call this method before opening camera/gallery
  void expectSystemOverlay() {
    _isExpectingSystemOverlay = true;
    // Reset the flag after 10 seconds in case something goes wrong
    Timer(const Duration(seconds: 10), () {
      _isExpectingSystemOverlay = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_showSecurityOverlay && widget.securityOverlay != null)
          Positioned.fill(child: widget.securityOverlay!),
      ],
    );
  }
}

// Global key to access the lifecycle manager
final lifecycleManagerKey = GlobalKey<_SecureAppLifecycleManagerState>();
