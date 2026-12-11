import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/weather_model.dart';
import '../../../data/repositories/weather_repository.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final WeatherRepository weatherRepository;

  WeatherBloc({required this.weatherRepository}) : super(const WeatherInitial()) {
    on<FetchWeather>(_onFetchWeather);
  }

  void _onFetchWeather(
    FetchWeather event,
    Emitter<WeatherState> emit,
  ) async {
    emit(const WeatherLoading());

    try {
      final weather = await weatherRepository.getCurrentWeather(
        latitude: event.latitude,
        longitude: event.longitude,
      );
      emit(WeatherLoaded(weather: weather));
    } catch (e) {
      debugPrint('WeatherBloc fetch failed: $e');
      emit(WeatherError(message: AppException.from(e).message));
    }
  }
}
