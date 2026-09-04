part of 'weather_bloc.dart';

sealed class WeatherEvent extends Equatable {
  const WeatherEvent();
}

final class FetchWeather extends WeatherEvent {
  final double latitude;
  final double longitude;

  const FetchWeather({required this.latitude, required this.longitude});

  @override
  List<Object?> get props => [latitude, longitude];
}
