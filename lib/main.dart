import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'weather_model.dart';
import 'weather_service.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Weather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(textTheme: GoogleFonts.poppinsTextTheme()),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _searchController = TextEditingController();

  Weather? _weather;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchWeatherByLocation();
  }

  Future<void> _fetchWeatherByLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final weather = await _weatherService.getWeatherByLocation();
      setState(() => _weather = weather);
    } catch (e) {
      setState(
        () => _errorMessage =
            'Could not fetch location weather. Try searching a city.',
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchWeather(String cityName) async {
    if (cityName.isEmpty) return;
    FocusScope.of(context).unfocus(); // Close keyboard

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final weather = await _weatherService.getWeather(cityName);
      setState(() => _weather = weather);
    } catch (e) {
      setState(() => _errorMessage = 'City not found. Please try again.');
    } finally {
      setState(() => _isLoading = false);
      _searchController.clear();
    }
  }

  // Dynamic Background Gradient based on Weather Condition
  List<Color> _getWeatherGradient(String? condition) {
    if (condition == null) return [Colors.blue.shade900, Colors.blue.shade500];
    switch (condition.toLowerCase()) {
      case 'clear':
        return [Colors.orange.shade600, Colors.blue.shade400];
      case 'clouds':
        return [Colors.blueGrey.shade700, Colors.blueGrey.shade300];
      case 'rain':
      case 'drizzle':
        return [Colors.grey.shade900, Colors.blueGrey.shade600];
      case 'thunderstorm':
        return [Colors.deepPurple.shade900, Colors.black87];
      case 'snow':
        return [Colors.lightBlue.shade200, Colors.white];
      default:
        return [Colors.blue.shade800, Colors.lightBlue.shade400];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _getWeatherGradient(_weather?.mainCondition),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildSearchBar(),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : _errorMessage.isNotEmpty
                    ? Center(
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : _buildWeatherDetails(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search city...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                ),
                onSubmitted: _fetchWeather,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.my_location, color: Colors.white),
              onPressed: _fetchWeatherByLocation,
            ),
          ),
          const SizedBox(width: 5),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () => _fetchWeather(_searchController.text),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherDetails() {
    if (_weather == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Text(
              _weather!.cityName,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              DateFormat('EEEE, d MMMM yyyy').format(_weather!.date),
              style: const TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 30),
            Image.network(
              'https://openweathermap.org/img/wn/${_weather!.iconCode}@4x.png',
              height: 150,
              width: 150,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.wb_cloudy, size: 150, color: Colors.white),
            ),
            Text(
              '${_weather!.temperature.round()}°',
              style: const TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.w200,
                color: Colors.white,
              ),
            ),
            Text(
              _weather!.description.toUpperCase(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 50),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildExtraInfoWidget(
                    icon: Icons.water_drop,
                    label: 'Humidity',
                    value: '${_weather!.humidity.round()}%',
                  ),
                  _buildExtraInfoWidget(
                    icon: Icons.air,
                    label: 'Wind',
                    value: '${_weather!.windSpeed} m/s',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildExtraInfoWidget({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 30),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
      ],
    );
  }
}
