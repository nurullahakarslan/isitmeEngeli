import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:noise_meter/noise_meter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DangerPulseApp());
}

class DangerPulseApp extends StatelessWidget {
  const DangerPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Isitme Kalkan',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF005C53),
          brightness: Brightness.light,
        ),
      ),
      home: const SoundGuardianPage(),
    );
  }
}

class AlertEvent {
  AlertEvent({
    required this.time,
    required this.decibel,
    this.latitude,
    this.longitude,
  });

  final DateTime time;
  final double decibel;
  final double? latitude;
  final double? longitude;

  Map<String, dynamic> toMap() {
    return {
      'time': time.toIso8601String(),
      'decibel': decibel,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory AlertEvent.fromMap(Map<String, dynamic> map) {
    return AlertEvent(
      time: DateTime.parse(map['time'] as String),
      decibel: (map['decibel'] as num).toDouble(),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    );
  }
}

class SoundGuardianPage extends StatefulWidget {
  const SoundGuardianPage({super.key});

  @override
  State<SoundGuardianPage> createState() => _SoundGuardianPageState();
}

class _SoundGuardianPageState extends State<SoundGuardianPage> {
  static const String _historyKey = 'danger_history';
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'danger_alert_channel',
    'Tehlike Uyarilari',
    description: 'Yuksek ses algilandiginda acil bildirim gonderir.',
    importance: Importance.max,
  );

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final NoiseMeter _noiseMeter = NoiseMeter();

  StreamSubscription<NoiseReading>? _noiseSubscription;
  List<AlertEvent> _history = <AlertEvent>[];

  double _currentDecibel = 0;
  double _threshold = 78;
  bool _isListening = false;
  bool _isAlertInProgress = false;
  String _status = 'Hazir';
  DateTime _lastAlert = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  @override
  void dispose() {
    _noiseSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initialize() async {
    await _initializeNotifications();
    await _loadHistory();
  }

  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings);
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.createNotificationChannel(_channel);
    await androidImplementation?.requestNotificationsPermission();
  }

