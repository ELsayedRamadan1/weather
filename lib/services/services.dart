import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:myweather/services/model.dart';

class WeatherService {
  final String apiKey = "bee31991eced4889a9e161854232612";

  Future<WeatherModel> getWeather({required String cityName}) async {
    Uri url = Uri.parse(
        "http://api.weatherapi.com/v1/current.json?key=$apiKey&q=$cityName&aqi=no");

    var response = await http.get(url);

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      return WeatherModel.fromJson(jsonData);
    } else {
      throw Exception("فشل في جلب البيانات");
    }
  }
}
