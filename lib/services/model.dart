class WeatherModel {
  final String cityName;
  final double tempC;
  final String condition;
  final String icon;

  WeatherModel({
    required this.cityName,
    required this.tempC,
    required this.condition,
    required this.icon,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['location']['name'],
      tempC: json['current']['temp_c'].toDouble(),
      condition: json['current']['condition']['text'],
      icon: "https:${json['current']['condition']['icon']}",
    );
  }
}
