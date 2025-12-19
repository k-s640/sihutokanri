import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../providers.dart';

class AvailabilitySubmissionScreen extends ConsumerStatefulWidget {
  const AvailabilitySubmissionScreen({super.key});

  @override
  ConsumerState<AvailabilitySubmissionScreen> createState() =>
      _AvailabilitySubmissionScreenState();
}

class _AvailabilitySubmissionScreenState
    extends ConsumerState<AvailabilitySubmissionScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  TimeOfDay _startTime = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 15, minute: 0);

  // Generate 30-minute interval options
  final List<TimeOfDay> _timeOptions = List.generate(
    29, // 9:00 to 23:00 (14 hours * 2 + 1)
    (index) {
      final totalMinutes = 9 * 60 + index * 30;
      return TimeOfDay(hour: totalMinutes ~/ 60, minute: totalMinutes % 60);
    },
  );

  @override
  Widget build(BuildContext context) {
    final myRequestsAsync = ref.watch(myRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('シフト希望提出')),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            locale: 'ja_JP',
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            calendarFormat: CalendarFormat.month,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
          ),
          const Divider(),
          if (_selectedDay != null) ...[
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    '選択日: ${DateFormat('M月d日(E)', 'ja').format(_selectedDay!)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildTimeDropdown(
                        '開始',
                        _startTime,
                        (t) => setState(() => _startTime = t!),
                      ),
                      const Text('〜'),
                      _buildTimeDropdown(
                        '終了',
                        _endTime,
                        (t) => setState(() => _endTime = t!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      await ref
                          .read(mockDataServiceProvider)
                          .submitRequest(_selectedDay!, _startTime, _endTime);
                      ref.invalidate(myRequestsProvider); // Refresh list
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('希望を提出しました')),
                        );
                      }
                    },
                    child: const Text('この日時で提出'),
                  ),
                ],
              ),
            ),
          ] else
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('日付を選択してください'),
            ),
          const Divider(),
          Expanded(
            child: myRequestsAsync.when(
              data: (requests) {
                if (requests.isEmpty) {
                  return const Center(child: Text('提出済みの希望はありません'));
                }
                return ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final req = requests[index];
                    return ListTile(
                      title: Text(DateFormat('M月d日(E)', 'ja').format(req.date)),
                      subtitle: Text(
                        '${req.startTime.format(context)} - ${req.endTime.format(context)}',
                      ),
                      trailing: const Chip(label: Text('提出済')),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('エラー: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeDropdown(
    String label,
    TimeOfDay currentValue,
    ValueChanged<TimeOfDay?> onChanged,
  ) {
    return Column(
      children: [
        Text(label),
        DropdownButton<TimeOfDay>(
          value:
              _timeOptions.contains(currentValue)
                  ? currentValue
                  : _timeOptions.first,
          items:
              _timeOptions.map((time) {
                final timeString =
                    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                return DropdownMenuItem(value: time, child: Text(timeString));
              }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
