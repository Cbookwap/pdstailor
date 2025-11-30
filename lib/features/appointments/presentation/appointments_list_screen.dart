import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tailor_assistant/features/appointments/domain/entities/appointment.dart';
import 'package:tailor_assistant/features/appointments/data/models/appointment_model.dart';
import 'package:tailor_assistant/features/appointments/data/repositories/appointment_repository_impl.dart';

class AppointmentsListScreen extends ConsumerStatefulWidget {
  const AppointmentsListScreen({super.key});

  @override
  ConsumerState<AppointmentsListScreen> createState() =>
      _AppointmentsListScreenState();
}

class _AppointmentsListScreenState
    extends ConsumerState<AppointmentsListScreen> {
  List<Appointment> _appointments = [];
  bool _isLoading = true;
  String _filter = 'upcoming'; // 'upcoming', 'today', 'all'

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() => _isLoading = true);

    try {
      final box = await Hive.openBox<AppointmentModel>('appointments');
      final repository = AppointmentRepositoryImpl(box);

      List<Appointment> appointments;
      if (_filter == 'today') {
        appointments = await repository.getTodayAppointments();
      } else if (_filter == 'upcoming') {
        appointments = await repository.getUpcomingAppointments();
      } else {
        appointments = await repository.getAppointments();
      }

      appointments.sort((a, b) => a.fullDateTime.compareTo(b.fullDateTime));

      setState(() {
        _appointments = appointments;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAppointments,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Today'),
                  selected: _filter == 'today',
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _filter = 'today');
                      _loadAppointments();
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Upcoming'),
                  selected: _filter == 'upcoming',
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _filter = 'upcoming');
                      _loadAppointments();
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('All'),
                  selected: _filter == 'all',
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _filter = 'all');
                      _loadAppointments();
                    }
                  },
                ),
              ],
            ),
          ),

          // Appointments List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _appointments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No appointments found',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _appointments.length,
                    itemBuilder: (context, index) {
                      final appointment = _appointments[index];
                      return _AppointmentCard(
                        appointment: appointment,
                        onStatusChanged: _loadAppointments,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback onStatusChanged;

  const _AppointmentCard({
    required this.appointment,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = appointment.isToday;
    final isPast = appointment.isPast;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(appointment.status),
          child: Icon(
            _getTypeIcon(appointment.appointmentType),
            color: Colors.white,
          ),
        ),
        title: Text(
          _getTypeLabel(appointment.appointmentType),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  '${appointment.appointmentDate.day}/${appointment.appointmentDate.month}/${appointment.appointmentDate.year}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(width: 12),
                Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  appointment.appointmentTime,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _getStatusLabel(appointment.status),
              style: TextStyle(
                color: _getStatusColor(appointment.status),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: isToday && !isPast
            ? Chip(
                label: const Text('TODAY', style: TextStyle(fontSize: 10)),
                backgroundColor: Colors.orange.shade100,
                labelStyle: TextStyle(color: Colors.orange.shade900),
              )
            : null,
        onTap: () => _showAppointmentDetails(context),
      ),
    );
  }

  void _showAppointmentDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getTypeLabel(appointment.appointmentType),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _DetailRow(
              icon: Icons.calendar_today,
              label: 'Date',
              value:
                  '${appointment.appointmentDate.day}/${appointment.appointmentDate.month}/${appointment.appointmentDate.year}',
            ),
            _DetailRow(
              icon: Icons.access_time,
              label: 'Time',
              value: appointment.appointmentTime,
            ),
            _DetailRow(
              icon: Icons.timer,
              label: 'Duration',
              value: '${appointment.durationMinutes} minutes',
            ),
            _DetailRow(
              icon: Icons.info_outline,
              label: 'Status',
              value: _getStatusLabel(appointment.status),
            ),
            if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Notes:', style: TextStyle(color: Colors.grey.shade600)),
              Text(appointment.notes!),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.scheduled:
        return Colors.blue;
      case AppointmentStatus.confirmed:
        return Colors.green;
      case AppointmentStatus.completed:
        return Colors.grey;
      case AppointmentStatus.cancelled:
        return Colors.red;
      case AppointmentStatus.noShow:
        return Colors.orange;
    }
  }

  IconData _getTypeIcon(AppointmentType type) {
    switch (type) {
      case AppointmentType.measurement:
        return Icons.straighten;
      case AppointmentType.fitting:
        return Icons.checkroom;
      case AppointmentType.pickup:
        return Icons.shopping_bag;
      case AppointmentType.consultation:
        return Icons.chat;
      case AppointmentType.delivery:
        return Icons.local_shipping;
    }
  }

  String _getTypeLabel(AppointmentType type) {
    switch (type) {
      case AppointmentType.measurement:
        return 'Measurement';
      case AppointmentType.fitting:
        return 'Fitting';
      case AppointmentType.pickup:
        return 'Pickup';
      case AppointmentType.consultation:
        return 'Consultation';
      case AppointmentType.delivery:
        return 'Delivery';
    }
  }

  String _getStatusLabel(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.scheduled:
        return 'Scheduled';
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.noShow:
        return 'No Show';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Text('$label:', style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
