import 'dart:math';

class GridCoordinate {
  final int nx;
  final int ny;

  const GridCoordinate({required this.nx, required this.ny});
}

/// 위경도(WGS84) 좌표를 기상청 격자(nx, ny) 좌표로 변환한다.
/// 기상청 단기예보 API는 Lambert Conformal Conic 투영법 기반 격자 좌표를 사용한다.
class KmaGridConverter {
  static const double _re = 6371.00877; // 지구 반경(km)
  static const double _grid = 5.0; // 격자 간격(km)
  static const double _slat1 = 30.0; // 투영 위도1(degree)
  static const double _slat2 = 60.0; // 투영 위도2(degree)
  static const double _olon = 126.0; // 기준점 경도(degree)
  static const double _olat = 38.0; // 기준점 위도(degree)
  static const double _xo = 43; // 기준점 X좌표(GRID)
  static const double _yo = 136; // 기준점 Y좌표(GRID)
  static const double _degRad = pi / 180.0;

  static GridCoordinate fromLatLon({required double latitude, required double longitude}) {
    final re = _re / _grid;
    final slat1 = _slat1 * _degRad;
    final slat2 = _slat2 * _degRad;
    final olon = _olon * _degRad;
    final olat = _olat * _degRad;

    var sn = tan(pi * 0.25 + slat2 * 0.5) / tan(pi * 0.25 + slat1 * 0.5);
    sn = log(cos(slat1) / cos(slat2)) / log(sn);
    var sf = tan(pi * 0.25 + slat1 * 0.5);
    sf = pow(sf, sn) * cos(slat1) / sn;
    var ro = tan(pi * 0.25 + olat * 0.5);
    ro = re * sf / pow(ro, sn);

    var ra = tan(pi * 0.25 + latitude * _degRad * 0.5);
    ra = re * sf / pow(ra, sn);
    var theta = longitude * _degRad - olon;
    if (theta > pi) theta -= 2.0 * pi;
    if (theta < -pi) theta += 2.0 * pi;
    theta *= sn;

    final x = (ra * sin(theta) + _xo + 0.5).floor();
    final y = (ro - ra * cos(theta) + _yo + 0.5).floor();

    return GridCoordinate(nx: x, ny: y);
  }
}
