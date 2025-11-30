import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/theme/app_colors.dart';

class NotificationSettings extends StatefulWidget {
  const NotificationSettings({super.key});

  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  late Box _settingsBox;
  bool _orderStatusNotifications = true;
  bool _paymentReminders = true;
  bool _appointmentReminders = true;
  bool _newOrderNotifications = true;
  bool _deliveryReadyNotifications = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _settingsBox = await Hive.openBox('settings');
    setState(() {
      _orderStatusNotifications = _settingsBox.get(
        'notif_order_status',
        defaultValue: true,
      );
      _paymentReminders = _settingsBox.get(
        'notif_payment_reminders',
        defaultValue: true,
      );
      _appointmentReminders = _settingsBox.get(
        'notif_appointment_reminders',
        defaultValue: true,
      );
      _newOrderNotifications = _settingsBox.get(
        'notif_new_orders',
        defaultValue: true,
      );
      _deliveryReadyNotifications = _settingsBox.get(
        'notif_delivery_ready',
        defaultValue: true,
      );
      _soundEnabled = _settingsBox.get('notif_sound', defaultValue: true);
      _vibrationEnabled = _settingsBox.get(
        'notif_vibration',
        defaultValue: true,
      );
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    await _settingsBox.put(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Notification Types',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text('Order Status Updates'),
            subtitle: const Text('Get notified when order status changes'),
            value: _orderStatusNotifications,
            onChanged: (value) {
              setState(() => _orderStatusNotifications = value);
              _saveSetting('notif_order_status', value);
            },
            activeThumbColor: AppColors.primary,
          ),
          SwitchListTile(
            title: const Text('Payment Reminders'),
            subtitle: const Text('Reminders for pending payments'),
            value: _paymentReminders,
            onChanged: (value) {
              setState(() => _paymentReminders = value);
              _saveSetting('notif_payment_reminders', value);
            },
            activeThumbColor: AppColors.primary,
          ),
          SwitchListTile(
            title: const Text('Appointment Reminders'),
            subtitle: const Text('Reminders for upcoming appointments'),
            value: _appointmentReminders,
            onChanged: (value) {
              setState(() => _appointmentReminders = value);
              _saveSetting('notif_appointment_reminders', value);
            },
            activeThumbColor: AppColors.primary,
          ),
          SwitchListTile(
            title: const Text('New Orders'),
            subtitle: const Text('Notify when new orders are received'),
            value: _newOrderNotifications,
            onChanged: (value) {
              setState(() => _newOrderNotifications = value);
              _saveSetting('notif_new_orders', value);
            },
            activeThumbColor: AppColors.primary,
          ),
          SwitchListTile(
            title: const Text('Delivery Ready'),
            subtitle: const Text('Notify when orders are ready for delivery'),
            value: _deliveryReadyNotifications,
            onChanged: (value) {
              setState(() => _deliveryReadyNotifications = value);
              _saveSetting('notif_delivery_ready', value);
            },
            activeThumbColor: AppColors.primary,
          ),
          const Divider(height: 32),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Notification Behavior',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text('Sound'),
            subtitle: const Text('Play sound for notifications'),
            value: _soundEnabled,
            onChanged: (value) {
              setState(() => _soundEnabled = value);
              _saveSetting('notif_sound', value);
            },
            activeThumbColor: AppColors.primary,
          ),
          SwitchListTile(
            title: const Text('Vibration'),
            subtitle: const Text('Vibrate for notifications'),
            value: _vibrationEnabled,
            onChanged: (value) {
              setState(() => _vibrationEnabled = value);
              _saveSetting('notif_vibration', value);
            },
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
