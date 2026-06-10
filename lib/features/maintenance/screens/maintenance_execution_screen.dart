import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../domain/models/work_order.dart';
import '../adapters/driving/state/maintenance_notifier.dart';

class InterventionExecutionScreen extends StatefulWidget {
  final String workOrderId;

  const InterventionExecutionScreen({super.key, required this.workOrderId});

  @override
  State<InterventionExecutionScreen> createState() => _InterventionExecutionScreenState();
}

class _InterventionExecutionScreenState extends State<InterventionExecutionScreen> {
  late final MaintenanceNotifier _notifier;
  WorkOrder? _workOrder;
  
  // Temporary state for form measurements
  final Map<String, TextEditingController> _controllers = {};
  bool _requiresAttention = false;
  final TextEditingController _attentionReasonController = TextEditingController();
  final TextEditingController _usageHoursController = TextEditingController();
  final TextEditingController _observationsController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _executionId; // Store the intervention/inspection ID
  bool _isStarting = false;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<MaintenanceNotifier>();
    _notifier.addListener(_onStateChanged);
    if (_notifier.workOrders.isEmpty && !_notifier.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _notifier.fetchWorkOrders();
      });
    }
    _loadWorkOrder();
  }

  void _loadWorkOrder() {
    final wos = _notifier.workOrders;
    final index = wos.indexWhere((w) => w.id == widget.workOrderId);
    if (index != -1) {
      _workOrder = wos[index];
      
      // Restore executionId if already in progress
      if (_workOrder!.status == 'IN_PROGRESS' && _executionId == null) {
        if (_workOrder!.type == 'INTERVENTION' && _workOrder!.interventions.isNotEmpty) {
          _executionId = _workOrder!.interventions.last['id'];
        } else if (_workOrder!.type == 'INSPECTION' && _workOrder!.inspections.isNotEmpty) {
          _executionId = _workOrder!.inspections.last['id'];
        }
      }
    }
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {
        _loadWorkOrder();
      });
    }
  }

  @override
  void dispose() {
    _notifier.removeListener(_onStateChanged);
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _attentionReasonController.dispose();
    _usageHoursController.dispose();
    _observationsController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  TextEditingController _getController(String id) {
    if (!_controllers.containsKey(id)) {
      _controllers[id] = TextEditingController();
    }
    return _controllers[id]!;
  }

  @override
  Widget build(BuildContext context) {
    if (_notifier.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Work Execution')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_workOrder == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Work Execution')),
        body: const Center(child: Text('Work Order not found.')),
      );
    }

    // If it's IN_PROGRESS but we have no executionId, treat it as not started so user can create one
    final isStarted = _workOrder!.status == 'IN_PROGRESS' && _executionId != null;
    final isDone = _workOrder!.status == 'COMPLETED';
    final isInspection = _workOrder!.type == 'INSPECTION';

    return Scaffold(
      appBar: AppBar(
        title: Text('Execute: ${_workOrder!.title}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Header
            Container(
              padding: const EdgeInsets.all(16),
              color: isDone ? Colors.green : (isStarted ? Colors.orange : Colors.grey[300]),
              child: Center(
                child: Text(
                  'STATUS: ${_workOrder!.status}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: (isStarted || isDone) ? Colors.white : Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Asset Info
            Text('Asset: ${_workOrder!.assetName}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Description: ${_workOrder!.description}', style: const TextStyle(fontSize: 16)),
            Text('Type: ${_workOrder!.type}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),

            if (!isStarted && !isDone)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24), // Massive tap target
                  backgroundColor: Colors.blue,
                ),
                onPressed: _isStarting ? null : () async {
                  setState(() => _isStarting = true);
                  final id = await _notifier.startWork(_workOrder!.id);
                  setState(() {
                    _executionId = id;
                    _isStarting = false;
                  });
                },
                child: _isStarting 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text('START ${isInspection ? "INSPECTION" : "INTERVENTION"}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),

            if (isStarted) ...[
              const Divider(),
              Text('${isInspection ? "Inspection" : "Intervention"} Details', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              if (isInspection) ...[
                TextFormField(
                  controller: _observationsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Observations',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _usageHoursController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Meter Reading (Usage Hours)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.timer),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Requires Attention / Anomaly Detected', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                  value: _requiresAttention,
                  activeColor: Colors.red,
                  onChanged: (val) {
                    setState(() {
                      _requiresAttention = val;
                    });
                  },
                ),
                if (_requiresAttention) ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _attentionReasonController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Anomaly Details / Reason',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ] else ...[
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Intervention Description / Notes',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Measurements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildMeasurementForm('Tread Depth', 'mm'),
                _buildMeasurementForm('Pressure', 'PSI'),
              ],

              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24), // Massive tap target
                  backgroundColor: Colors.green,
                ),
                onPressed: () {
                  if (_executionId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: Execution ID not found. Restart work.')));
                    return;
                  }

                  if (isInspection) {
                    final data = <String, dynamic>{};
                    if (_observationsController.text.isNotEmpty) data['observations'] = _observationsController.text;
                    if (_usageHoursController.text.isNotEmpty) data['usage_hours_recorded'] = double.tryParse(_usageHoursController.text);
                    data['requires_attention'] = _requiresAttention;
                    if (_attentionReasonController.text.isNotEmpty) data['attention_reason'] = _attentionReasonController.text;
                    _notifier.completeInspection(_workOrder!.id, _executionId!, data);
                  } else {
                    final List<Map<String, dynamic>> measurements = [];
                    if (_controllers['Tread Depth']?.text.isNotEmpty == true) {
                      measurements.add({
                        'metric_name': 'Tread Depth',
                        'value': double.tryParse(_controllers['Tread Depth']!.text) ?? 0.0,
                        'unit': 'mm',
                        'is_threshold_breached': false,
                      });
                    }
                    if (_controllers['Pressure']?.text.isNotEmpty == true) {
                      measurements.add({
                        'metric_name': 'Pressure',
                        'value': double.tryParse(_controllers['Pressure']!.text) ?? 0.0,
                        'unit': 'PSI',
                        'is_threshold_breached': false,
                      });
                    }

                    final data = {
                      'description': _descriptionController.text.isNotEmpty ? _descriptionController.text : 'Completed intervention',
                      'measurements': measurements,
                    };
                    _notifier.completeIntervention(_workOrder!.id, _executionId!, data);
                  }
                },
                child: const Text('SUBMIT & COMPLETE', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementForm(String label, String unit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: _getController(label),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: '$label ($unit)',
          border: const OutlineInputBorder(),
          suffixText: unit,
        ),
      ),
    );
  }
}
