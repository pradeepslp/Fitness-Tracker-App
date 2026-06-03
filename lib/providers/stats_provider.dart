import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pedometer/pedometer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/stats_model.dart';
import '../utils/calorie_calculator.dart';

class StatsProvider with ChangeNotifier {
  // Today's stats
  int _steps = 0;
  double _distance = 0.0; // in km
  double _calories = 0.0;
  int _activeTime = 0; // in minutes

  // Hardware availability status
  bool _isPedometerAvailable = true;
  bool _isGPSAvailable = true;

  // Active tracking session status
  bool _isTrackingGPS = false;
  double _currentSpeed = 0.0; // in km/h
  int _sessionSeconds = 0;
  Timer? _sessionTimer;
  Position? _lastPosition;
  
  // Passive tracking for fallback
  Position? _lastPassivePosition;
  StreamSubscription<Position>? _passivePositionSubscription;

  // Stream Subscriptions
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<StepCount>? _stepCountSubscription;

  // History stats
  List<DailyStatsModel> _weeklyStats = [];
  bool _isLoading = false;

  // Getters
  int get steps => _steps;
  double get distance => _distance;
  double get calories => _calories;
  int get activeTime => _activeTime;
  bool get isPedometerAvailable => _isPedometerAvailable;
  bool get isGPSAvailable => _isGPSAvailable;
  bool get isTrackingGPS => _isTrackingGPS;
  double get currentSpeed => _currentSpeed;
  int get sessionSeconds => _sessionSeconds;
  List<DailyStatsModel> get weeklyStats => _weeklyStats;
  bool get isLoading => _isLoading;

  String get todayDateStr {
    return DateTime.now().toIso8601String().substring(0, 10);
  }

  // --- LOADING AND INITIALIZATION ---

  Future<void> loadTodayStats(double weightKg) async {
    try {
      final date = todayDateStr;
      final stats = await DatabaseHelper.instance.getStatsByDate(date);
      if (stats != null) {
        _steps = stats.steps;
        _distance = stats.distance;
        _calories = stats.calories;
        _activeTime = stats.activeTime;
      } else {
        _steps = 0;
        _distance = 0.0;
        _calories = 0.0;
        _activeTime = 0;
        await saveTodayStats();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading today stats: $e');
    }
  }

  Future<void> saveTodayStats() async {
    final date = todayDateStr;
    final stats = DailyStatsModel(
      date: date,
      steps: _steps,
      distance: double.parse(_distance.toStringAsFixed(3)),
      calories: double.parse(_calories.toStringAsFixed(1)),
      activeTime: _activeTime,
    );
    try {
      await DatabaseHelper.instance.insertOrUpdateStats(stats);
    } catch (e) {
      debugPrint('Error saving today stats: $e');
    }
  }

  Future<void> loadWeeklyStats() async {
    _isLoading = true;
    notifyListeners();

    try {
      final today = DateTime.now();
      final List<DailyStatsModel> tempStats = [];
      for (int i = 6; i >= 0; i--) {
        final date = today.subtract(Duration(days: i));
        final dateStr = date.toIso8601String().substring(0, 10);
        var stats = await DatabaseHelper.instance.getStatsByDate(dateStr);
        if (stats == null) {
          stats = DailyStatsModel(
            date: dateStr,
            steps: 0,
            distance: 0.0,
            calories: 0.0,
            activeTime: 0,
          );
        }
        tempStats.add(stats);
      }
      _weeklyStats = tempStats;
    } catch (e) {
      debugPrint('Error loading weekly stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Seeding history with sample data for demonstration/analytics
  Future<void> seedDummyHistoryData(double weightKg) async {
    final today = DateTime.now();
    final randomSteps = [4200, 7800, 9300, 5100, 11200, 6800, 0];
    final randomActive = [25, 45, 55, 30, 70, 40, 0];

    for (int i = 6; i > 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dateStr = date.toIso8601String().substring(0, 10);
      final steps = randomSteps[6 - i];
      final active = randomActive[6 - i];
      final dist = steps * 0.000762;
      final cal = CalorieCalculator.calculateWalkCalories(distanceKm: dist, weightKg: weightKg);

      final stats = DailyStatsModel(
        date: dateStr,
        steps: steps,
        distance: double.parse(dist.toStringAsFixed(3)),
        calories: double.parse(cal.toStringAsFixed(1)),
        activeTime: active,
      );
      await DatabaseHelper.instance.insertOrUpdateStats(stats);
    }
    await loadWeeklyStats();
  }

  // --- AUTOMATIC STEP TRACKING ---

  Future<void> initStepTracking(double weightKg) async {
    await checkGPSAvailability();

    try {
      final prefs = await SharedPreferences.getInstance();
      
      _stepCountSubscription = Pedometer.stepCountStream.listen(
        (StepCount event) async {
          _isPedometerAvailable = true;
          final int sensorSteps = event.steps;
          final today = todayDateStr;
          
          final String? lastSavedDate = prefs.getString('last_pedometer_date');
          final int lastSavedSteps = prefs.getInt('last_pedometer_value') ?? sensorSteps;

          if (lastSavedDate != today) {
            // New day reset
            prefs.setString('last_pedometer_date', today);
            prefs.setInt('last_pedometer_value', sensorSteps);
            await loadTodayStats(weightKg);
          } else {
            // Increment today's steps based on sensor diff
            final int stepsDiff = sensorSteps - lastSavedSteps;
            if (stepsDiff > 0) {
              _steps += stepsDiff;
              // If GPS session is not active, estimate distance from steps
              if (!_isTrackingGPS) {
                _distance += stepsDiff * 0.000762;
                _calories = CalorieCalculator.calculateWalkCalories(distanceKm: _distance, weightKg: weightKg);
              }
              
              prefs.setInt('last_pedometer_value', sensorSteps);
              await saveTodayStats();
              notifyListeners();
            }
          }
        },
        onError: (error) {
          debugPrint('Pedometer sensor error: $error. Falling back to GPS step tracking.');
          _isPedometerAvailable = false;
          _initPassiveGpsTracking(weightKg);
          notifyListeners();
        },
      );
    } catch (e) {
      debugPrint('Error starting step count stream: $e. Falling back to GPS step tracking.');
      _isPedometerAvailable = false;
      _initPassiveGpsTracking(weightKg);
      notifyListeners();
    }
  }

  // Check GPS Location availability
  Future<void> checkGPSAvailability() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();
      _isGPSAvailable = serviceEnabled && 
          (permission == LocationPermission.whileInUse || 
           permission == LocationPermission.always);
    } catch (e) {
      _isGPSAvailable = false;
    }
    notifyListeners();
  }

  // --- PASSIVE GPS STEP TRACKING FALLBACK ---

  void _initPassiveGpsTracking(double weightKg) async {
    if (_passivePositionSubscription != null) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      _isGPSAvailable = false;
      notifyListeners();
      return;
    }

    _isGPSAvailable = true;
    notifyListeners();

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.medium,
      distanceFilter: 10, // Track every 10 meters
    );

    _passivePositionSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen(
      (Position position) async {
        // If user has active GPS tracker on, ignore passive tracking to avoid double counting
        if (_isTrackingGPS) {
          _lastPassivePosition = position;
          return;
        }

        if (_lastPassivePosition != null) {
          double distanceMeters = Geolocator.distanceBetween(
            _lastPassivePosition!.latitude,
            _lastPassivePosition!.longitude,
            position.latitude,
            position.longitude,
          );

          // Standard human walking filter (ignore spikes above 15km/h like driving, and below 1km/h like static jitter)
          final durationSecs = DateTime.now().difference(_lastPassivePosition!.timestamp).inSeconds;
          double speedKmh = durationSecs > 0 ? (distanceMeters / durationSecs) * 3.6 : 0.0;

          if (distanceMeters > 3 && distanceMeters < 150 && speedKmh > 1.5 && speedKmh < 15.0) {
            double distanceKm = distanceMeters / 1000.0;
            _distance += distanceKm;

            // Estimate steps since physical sensor is missing
            if (!_isPedometerAvailable) {
              _steps = (_distance / 0.000762).toInt();
            }

            _calories = CalorieCalculator.calculateWalkCalories(
              distanceKm: _distance,
              weightKg: weightKg,
            );

            await saveTodayStats();
            notifyListeners();
          }
        }
        _lastPassivePosition = position;
      },
      onError: (error) {
        debugPrint('Passive GPS error: $error');
      },
    );
  }

