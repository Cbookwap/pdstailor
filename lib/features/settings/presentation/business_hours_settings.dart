import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/theme/app_colors.dart';

class BusinessHoursSettings extends StatefulWidget {
  const BusinessHoursSettings({super.key});

  @override
  State<BusinessHoursSettings> createState() => _BusinessHoursSettingsState();
}

class _BusinessHoursSettingsState extends State<BusinessHoursSettings> {
  late Box _settingsBox;
  final Map<String, Map<String, dynamic>> _businessHours = {};
  final List<String> _daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _settingsBox = await Hive.openBox('settings');
    setState(() {
      for (var day in _daysOfWeek) {
        _businessHours[day] = {
          'isOpen': _settingsBox.get(
            '${day}_isOpen',
            defaultValue: day != 'Sunday',
          ),
          'openTime': _settingsBox.get(
            '${day}_openTime',
            defaultValue: '09:00',
          ),
          'closeTime': _settingsBox.get(
            '${day}_closeTime',
            defaultValue: '18:00',
          ),
        };
      }
    });
  }

  Future<void> _saveHours(String day, String key, dynamic value) async {
    await _settingsBox.put('${day}_$key', value);
  }

  Future<void> _selectTime(
    BuildContext context,
    String day,
    String type,
  ) async {
    final currentTime =
        _businessHours[day]![type == 'open' ? 'openTime' : 'closeTime']
            as String;
    final parts = currentTime.split(':');
    final initialTime = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked != null) {
      final timeString =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        _businessHours[day]![type == 'open' ? 'openTime' : 'closeTime'] =
            timeString;
      });
      _saveHours(day, type == 'open' ? 'openTime' : 'closeTime', timeString);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business Hours')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Set your shop opening hours',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
          ..._daysOfWeek.map((day) => _buildDayCard(day)),
        ],
      ),
    );
  }

  Widget _buildDayCard(String day) {
    final hours = _businessHours[day];
    if (hours == null) return const SizedBox.shrink();

    final isOpen = hours['isOpen'] as bool;
    final openTime = hours['openTime'] as String;
    final closeTime = hours['closeTime'] as String;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  day,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Switch(
                  value: isOpen,
                  onChanged: (value) {
                    setState(() => _businessHours[day]!['isOpen'] = value);
                    _saveHours(day, 'isOpen', value);
                  },
                  activeThumbColor: AppColors.primary,
                ),
              ],
            ),
            if (isOpen) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context, day, 'open'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Opens',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              openTime,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context, day, 'close'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Closes',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              closeTime,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Closed', style: TextStyle(color: Colors.grey)),
              ),
          ],
        ),
      ),
    );
  }
}
