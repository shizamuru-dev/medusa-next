// Example of using the debug logging system
//
// Run: flutter run
//
// View logs in the console

import 'package:flutter/material.dart';

import '../../core/utils/logger.dart';

class LoggingExamplePage extends StatefulWidget {
  const LoggingExamplePage({super.key});

  @override
  State<LoggingExamplePage> createState() => _LoggingExamplePageState();
}

class _LoggingExamplePageState extends State<LoggingExamplePage> {
  @override
  void initState() {
    super.initState();
    _demonstrateLogging();
  }

  void _demonstrateLogging() {
    AppLogger.info('Example page initialized');

    // Info logs
    AppLogger.info('User session started', tag: 'Auth');

    // Success logs
    AppLogger.success('Data loaded successfully', tag: 'Repository');

    // Warning logs
    AppLogger.warning('Cache miss for key: schedule_123', tag: 'Cache');

    // Debug logs
    AppLogger.debug('Processing user input', tag: 'UI');

    // Error logs
    AppLogger.error(
      'Failed to fetch schedule',
      tag: 'Network',
      error: Exception('Connection timeout'),
    );

    // Network request log
    AppLogger.request(
      'GET',
      '/groups/12/schedules',
      queryParameters: {'week': '1'},
    );

    // Network response log
    AppLogger.response(200, '/groups/12/schedules', {
      'schedules': <dynamic>[],
    }, duration: 150);

    // Network error log
    AppLogger.networkError(
      'POST',
      '/mail/connect',
      500,
      'Internal server error',
    );

    // Repository call log
    AppLogger.repositoryCall(
      'ScheduleRepository',
      'getSchedule',
      parameters: {'groupId': 12},
    );

    // BLoC event log
    AppLogger.blocEvent('ScheduleBloc', 'ScheduleLoadingEvent(groupId: 12)');

    // BLoC state log
    AppLogger.blocState(
      'ScheduleBloc',
      'ScheduleLoadedState(schedules: [...])',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debug Logging Example')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Check the console for logging examples',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                AppLogger.info('Button pressed!', tag: 'UI');
              },
              child: const Text('Log Button Click'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                AppLogger.success('Action completed!', tag: 'UI');
              },
              child: const Text('Log Success'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                AppLogger.error(
                  'An error occurred!',
                  tag: 'UI',
                  error: Exception('Test error'),
                );
              },
              child: const Text('Log Error'),
            ),
          ],
        ),
      ),
    );
  }
}