  // --- LOCATION DISTANCE TRACKING ---

  Future<void> startGPSTracking(double weightKg) async {
    if (_isTrackingGPS) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Location permission denied.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permission permanently denied.');
      return;
    }

    _isTrackingGPS = true;
    _sessionSeconds = 0;
    _lastPosition = null;
    _currentSpeed = 0.0;
    notifyListeners();

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      _sessionSeconds++;
      if (_sessionSeconds % 60 == 0) {
        _activeTime++;
        await saveTodayStats();
      }
      notifyListeners();
    });

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );

    _positionSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen(
      (Position position) async {
        if (_lastPosition != null) {
          double distanceMeters = Geolocator.distanceBetween(
            _lastPosition!.latitude,
            _lastPosition!.longitude,
            position.latitude,
            position.longitude,
          );

          double distanceKm = distanceMeters / 1000.0;
          _distance += distanceKm;

          // Estimate steps since physical sensor is missing
          if (!_isPedometerAvailable) {
            _steps = (_distance / 0.000762).toInt();
          }

          _calories = CalorieCalculator.calculateWalkCalories(
            distanceKm: _distance,
            weightKg: weightKg,
          );

          _currentSpeed = position.speed * 3.6;
          if (_currentSpeed < 0) _currentSpeed = 0.0;

          await saveTodayStats();
        }

        _lastPosition = position;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('Geolocator subscription error: $error');
      },
    );
  }

  Future<void> stopGPSTracking() async {
    if (!_isTrackingGPS) return;

    _isTrackingGPS = false;
    _sessionTimer?.cancel();
    _positionSubscription?.cancel();
    
    _sessionTimer = null;
    _positionSubscription = null;
    _lastPosition = null;
    _currentSpeed = 0.0;
    
    await saveTodayStats();
    notifyListeners();
  }

  // --- DISPOSE ---
  @override
  void dispose() {
    _sessionTimer?.cancel();
    _positionSubscription?.cancel();
    _stepCountSubscription?.cancel();
    _passivePositionSubscription?.cancel();
    super.dispose();
  }
}
