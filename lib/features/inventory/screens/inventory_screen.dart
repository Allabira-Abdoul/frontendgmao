import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../core/theme.dart';
import '../../assets/adapters/driving/state/asset_notifier.dart';
import '../../../core/db/app_database.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({Key? key}) : super(key: key);

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late final AssetNotifier _notifier;
  String _filterType = 'ALL'; // ALL, SPARE_PART, CONSUMABLE

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<AssetNotifier>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifier.loadInventoryItems();
    });
  }

  void _showConsumeDialog(InventoryItem item) {
    int amountToConsume = 1;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Consommer du stock'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Article: ${item.name}'),
                  const SizedBox(height: 8),
                  Text('Stock actuel: ${item.stockQuantity} ${item.unitOfMeasure}'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: amountToConsume > 1
                            ? () => setStateDialog(() => amountToConsume--)
                            : null,
                      ),
                      Text('$amountToConsume', style: const TextStyle(fontSize: 20)),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: amountToConsume < item.stockQuantity
                            ? () => setStateDialog(() => amountToConsume++)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: amountToConsume > 0 && amountToConsume <= item.stockQuantity
                      ? () {
                          _notifier.consumeItem(item.id, amountToConsume);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$amountToConsume ${item.unitOfMeasure} consommé(s)')),
                          );
                        }
                      : null,
                  child: const Text('Confirmer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Gestion des Stocks'),
        actions: [
          DropdownButton<String>(
            value: _filterType,
            dropdownColor: Colors.white,
            underline: const SizedBox(),
            icon: const Icon(Icons.filter_list, color: AppTheme.primaryGreen),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _filterType = newValue;
                });
              }
            },
            items: const [
              DropdownMenuItem(value: 'ALL', child: Text('Tous')),
              DropdownMenuItem(value: 'SPARE_PART', child: Text('Pièces de rechange')),
              DropdownMenuItem(value: 'CONSUMABLE', child: Text('Consommables')),
            ],
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, child) {
          final items = _notifier.inventoryItems;
          
          if (items.isEmpty) {
            return const Center(child: Text('Aucun article en stock.'));
          }

          final filteredItems = items.where((item) {
            if (_filterType == 'ALL') return true;
            return item.itemType == _filterType;
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              final item = filteredItems[index];
              final isLowStock = item.stockQuantity <= item.reorderPoint;

              return Card(
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    color: isLowStock ? Colors.orange.shade300 : Colors.grey.shade200,
                    width: isLowStock ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: item.itemType == 'SPARE_PART' 
                              ? Colors.blue.withValues(alpha: 0.1) 
                              : Colors.purple.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          item.itemType == 'SPARE_PART' ? Icons.settings : Icons.water_drop,
                          color: item.itemType == 'SPARE_PART' ? Colors.blue : Colors.purple,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'P/N: ${item.partNumber} • Cat: ${item.category ?? "N/A"}',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              if (isLowStock)
                                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                              const SizedBox(width: 4),
                              Text(
                                '${item.stockQuantity} ${item.unitOfMeasure}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: isLowStock ? Colors.orange : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: item.stockQuantity > 0 
                                ? () => _showConsumeDialog(item)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline, size: 16),
                            label: const Text('Consommer'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
