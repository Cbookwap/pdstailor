import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/measurement_templates.dart';

class MeasurementForm extends StatefulWidget {
  final String gender;
  final Function(Map<String, double>) onChanged;

  const MeasurementForm({
    super.key,
    required this.gender,
    required this.onChanged,
  });

  @override
  State<MeasurementForm> createState() => _MeasurementFormState();
}

class _MeasurementFormState extends State<MeasurementForm> {
  final Map<String, TextEditingController> _controllers = {};
  List<String> _activeFields = [];

  @override
  void initState() {
    super.initState();
    _loadTemplate();
  }

  @override
  void didUpdateWidget(MeasurementForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gender != widget.gender) {
      _loadTemplate();
    }
  }

  void _loadTemplate() {
    // Clear existing (optional: could keep common fields)
    // _controllers.clear(); 
    // _activeFields.clear();
    
    final template = MeasurementTemplates.getTemplate(widget.gender);
    setState(() {
      _activeFields = List.from(template);
      for (var field in _activeFields) {
        if (!_controllers.containsKey(field)) {
          _controllers[field] = TextEditingController();
        }
      }
    });
  }

  void _addField() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Add Custom Measurement'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Measurement Name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  setState(() {
                    final name = controller.text;
                    if (!_activeFields.contains(name)) {
                      _activeFields.add(name);
                      _controllers[name] = TextEditingController();
                    }
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _notifyChanged() {
    final Map<String, double> measurements = {};
    _controllers.forEach((key, controller) {
      if (controller.text.isNotEmpty) {
        measurements[key] = double.tryParse(controller.text) ?? 0.0;
      }
    });
    widget.onChanged(measurements);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Measurements (${widget.gender})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            TextButton.icon(
              onPressed: _addField,
              icon: const Icon(Icons.add),
              label: const Text('Add Field'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.5,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: _activeFields.length,
          itemBuilder: (context, index) {
            final field = _activeFields[index];
            return TextFormField(
              controller: _controllers[field],
              decoration: InputDecoration(
                labelText: field,
                suffixText: 'in',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => _notifyChanged(),
            );
          },
        ),
      ],
    );
  }
}
