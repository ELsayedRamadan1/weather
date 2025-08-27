import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:myweather/services/services.dart';
import 'package:myweather/states.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final WeatherService weatherService;

  WeatherCubit(this.weatherService) : super(WeatherInitial());

  void fetchWeather(String cityName) async {
    emit(WeatherLoading());
    try {
      final weather = await weatherService.getWeather(cityName: cityName);
      emit(WeatherLoaded(weather));
    } catch (e) {
      emit(WeatherError("خطأ في جلب البيانات: $e"));
    }
  }
}
