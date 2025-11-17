import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:lottie/lottie.dart';
import 'package:weather/controllers/weatherController.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final weatherController = Get.put(WeatherController());
  var obj = Hive.box('weatherBox');

  @override
  void initState() {
    weatherController.apiData(weatherController.controller.text);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search City',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // Search Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  // border: Border.all(width: 1),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: weatherController.controller,
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'Enter city name...',
                        hintStyle: TextStyle(fontSize: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        // fillColor: Colors.grey.shade900,
                        prefixIcon: Icon(
                          Icons.location_city,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 21),
                    ElevatedButton(
                      onPressed: () {
                        weatherController.apiData(
                          weatherController.controller.text,
                        );
                        obj.put('city', weatherController.controller.text);
                        weatherController.controller.clear();
                      },
                      style: ElevatedButton.styleFrom(
                        // backgroundColor: Colors.grey.shade800,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 41,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 3,
                      ),
                      child: Text(
                        'Search',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Weather Results Section
              Expanded(
                child: Obx(() {
                  return weatherController.isLoading.value
                      ? SizedBox(
                          height: 100,
                          width: 150,
                          child: Lottie.asset('assets/animations/Weather.json'),
                        )
                      : weatherController.weather.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.cloud_off, size: 80),
                              SizedBox(height: 20),
                              Text(
                                'No weather data found',
                                style: TextStyle(fontSize: 18),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Try searching for a city',
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: weatherController.weather.length,
                          itemBuilder: (context, index) {
                            final weather = weatherController.weather[index];
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // City Name and Weather Icon
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${weather.name}, ${weather.sys.country}',
                                              // weather.name,
                                              style: const TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            Text(
                                              weather.weather[0].description
                                                  .toUpperCase(),
                                              style: TextStyle(
                                                fontSize: 14,

                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                          ),
                                          child: Text(
                                            _getWeatherEmoji(
                                              weather.weather[0].main,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 40,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),

                                    // Temperature
                                    Center(
                                      child: Text(
                                        '${(weather.main.temp - 273.15).toStringAsFixed(1)}°C',
                                        style: const TextStyle(
                                          fontSize: 48,
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 25),

                                    // Weather Details Grid
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildWeatherDetail(
                                            icon: Icons.water_drop,
                                            label: 'Humidity',
                                            value: '${weather.main.humidity}%',
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildWeatherDetail(
                                            icon: Icons.air,
                                            label: 'Wind Speed',
                                            value: '${weather.wind.speed} m/s',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 15),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildWeatherDetail(
                                            icon: Icons.visibility,
                                            label: 'Visibility',
                                            value:
                                                '${(weather.visibility / 1000).toStringAsFixed(1)} km',
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildWeatherDetail(
                                            icon: Icons.cloud,
                                            label: 'Cloudiness',
                                            value: '${weather.clouds.all}%',
                                          ),
                                        ),
                                      ],
                                    ),
                                    //
                                    SizedBox(height: 12),
                                    Center(
                                      child: SizedBox(
                                        height: 52,
                                        width: Get.width * .4,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            weatherController.saveWeather(
                                              index,
                                            );
                                            Get.back();
                                            Get.snackbar(
                                              "Saved",
                                              "${weather.name} saved successfully!",
                                              snackPosition:
                                                  SnackPosition.BOTTOM,
                                            );
                                          },
                                          child: Icon(Icons.add, size: 29),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherDetail({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _getWeatherEmoji(String weatherMain) {
    switch (weatherMain.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'drizzle':
        return '🌦️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'fog':
        return '🌫️';
      default:
        return '🌤️';
    }
  }
}
