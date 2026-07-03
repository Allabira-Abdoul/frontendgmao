import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../domain/models/work_order.dart';
import '../domain/models/maintenance_schedule.dart';

class CalendarView extends StatefulWidget {
  final List<WorkOrder> workOrders;
  final List<MaintenanceSchedule> schedules;
  final Function(WorkOrder) onWorkOrderTapped;

  const CalendarView({
    super.key,
    required this.workOrders,
    required this.schedules,
    required this.onWorkOrderTapped,
  });

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  DateTime _currentMonth = DateTime.now();

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: _buildCalendarGrid(),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _previousMonth,
          ),
          Text(
            DateFormat('MMMM yyyy').format(_currentMonth),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _nextMonth,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    
    // Calculate the start day of the week (0 = Sunday, 1 = Monday, etc.)
    // We'll use Monday as the first day of the week
    int weekdayOffset = firstDayOfMonth.weekday - 1;
    if (weekdayOffset < 0) weekdayOffset = 6;

    final int totalDays = lastDayOfMonth.day;
    final int totalCells = weekdayOffset + totalDays;
    final int totalRows = (totalCells / 7).ceil();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildDaysOfWeek(),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.2, // Tweak this based on space available
              ),
              itemCount: totalRows * 7,
              itemBuilder: (context, index) {
                if (index < weekdayOffset || index >= weekdayOffset + totalDays) {
                  return const SizedBox.shrink(); // Empty cell
                }
                final day = index - weekdayOffset + 1;
                final date = DateTime(_currentMonth.year, _currentMonth.month, day);
                final dayOrders = _getOrdersForDate(date);
                final daySchedules = _getSchedulesForDate(date);
                
                final isToday = date.year == DateTime.now().year &&
                                date.month == DateTime.now().month &&
                                date.day == DateTime.now().day;

                return _buildDayCell(date, dayOrders, daySchedules, isToday);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaysOfWeek() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: days.map((day) {
        return Expanded(
          child: Center(
            child: Text(
              day,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDayCell(DateTime date, List<WorkOrder> orders, List<MaintenanceSchedule> schedules, bool isToday) {
    return InkWell(
      onTap: () {
        if (orders.isNotEmpty || schedules.isNotEmpty) {
          _showOrdersDialog(date, orders, schedules);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isToday ? Colors.blue.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isToday ? Colors.blue : Colors.grey.shade300,
            width: isToday ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                color: isToday ? Colors.blue : Colors.black87,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            if (orders.isNotEmpty || schedules.isNotEmpty)
              Expanded(
                child: ListView(
                  children: [
                    ...orders.map((wo) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: wo.priority == 'CRITICAL' ? Colors.red : (wo.priority == 'HIGH' ? Colors.orange : Colors.blueGrey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          wo.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      );
                    }),
                    ...schedules.map((sch) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '[Sched] ${sch.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      );
                    }),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<WorkOrder> _getOrdersForDate(DateTime date) {
    return widget.workOrders.where((wo) {
      if (wo.scheduledStartDate == null) return false;
      return wo.scheduledStartDate!.year == date.year &&
             wo.scheduledStartDate!.month == date.month &&
             wo.scheduledStartDate!.day == date.day;
    }).toList();
  }

  List<MaintenanceSchedule> _getSchedulesForDate(DateTime date) {
    return widget.schedules.where((sch) {
      if (sch.nextScheduledDate == null) return false;
      return sch.nextScheduledDate!.year == date.year &&
             sch.nextScheduledDate!.month == date.month &&
             sch.nextScheduledDate!.day == date.day;
    }).toList();
  }

  void _showOrdersDialog(DateTime date, List<WorkOrder> orders, List<MaintenanceSchedule> schedules) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Scheduled on ${DateFormat('MMM d, yyyy').format(date)}'),
          content: SizedBox(
            width: 400,
            child: ListView(
              shrinkWrap: true,
              children: [
                if (orders.isNotEmpty) const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text('Bons de travail', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                ...orders.map((wo) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(wo.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Status: ${wo.status}\nPriority: ${wo.priority}'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.pop(context); // Close dialog
                      widget.onWorkOrderTapped(wo);
                    },
                  ),
                )),
                if (schedules.isNotEmpty) const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text('Maintenance Schedules', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                ...schedules.map((sch) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(sch.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Frequency: ${sch.frequency}\nType: ${sch.maintenanceType}'),
                    trailing: const Icon(Icons.event),
                  ),
                )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
