import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/app_preferences.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  Future<String>? actionResult;

  final notifications = FlutterLocalNotificationsPlugin();
  late final ready = notifications
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_order'),
        ),
      )
      .catchError((_) => false);

  final details = const NotificationDetails(
    android: AndroidNotificationDetails(
      'order_updates',
      'Order updates',
      visibility: NotificationVisibility.private,
    ),
  );

  Future<String> requestAlerts() async {
    final status = await Permission.notification.request();
    if (status.isGranted) return 'Notifications allowed';
    if (status.isPermanentlyDenied) {
      return 'Use app settings to enable notifications';
    }
    return 'Notifications remain off';
  }

  Future<String> checkAlerts() async {
    final status = await Permission.notification.status;
    if (status.isGranted) return 'Notifications allowed';
    return 'Notifications are off';
  }

  Future<String> openSettings() async {
    final opened = await openAppSettings();
    if (!opened) return 'Settings could not be opened';
    return 'After returning, press Check permission';
  }

  Future<String> sendUpdate() async {
    if (await ready != true) return 'Notification setup failed';
    if (!await Permission.notification.isGranted) {
      return 'Enable notifications first';
    }
    await notifications.show(
      id: 1,
      title: 'Order updated',
      body: 'Open the app to view your order.',
      notificationDetails: details,
    );
    return 'Notification submitted';
  }

  Future<String> removeUpdate() async {
    if (await ready != true) return 'Notification setup failed';
    await notifications.cancel(id: 1);
    return 'Active notification removed';
  }

  @override
  Widget build(BuildContext context) {
    final config = AppPreferences.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          config.text('Permissions & Notifications', 'Permissions & Notifications'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    config.text(
                      'Gestion des permissions (Notifications)',
                      'Permission Handling (Notifications)',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    config.text(
                      'Les notifications utilisent un texte générique (« Order updated ») avec NotificationVisibility.private pour ne jamais exposer d’adresse ou de nom sur l’écran verrouillé.',
                      'Notifications use generic text ("Order updated") with NotificationVisibility.private so no personal address or name appears on the lock screen.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        actionResult = requestAlerts();
                      });
                    },
                    child: const Text('Enable notifications'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              actionResult = checkAlerts();
                            });
                          },
                          child: const Text('Check permission'),
                        ),
                      ),
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              actionResult = openSettings();
                            });
                          },
                          child: const Text('Open app settings'),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        actionResult = sendUpdate();
                      });
                    },
                    child: const Text('Show update'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        actionResult = removeUpdate();
                      });
                    },
                    child: const Text('Remove update'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FutureBuilder<String>(
                future: actionResult,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text('Please wait');
                  }
                  if (snapshot.hasError) return const Text('Action failed');
                  return Text(snapshot.data ?? 'Choose an action');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
