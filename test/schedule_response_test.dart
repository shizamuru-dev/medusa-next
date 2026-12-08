import 'package:flutter_test/flutter_test.dart';
import 'package:medusa_next/presentation/pages/schedule_page.dart';

void main() {
  test('extracts date-keyed days from the API schedule payload', () {
    final days = <String, dynamic>{
      '30.11.2026 Понедельник (сегодня)': [
        {'number': 1, 'name': 'Производственная практика'},
      ],
    };
    final payload = {
      'metadata': {'timestamp': '2026-11-30 15:02:29'},
      'schedule': days,
    };

    expect(scheduleDaysFromResponse(payload), days);
  });

  test('keeps already unwrapped schedules intact', () {
    final days = <String, dynamic>{'23.11.2026 Понедельник': <dynamic>[]};

    expect(scheduleDaysFromResponse(days), days);
  });
}
