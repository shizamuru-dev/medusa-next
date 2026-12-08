import 'dart:async';

import 'package:flutter/material.dart';

/// Signals when the user has been inactive for the configured duration.
class ActivityTimeout extends StatefulWidget {
  const ActivityTimeout({super.key, required this.child});

  final Widget child;

  static final ValueNotifier<int> expired = ValueNotifier<int>(0);
  static const duration = Duration(minutes: 90);

  @override
  State<ActivityTimeout> createState() => _ActivityTimeoutState();
}

class _ActivityTimeoutState extends State<ActivityTimeout>
    with WidgetsBindingObserver {
  DateTime _lastActivity = DateTime.now();
  Timer? _timer;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleTimeout();
  }

  void _scheduleTimeout() {
    _timer?.cancel();
    final remaining =
        ActivityTimeout.duration - DateTime.now().difference(_lastActivity);
    if (remaining <= Duration.zero) {
      _expire();
    } else {
      _timer = Timer(remaining, _checkTimeout);
    }
  }

  void _checkTimeout() {
    if (!_expired) _scheduleTimeout();
  }

  void _expire() {
    if (_expired) return;
    _expired = true;
    ActivityTimeout.expired.value++;
  }

  void _recordActivity() {
    _checkTimeout();
    _lastActivity = DateTime.now();
    _expired = false;
    _scheduleTimeout();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkTimeout();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _recordActivity(),
    onPointerSignal: (_) => _recordActivity(),
    child: widget.child,
  );
}