  Future<void> _loadHistory() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawItems = prefs.getStringList(_historyKey) ?? <String>[];
    final List<AlertEvent> loaded = rawItems
        .map((String item) => AlertEvent.fromMap(
            jsonDecode(item) as Map<String, dynamic>))
        .toList();
    if (mounted) {
      setState(() {
        _history = loaded;
      });
    }
  }

  Future<void> _saveHistory() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> encoded =
        _history.map((AlertEvent event) => jsonEncode(event.toMap())).toList();
    await prefs.setStringList(_historyKey, encoded);
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _stopListening();
      return;
    }

    final bool granted = await _requestRequiredPermissions();
    if (!granted) {
      setState(() {
        _status = 'Mikrofon / bildirim izni gerekli.';
      });
      return;
    }

    _noiseSubscription = _noiseMeter.noise.listen(
      _onNoise,
      onError: (Object error) {
        if (!mounted) {
          return;
        }
        setState(() {
          _status = 'Mikrofon hatasi: $error';
          _isListening = false;
        });
      },
      cancelOnError: false,
    );

    setState(() {
      _isListening = true;
      _status = 'Dinleme acik';
    });
  }

  Future<void> _stopListening() async {
    await _noiseSubscription?.cancel();
    _noiseSubscription = null;
    if (!mounted) {
      return;
    }
    setState(() {
      _isListening = false;
      _status = 'Dinleme kapali';
    });
  }

  Future<bool> _requestRequiredPermissions() async {
    final Map<Permission, PermissionStatus> statuses = await <Permission>[
      Permission.microphone,
      Permission.notification,
      Permission.locationWhenInUse,
    ].request();

    return statuses[Permission.microphone]?.isGranted == true &&
        statuses[Permission.notification]?.isGranted == true;
  }

  void _onNoise(NoiseReading reading) {
    final double db = reading.meanDecibel;
    if (!mounted) {
      return;
    }

    setState(() {
      _currentDecibel = db;
    });

    final bool cooldownPassed =
        DateTime.now().difference(_lastAlert).inSeconds >= 15;
    if (db >= _threshold && cooldownPassed && !_isAlertInProgress) {
      unawaited(_triggerAlert(db));
    }
  }

  Future<void> _applyThreshold(double value) async {
    if (!mounted) {
      return;
    }

    setState(() {
      _threshold = value;
      if (_isListening) {
        _status = 'Yeni esik aktif: ${value.toStringAsFixed(0)} dB';
      }
    });

    // Kullanici slideri biraktigi anda yeni esigi mevcut sesle degerlendir.
    if (_isListening && _currentDecibel >= value && !_isAlertInProgress) {
      _lastAlert = DateTime.fromMillisecondsSinceEpoch(0);
      await _triggerAlert(_currentDecibel);
    }
  }

  Future<void> _triggerAlert(double db) async {
    if (_isAlertInProgress) {
      return;
    }
    _isAlertInProgress = true;
    _lastAlert = DateTime.now();
    try {
      final Position? pos = await _getPositionSafely();

      final AlertEvent event = AlertEvent(
        time: DateTime.now(),
        decibel: db,
        latitude: pos?.latitude,
        longitude: pos?.longitude,
      );

      if (mounted) {
        setState(() {
          _status = 'Uyari gonderildi (${db.toStringAsFixed(1)} dB)';
          _history.insert(0, event);
          if (_history.length > 50) {
            _history = _history.take(50).toList();
          }
        });
      }

      await _saveHistory();
      await _vibratePattern();
      await _showNotification(event);
    } finally {
      _isAlertInProgress = false;
    }
  }

  Future<void> _vibratePattern() async {
    final bool hasVibrator = await Vibration.hasVibrator();
    if (!hasVibrator) {
      return;
    }
    await Vibration.vibrate(pattern: <int>[0, 400, 150, 400, 150, 750]);
  }

  Future<void> _showNotification(AlertEvent event) async {
    final String locationText = event.latitude == null
        ? 'Konum yok'
        : '${event.latitude!.toStringAsFixed(4)}, ${event.longitude!.toStringAsFixed(4)}';

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'Isitme Kalkan Uyarisi',
      'Yuksek ses: ${event.decibel.toStringAsFixed(1)} dB - $locationText',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.high,
          playSound: false,
          enableVibration: true,
        ),
      ),
    );
  }

  Future<Position?> _getPositionSafely() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
  }

  Future<void> _clearHistory() async {
    setState(() {
      _history.clear();
    });
    await _saveHistory();
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat dateFormat = DateFormat('dd.MM.yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Isitme Kalkan'),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFE8FFF8), Color(0xFFF9FFFE)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  label: 'Anlik desibel gostergesi',
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: <Widget>[
                          Text(
                            '${_currentDecibel.toStringAsFixed(1)} dB',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            minHeight: 14,
                            value: (_currentDecibel / 120).clamp(0, 1),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Durum: $_status',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Uyari Esigi: ${_threshold.toStringAsFixed(0)} dB',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Slider(
                          min: 55,
                          max: 100,
                          value: _threshold,
                          label: _threshold.toStringAsFixed(0),
                          onChanged: (double value) {
                            setState(() {
                              _threshold = value;
                            });
                          },
                          onChangeEnd: (double value) {
                            unawaited(_applyThreshold(value));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  button: true,
                  label: _isListening
                      ? 'Ortam dinlemeyi durdur'
                      : 'Ortam dinlemeyi baslat',
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: _toggleListening,
                    icon: Icon(_isListening ? Icons.stop_circle : Icons.hearing),
                    label: Text(
                      _isListening
                          ? 'Dinlemeyi Durdur'
                          : 'Dinlemeyi Baslat',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: _history.isEmpty ? null : _clearHistory,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Gecmisi Temizle'),
                ),
                const SizedBox(height: 12),
                Text(
                  'Algilanan Olaylar (Offline)',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _history.isEmpty
                      ? const Center(
                          child: Text('Henüz olay kaydi yok.'),
                        )
                      : ListView.separated(
                          itemCount: _history.length,
                            separatorBuilder: (_, int index) =>
                              const SizedBox(height: 6),
                          itemBuilder: (BuildContext context, int index) {
                            final AlertEvent event = _history[index];
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.warning_amber_rounded),
                                title: Text(
                                  '${event.decibel.toStringAsFixed(1)} dB - ${dateFormat.format(event.time)}',
                                ),
                                subtitle: Text(
                                  event.latitude == null
                                      ? 'Konum alinmadi'
                                      : 'Konum: ${event.latitude!.toStringAsFixed(4)}, ${event.longitude!.toStringAsFixed(4)}',
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
