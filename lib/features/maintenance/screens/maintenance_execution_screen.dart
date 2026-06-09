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

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<MaintenanceNotifier>();
    _notifier.addListener(_onStateChanged);
    _loadWorkOrder();
  }

  void _loadWorkOrder() {
    final wos = _notifier.workOrders;
    final index = wos.indexWhere((w) => w.id == widget.workOrderId);
    if (index != -1) {
      _workOrder = wos[index];
    }
  }

  void _onStateChanged() {
    setState(() {
      _loadWorkOrder();
    });
  }

  @override
  void dispose() {
    _notifier.removeListener(_onStateChanged);
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _attentionReasonController.dispose();
    _usageHoursController.dispose();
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
    if (_workOrder == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Intervention Execution')),
        body: const Center(child: Text('Work Order not found.')),
      );
    }

    final isStarted = _workOrder!.status == 'IN_PROGRESS';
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

            if (!isStarted && !isDone)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24), // Massive tap target
                  backgroundColor: Colors.blue,
                ),
                onPressed: () {
                  _notifier.startIntervention(_workOrder!.id, 'new-intervention-id'); // In a real app we'd map to actual intervention
                },
                child: const Text('START INTERVENTION', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),

            if (isStarted) ...[
              const Divider(),
              const Text('Measurements & Inspections', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              // Mock Inspection Task form
              _buildInspectionForm('Tread Depth', 'mm'),
              _buildInspectionForm('Pressure', 'PSI'),

              const SizedBox(height: 24),
              const Divider(),
              const Text('Daily Readings & Status', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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

              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24), // Massive tap target
                  backgroundColor: Colors.green,
                ),
                onPressed: () {
                  // End intervention and save locally via SyncActionQueue
                  final data = {
                    'tread_depth': _controllers['Tread Depth']?.text,
                    'pressure': _controllers['Pressure']?.text,
                    'usage_hours': _usageHoursController.text.isNotEmpty ? double.tryParse(_usageHoursController.text) : null,
                    'requires_attention': _requiresAttention,
                    'attention_reason': _attentionReasonController.text,
                    'observations': 'Inspection completed.', // Default observation
                    'performed_by': '00000000-0000-0000-0000-000000000000', // Mock UUID for now
                  };
                  
                  if (_workOrder!.type == 'INSPECTION') {
                    _notifier.createInspection(_workOrder!.id, data);
                  } else {
                    _notifier.endIntervention(_workOrder!.id, 'new-intervention-id', data);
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

  Widget _buildInspectionForm(String metric, String unit) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Measure: $metric', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _getController(metric),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(fontSize: 24), // Huge text for visibility
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: 'Enter value',
                      contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16), // Large tap area
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Text(unit, style: Theme.of(context).textTheme.headlineSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
