import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum NetworkQuality {
  offline,
  poor,
  moderate,
  good,
  excellent,
}

class NetworkService {
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;
  NetworkService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  
  NetworkQuality _currentQuality = NetworkQuality.moderate;
  List<ConnectivityResult> _currentConnectivity = [];
  
  final _qualityController = StreamController<NetworkQuality>.broadcast();
  Stream<NetworkQuality> get qualityStream => _qualityController.stream;
  NetworkQuality get currentQuality => _currentQuality;
  
  bool get isOnline => _currentQuality != NetworkQuality.offline;
  bool get isWifi => _currentConnectivity.contains(ConnectivityResult.wifi);
  bool get isMobile => _currentConnectivity.contains(ConnectivityResult.mobile);

  Future<void> initialize() async {
    // Get initial connectivity
    _currentConnectivity = await _connectivity.checkConnectivity();
    _updateQuality();
    
    // Listen for changes
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      _currentConnectivity = results;
      _updateQuality();
    });
  }

  void _updateQuality() {
    NetworkQuality newQuality;
    
    if (_currentConnectivity.isEmpty || 
        _currentConnectivity.contains(ConnectivityResult.none)) {
      newQuality = NetworkQuality.offline;
    } else if (_currentConnectivity.contains(ConnectivityResult.wifi)) {
      // WiFi is generally good, but could be slow
      newQuality = NetworkQuality.good;
    } else if (_currentConnectivity.contains(ConnectivityResult.mobile)) {
      // Mobile in Ethiopia - assume moderate to poor
      newQuality = NetworkQuality.moderate;
    } else if (_currentConnectivity.contains(ConnectivityResult.ethernet)) {
      newQuality = NetworkQuality.excellent;
    } else {
      newQuality = NetworkQuality.moderate;
    }
    
    if (newQuality != _currentQuality) {
      _currentQuality = newQuality;
      _qualityController.add(_currentQuality);
      debugPrint('Network quality changed: $_currentQuality');
    }
  }

  String getQualityMessage() {
    switch (_currentQuality) {
      case NetworkQuality.offline:
        return 'No internet connection';
      case NetworkQuality.poor:
        return 'Poor connection - video may buffer';
      case NetworkQuality.moderate:
        return 'Moderate connection';
      case NetworkQuality.good:
        return 'Good connection';
      case NetworkQuality.excellent:
        return 'Excellent connection';
    }
  }

  String getVideoRecommendation() {
    switch (_currentQuality) {
      case NetworkQuality.offline:
        return 'Download videos while on WiFi to watch offline';
      case NetworkQuality.poor:
        return 'Consider downloading videos for better experience';
      case NetworkQuality.moderate:
        return 'Video may buffer occasionally';
      case NetworkQuality.good:
        return 'Good for streaming videos';
      case NetworkQuality.excellent:
        return 'Perfect for HD video streaming';
    }
  }

  IconData getQualityIcon() {
    switch (_currentQuality) {
      case NetworkQuality.offline:
        return Icons.wifi_off;
      case NetworkQuality.poor:
        return Icons.signal_wifi_0_bar;
      case NetworkQuality.moderate:
        return Icons.network_wifi_2_bar;
      case NetworkQuality.good:
        return Icons.network_wifi_3_bar;
      case NetworkQuality.excellent:
        return Icons.signal_wifi_4_bar;
    }
  }

  void dispose() {
    _subscription?.cancel();
    _qualityController.close();
  }
}
