import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:myweather/cubit.dart';
import 'package:myweather/services/model.dart';
import 'package:myweather/states.dart';

class WeatherScreen extends StatelessWidget {
  WeatherScreen({super.key});
  final TextEditingController cityController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ AppBar فيه زرار رجوع
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: BlocBuilder<WeatherCubit, WeatherState>(
        builder: (context, state) {
          // اختيار الخلفية حسب درجة الحرارة
          List<Color> bgColors = [Colors.blue.shade300, Colors.blue.shade700];

          if (state is WeatherLoaded) {
            bgColors = _getBackgroundColors(state.weather.tempC);
          }

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: bgColors,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // ✅ مربع البحث في Card أنضف
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: cityController,
                                decoration: InputDecoration(
                                  hintText: "ادخل اسم المدينة...",
                                  prefixIcon: const Icon(Icons.location_city),
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                              onPressed: () {
                                context.read<WeatherCubit>().fetchWeather(
                                  cityController.text,
                                );
                              },
                              child: const Icon(
                                Icons.search,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // المحتوى
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: _buildWeatherState(state),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // دالة لتحديد ألوان الخلفية
  List<Color> _getBackgroundColors(double temp) {
    if (temp < 10) {
      return [Colors.lightBlueAccent, Colors.blue.shade900]; // بارد
    } else if (temp >= 10 && temp <= 25) {
      return [Colors.greenAccent, Colors.teal]; // معتدل
    } else {
      return [Colors.orange, Colors.redAccent]; // حر
    }
  }

  Widget _buildWeatherState(WeatherState state) {
    if (state is WeatherInitial) {
      return const Center(
        key: ValueKey("initial"),
        child: Text(
          "🔍 ابحث عن مدينة لعرض الطقس",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      );
    } else if (state is WeatherLoading) {
      return const Center(
        key: ValueKey("loading"),
        child: CircularProgressIndicator(color: Colors.white),
      );
    } else if (state is WeatherLoaded) {
      WeatherModel weather = state.weather;
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        transitionBuilder: (child, animation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.0, 0.3), // يبدأ من تحت
            end: Offset.zero,
          ).animate(animation);

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offsetAnimation, child: child),
          );
        },
        child: Card(
          key: ValueKey(weather.cityName), // مهم عشان يميز المدن المختلفة
          color: Colors.white,
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "📍 ${weather.cityName}",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 12),
                Image.network(weather.icon, width: 100, height: 100),
                const SizedBox(height: 12),
                Text(
                  "🌡️ ${weather.tempC}°C",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "☁️ ${weather.condition}",
                  style: const TextStyle(fontSize: 20, color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      );
    } else if (state is WeatherError) {
      return Center(
        key: const ValueKey("error"),
        child: Text(
          state.message,
          style: const TextStyle(color: Colors.red, fontSize: 18),
        ),
      );
    }
    return const SizedBox();
  }
}
