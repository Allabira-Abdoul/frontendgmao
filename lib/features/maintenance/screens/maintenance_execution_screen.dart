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
        if (_workOrder!.interventions.isNotEmpty) {
          _executionId = _workOrder!.interventions.last['id'];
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
            const SizedBox(height: 24),

            if (_workOrder!.interventions.isNotEmpty) ...[
              const Text('Logged Interventions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _workOrder!.interventions.length,
                itemBuilder: (context, index) {
                  final inv = _workOrder!.interventions[index];
                  return Card(
                    child: ListTile(
                      title: Text(inv['description'] ?? 'No description'),
                      subtitle: Text('Started: ${inv['started_at'] ?? 'Unknown'}\nEnded: ${inv['ended_at'] ?? 'In Progress'}'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],

            if (!isStarted && !isDone) ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24),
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
                  : const Text('START NEW INTERVENTION', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  side: const BorderSide(color: Colors.green, width: 2),
                ),
                onPressed: () {
                  _notifier.updateWorkOrderStatus(_workOrder!.id, 'COMPLETED');
                },
                child: const Text('MARK WORK ORDER AS COMPLETED', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
              ),
            ],

            if (isStarted) ...[
              const Divider(),
              const Text('Intervention Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Work Description / Notes',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_workOrder!.isMetricMeasurement) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _getController('metric'),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Measurement Value (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                const Text('Measurements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildMeasurementForm('Tread Depth', 'mm'),
                _buildMeasurementForm('Pressure', 'PSI'),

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
                  setState(() {
                    _executionId = null;
                    _descriptionController.clear();
                    for (var c in _controllers.values) {
                      c.clear();
                    }
                  });
                },
                child: const Text('LOG INTERVENTION', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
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
