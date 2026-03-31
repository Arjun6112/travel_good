import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherState {
  final List<Weather> cities;
  final bool isLoading;
  final String? error;

  WeatherState({required this.cities, this.isLoading = false, this.error});

  WeatherState copyWith({
    List<Weather>? cities,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return WeatherState(
      cities: cities ?? this.cities,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class WeatherNotifier extends StateNotifier<WeatherState> {
  final WeatherService _service = WeatherService();

  WeatherNotifier() : super(WeatherState(cities: []));

  Future<void> addCity(String cityName) async {
    if (state.cities.any(
      (c) => c.cityName.toLowerCase() == cityName.toLowerCase(),
    )) {
      state = state.copyWith(error: "'$cityName' already added.");
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    final weather = await _service.fetchWeather(cityName);
    if (weather != null) {
      state = state.copyWith(
        cities: [...state.cities, weather],
        isLoading: false,
        clearError: true,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to find weather for '$cityName'.",
      );
    }
  }

  void removeCity(int index) {
    final newList = List<Weather>.from(state.cities)..removeAt(index);
    state = state.copyWith(cities: newList, clearError: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Weather? get bestRecommendation {
    if (state.cities.isEmpty) return null;
    final list = List<Weather>.from(state.cities)
      ..sort((a, b) => b.travelScore.compareTo(a.travelScore));
    return list.first;
  }
}

final weatherProvider = StateNotifierProvider<WeatherNotifier, WeatherState>((
  ref,
) {
  return WeatherNotifier();
});
