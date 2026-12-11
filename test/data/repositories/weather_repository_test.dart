import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/data/repositories/weather_repository.dart';

void main() {
  group('resolveBaseDateTime', () {
    test('44분까지는 한 시간 전 30분 발표분을 쓴다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2026, 12, 11, 14, 44));
      expect(base.date, '20261211');
      expect(base.time, '1330');
    });

    test('45분부터는 같은 시각 30분 발표분을 쓴다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2026, 12, 11, 14, 45));
      expect(base.date, '20261211');
      expect(base.time, '1430');
    });

    test('자정 직후에는 전날 23:30 발표분을 쓴다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2026, 12, 11, 0, 10));
      expect(base.date, '20261210');
      expect(base.time, '2330');
    });

    test('1월 1일 자정 직후에는 전년도 12월 31일 23:30이 된다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2027, 1, 1, 0, 44));
      expect(base.date, '20261231');
      expect(base.time, '2330');
    });

    test('00:45부터는 당일 00:30 발표분을 쓴다', () {
      final base = WeatherRepository.resolveBaseDateTime(DateTime(2026, 12, 11, 0, 45));
      expect(base.date, '20261211');
      expect(base.time, '0030');
    });
  });
}
