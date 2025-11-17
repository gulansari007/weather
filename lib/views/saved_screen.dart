import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:weather/modal/weather_modal.dart';
import 'package:weather/views/forecast_screen.dart';
import 'package:weather/views/home_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen>
    with SingleTickerProviderStateMixin {
  var box = Hive.box('weatherBox');
  List<WeatherData> savedWeather = [];
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadSavedWeather();
    });
    //
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShowCaseWidget.of(context).startShowCase([_showcaseKey]);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void loadSavedWeather() {
    final saved = box.values.toList();
    setState(() {
      savedWeather = saved
          .map((data) {
            if (data is Map) {
              return WeatherData.fromJson(Map<String, dynamic>.from(data));
            }
            return null;
          })
          .whereType<WeatherData>()
          .toList();
    });
    _animationController.forward();
  }

  void removeWeather(int index) {
    setState(() {
      box.deleteAt(index);
    }); // delete by index
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Weather data removed'),

        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    loadSavedWeather(); // refresh your local list
  }

  // showcase
  final GlobalKey _showcaseKey = GlobalKey();
  bool _showcaseStarted = false; // prevent multiple calls

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_showcaseStarted) {
      _showcaseStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ShowCaseWidget.of(context).startShowCase([_showcaseKey]);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      displacement: 60,

      strokeWidth: 3,
      onRefresh: () {
        return Future.delayed(const Duration(seconds: 2), () {
          _animationController.reset();
          loadSavedWeather();
        });
      },
      child: ShowCaseWidget(
        builder: (BuildContext context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                '🌤️ Weather',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              actions: [
                CircleAvatar(
                  backgroundColor: Colors.teal.shade400,
                  child: IconButton(
                    onPressed: () {
                      Future.delayed(const Duration(seconds: 2), () {
                        _animationController.reset();
                        loadSavedWeather();
                      });
                    },
                    icon: Icon(Icons.refresh_sharp),
                  ),
                ),
                SizedBox(width: 8),
                Showcase(
                  key: _showcaseKey,
                  description: 'Check Weather Forecasting',
                  child: GestureDetector(
                    onTap: () {
                      Get.to(() => ForecastScreen());
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 42,
                      width: 85,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(28),
                          bottomLeft: Radius.circular(28),
                        ),
                        color: Colors.teal.shade400,
                      ),
                      child: Text(
                        'Forecast',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              elevation: 0,
            ),
            body: savedWeather.isEmpty
                ? _buildEmptyState()
                : AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: savedWeather.length,
                        itemBuilder: (context, index) {
                          final animation = Tween<double>(begin: 0, end: 1)
                              .animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Interval(
                                    index * 0.1,
                                    0.5 + (index * 0.1),
                                    curve: Curves.easeOutBack,
                                  ),
                                ),
                              );

                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, 50 * (1 - animation.value)),
                                child: Opacity(
                                  opacity: animation.value.clamp(0.0, 1.0),
                                  child: _buildWeatherCard(
                                    savedWeather[index],
                                    index,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),

            floatingActionButton: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              child: FloatingActionButton(
                onPressed: () {
                  Get.to(() => HomeScreen());
                },
                child: Icon(Icons.add),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(shape: BoxShape.circle),
            child: const Icon(Icons.cloud_off, size: 64),
          ),
          const SizedBox(height: 24),
          const Text(
            'Add Weather',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add weather data to view it here',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCard(WeatherData weather, int index) {
    final temp = (weather.main.temp - 273.15).toStringAsFixed(1);
    final weatherCondition = weather.weather[0].main;
    final cardColor = _getWeatherCardColor(weatherCondition);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 8,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: cardColor,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header with city name and delete button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${weather.name},  ${weather.sys.country} ',

                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            weather.weather[0].description.toUpperCase(),
                            style: TextStyle(
                              fontSize: 14,

                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => removeWeather(index),
                      icon: Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Main weather info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Weather icon and temperature
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _getWeatherEmoji(weather.weather[0].main),
                            style: const TextStyle(fontSize: 48),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$temp°C',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    // Weather details
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailItem(
                          Icons.water_drop,
                          'Humidity',
                          '${weather.main.humidity}%',
                        ),
                        const SizedBox(height: 8),
                        _buildDetailItem(
                          Icons.air,
                          'Wind',
                          '${weather.wind.speed} m/s',
                        ),
                        const SizedBox(height: 8),
                        _buildDetailItem(
                          Icons.visibility,
                          'Visibility',
                          '${(weather.visibility / 1000).toStringAsFixed(1)} km',
                        ),
                        const SizedBox(height: 8),
                        _buildDetailItem(
                          Icons.cloud,
                          'Clouds',
                          '${weather.clouds.all}%',
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12)),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }

  List<Color> _getWeatherCardColor(String weatherMain) {
    switch (weatherMain.toLowerCase()) {
      case 'clear':
        return [
          Colors.orange.shade400,
          Colors.orange.shade200,
        ]; // Orange gradient
      case 'clouds':
        return [
          Colors.grey.shade800,
          Colors.grey.shade700,
        ]; // Blue grey gradient
      case 'rain':
        return [
          const Color(0xFF42A5F5),
          const Color(0xFF1E88E5),
        ]; // Blue gradient
      case 'drizzle':
        return [
          const Color(0xFF66BB6A),
          const Color(0xFF4CAF50),
        ]; // Green gradient
      case 'thunderstorm':
        return [
          const Color(0xFF5E35B1),
          const Color(0xFF512DA8),
        ]; // Purple gradient
      case 'snow':
        return [
          const Color(0xFF90CAF9),
          const Color(0xFF64B5F6),
        ]; // Light blue gradient
      case 'mist':
      case 'fog':
        return [
          const Color(0xFF9E9E9E),
          const Color(0xFF757575),
        ]; // Grey gradient
      default:
        return [
          const Color(0xFF4A90E2),
          const Color(0xFF357ABD),
        ]; // Default blue gradient
    }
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
