import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  int _notificationId = 0;

  Future<void> init() async {
    // Pengaturan inisialisasi untuk Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Pengaturan inisialisasi untuk iOS/macOS
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Gabungkan semua pengaturan
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle ketika notifikasi ditekan
      },
    );

    // Minta izin untuk Android 13+
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    final IOSFlutterLocalNotificationsPlugin? iosPlugin =
        _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> showTimeNotification() async {
    // Ambil waktu saat ini
    final DateTime now = DateTime.now();
    final String jam = now.hour.toString().padLeft(2, '0');
    final String menit = now.minute.toString().padLeft(2, '0');
    final String detik = now.second.toString().padLeft(2, '0');
    final String pesanWaktu =
        'Anda menekan tombol pada waktu $jam:$menit:$detik';

    // Pengaturan detail notifikasi untuk Android
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'waktu_channel_id',
      'Notifikasi Waktu',
      channelDescription: 'Channel untuk notifikasi waktu tekan tombol',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    // Pengaturan detail notifikasi untuk iOS/macOS
    const DarwinNotificationDetails darwinNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // Gabungkan semua detail notifikasi
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
      macOS: darwinNotificationDetails,
    );

    // Tampilkan notifikasi
    await _flutterLocalNotificationsPlugin.show(
      _notificationId++,
      'Notifikasi Waktu',
      pesanWaktu,
      notificationDetails,
    );
  }
}
