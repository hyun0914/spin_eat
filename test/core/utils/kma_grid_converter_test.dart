import 'package:flutter_test/flutter_test.dart';
import 'package:spin_eat/core/utils/kma_grid_converter.dart';

void main() {
  test('서울시청(37.5665, 126.9780)은 nx=60, ny=127로 변환된다', () {
    final grid = KmaGridConverter.fromLatLon(latitude: 37.5665, longitude: 126.9780);

    expect(grid.nx, 60);
    expect(grid.ny, 127);
  });
}
