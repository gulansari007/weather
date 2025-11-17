import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:weather/controllers/weatherController.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final weatherController = Get.put(WeatherController());
  RxBool issloading = true.obs;
  //
  String formatTime(int timestamp) {
    final DateTime date = DateTime.fromMillisecondsSinceEpoch(
      timestamp * 1000,
      isUtc: true,
    ).toLocal();
    return DateFormat.jm().format(date); // Example: 6:25 AM
  }

  // Group forecast data by day (taking first forecast of each day)
  List<dynamic> getDailyForecast() {
    if (weatherController.forecast.isEmpty) return [];

    final forecastList = weatherController.forecast[0].list;
    final dailyForecasts = <String, dynamic>{};

    for (var item in forecastList) {
      final date = item.dtTxt;
      final dateKey = DateFormat('yyyy-MM-dd').format(date);

      // Only keep the first forecast of each day (usually around noon)
      if (!dailyForecasts.containsKey(dateKey)) {
        dailyForecasts[dateKey] = item;
      }
    }

    return dailyForecasts.values.take(5).toList();
  }

  String formatDate(DateTime date) {
    final now = DateTime.now();
    final tomorrow = now.add(Duration(days: 1));

    if (DateFormat('yyyy-MM-dd').format(date) ==
        DateFormat('yyyy-MM-dd').format(now)) {
      return 'Today';
    } else if (DateFormat('yyyy-MM-dd').format(date) ==
        DateFormat('yyyy-MM-dd').format(tomorrow)) {
      return 'Tomorrow';
    } else {
      return DateFormat('EEEE, MMM d').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '5 Days Forecast',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
        ),

        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: TextField(
                      controller: weatherController.forController,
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
                  ),
                ),
                SizedBox(height: 21),
                ElevatedButton(
                  onPressed: () {
                    if (weatherController.forController.text.isNotEmpty) {
                      weatherController.forecastApi(
                        weatherController.forController.text,
                      );
                      weatherController.forController.clear();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 3,
                  ),
                  child: Text(
                    'Search',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),

          // Forecast List
          Expanded(
            child: Obx(() {
              final dailyForecasts = getDailyForecast();
              final cityName = weatherController.forecast.isNotEmpty
                  ? weatherController.forecast[0].city.name
                  : '';
              return weatherController.isLoading.value
                  ? SizedBox(
                      height: 100,
                      width: 150,
                      child: Lottie.asset('assets/animations/Weather.json'),
                    )
                  : weatherController.forecast.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cloud_off, size: 80),
                          SizedBox(height: 20),
                          Text(
                            'No forecast data',
                            style: TextStyle(
                              fontSize: 18,

                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Search for a city to see the forecast',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        // City Header
                        if (cityName.isNotEmpty)
                          Container(
                            padding: EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Icon(Icons.location_on, size: 24),
                                SizedBox(width: 8),
                                Text(
                                  '$cityName, ${weatherController.forecast[0].city.country}',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                Spacer(),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.wb_sunny_outlined,
                                          color: Colors.orange,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          formatTime(
                                            weatherController
                                                .forecast[0]
                                                .city
                                                .sunrise,
                                          ),
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.nights_stay_outlined,
                                          color: Colors.blueGrey,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          formatTime(
                                            weatherController
                                                .forecast[0]
                                                .city
                                                .sunset,
                                          ),
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                        // Forecast Cards
                        Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            itemCount: dailyForecasts.length,
                            itemBuilder: (context, index) {
                              var item = dailyForecasts[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 15),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Column(
                                    children: [
                                      // Date and Main Weather
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  formatDate(item.dtTxt),
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    Text(
                                                      item.weather[0].main,
                                                      style: TextStyle(
                                                        fontSize: 14,

                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    SizedBox(width: 6),
                                                    Text(
                                                      '${(item.pop * 100).toStringAsFixed(0)}%',
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),

                                          Container(
                                            padding: EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Image.network(
                                              "https://openweathermap.org/img/wn/${item.weather[0].icon}@2x.png",
                                              width: 60,
                                              height: 60,
                                            ),
                                          ),
                                          SizedBox(width: 15),
                                          Text(
                                            '${(item.main.temp - 273.15).toStringAsFixed(1)}°C',
                                            style: TextStyle(
                                              fontSize: 32,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),

                                      SizedBox(height: 20),

                                      // Weather Details Grid
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildWeatherDetail(
                                              Icons.thermostat,
                                              'Feels Like',
                                              '${(item.main.feelsLike - 273.15).toStringAsFixed(0)}°C',
                                            ),
                                          ),
                                          Expanded(
                                            child: _buildWeatherDetail(
                                              Icons.water_drop,
                                              'Humidity',
                                              '${item.main.humidity}%',
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildWeatherDetail(
                                              Icons.air,
                                              'Wind',
                                              '${item.wind.speed.toStringAsFixed(1)} m/s',
                                            ),
                                          ),
                                          Expanded(
                                            child: _buildWeatherDetail(
                                              Icons.cloud,
                                              'Clouds',
                                              '${item.clouds.all}%',
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildWeatherDetail(
                                              Icons.arrow_downward,
                                              'Min',
                                              '${(item.main.tempMin - 273.15).toStringAsFixed(0)}°C',
                                            ),
                                          ),
                                          Expanded(
                                            child: _buildWeatherDetail(
                                              Icons.arrow_upward,
                                              'Max',
                                              '${(item.main.tempMax - 273.15).toStringAsFixed(0)}°C',
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (item.rain != null) ...[
                                        SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildWeatherDetail(
                                                Icons.grain,
                                                'Rain',
                                                '${item.rain!.the3H} mm',
                                              ),
                                            ),
                                            Expanded(
                                              child: SizedBox(),
                                            ), // Empty space
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(icon, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
                Text(
                  value,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
