import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:weather/modal/forecast_modal.dart';
import 'package:weather/modal/weather_modal.dart';

class WeatherController extends GetxController {
  var weather = <WeatherData>[].obs;
  var forecast = <ForecastData>[].obs;
  RxBool isLoading = false.obs;
  TextEditingController controller = TextEditingController();
  TextEditingController forController = TextEditingController();

  var box = Hive.box('weatherBox');

  // current weather api
  apiData(String cityName) async {
    try {
      isLoading.value = true;
      var url =
          'https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=f5cc9bce0cb9ed51a1b5b9a2ee768f8c';

      var response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        weather.clear();
        weather.add(WeatherData.fromJson(data));
        // hive
        await box.put('city', weather.toJson());
      } else {
        throw Exception('Failed: ${response.reasonPhrase}');
      }
    } catch (e) {
      print("Error fetching weather: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // 5 days forecast api
  forecastApi(String cityName) async {
    try {
      var request = http.Request(
        'GET',
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$cityName&appid=f5cc9bce0cb9ed51a1b5b9a2ee768f8c&key=5fe608e5cc64416183a61417252308',
        ),
      );
      request.body = '''''';

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var data = await response.stream.bytesToString();
        var jsonData = jsonDecode(data);
        forecast.clear();
        forecast.add(ForecastData.fromJson(jsonData));
      } else {
        print(response.reasonPhrase);
      }
    } catch (e) {
      print('error $e');
    }
  }

  // hive save data

  void saveWeather(int index) {
    final w = weather[index];
    box.put(w.name, w.toJson());
  }
}
