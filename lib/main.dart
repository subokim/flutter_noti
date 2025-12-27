import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

final List<String> quotes = [
  "삶이 있는 한 희망은 있다. - 키케로",
  "산다는것 그것은 치열한 전투이다. - 로망로랑",
  "하루에 3시간을 걸으면 7년 후에 지구를 한바퀴 돌 수 있다. - 새뮤얼존슨",
  "언제나 현재에 집중할수 있다면 행복할것이다. - 파울로 코엘료",
  "진정으로 웃으려면 고통을 참아야하며, 나아가 고통을 즐길 줄 알아야 해. - 찰리 채플린"
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize timezone data
  tz.initializeTimeZones();
  
  // Initialize notifications
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );
  
  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Alarm Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'App Alarm Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Timer? _timer;
  int _secondsRemaining = 0;
  bool _isCountingDown = false;
  String _currentQuote = '';
  String _nextQuote = '';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _isCountingDown = true;
      _secondsRemaining = 120; // 2 minutes in seconds
      _currentQuote = quotes[DateTime.now().millisecondsSinceEpoch % quotes.length];
      _nextQuote = '';
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
          // When there's 10 seconds left, prepare the next quote
          if (_secondsRemaining == 10) {
            _nextQuote = quotes[(DateTime.now().millisecondsSinceEpoch + 1000) % quotes.length];
          }
        });
      } else {
        _timer?.cancel();
        setState(() {
          _isCountingDown = false;
          _currentQuote = _nextQuote.isNotEmpty ? _nextQuote : _currentQuote;
          _nextQuote = '';
        });
      }
    });
  }

  Future<void> _scheduleNotification() async {
    if (!_isCountingDown) {
      _startCountdown();
    }
    
    // Get a random quote for the notification
    final random = DateTime.now().millisecondsSinceEpoch % quotes.length;
    final quote = quotes[random];
    
    // Schedule notification for 2 minutes from now
    final scheduledTime = DateTime.now().add(const Duration(minutes: 2));
    final tz.TZDateTime scheduledDate = tz.TZDateTime.from(scheduledTime, tz.local);
    
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'channel_id',
      '알림 채널',
      channelDescription: '명언 알림을 위한 채널',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    
    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      '오늘의 명언',
      quote,
      scheduledDate,
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('명언 알리미'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (_isCountingDown) ...[
              Text(
                '${(_secondsRemaining ~/ 60).toString().padLeft(2, '0')}:${(_secondsRemaining % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 30),
              const Text(
                '남은 시간',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  _currentQuote,
                  style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),
              ),
              if (_nextQuote.isNotEmpty) ...[
                const SizedBox(height: 30),
                const Text(
                  '다음 명언이 곧 표시됩니다...',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ] else ...[
              const Text(
                '아래 버튼을 눌러',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 10),
              const Text(
                '2분 후에 오늘의 명언을',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 10),
              const Text(
                '알림으로 받아보세요!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              if (_currentQuote.isNotEmpty) ...[
                const SizedBox(height: 40),
                const Text(
                  '마지막으로 보여드린 명언',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    _currentQuote,
                    style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _scheduleNotification,
        tooltip: '알림 설정',
        child: const Icon(Icons.notifications_active),
      ),
    );
  }
}
