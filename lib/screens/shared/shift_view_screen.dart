import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../providers.dart';
import '../../models/user.dart';
import '../../models/shift.dart';

class ShiftViewScreen extends ConsumerStatefulWidget {
  const ShiftViewScreen({super.key});

  @override
  ConsumerState<ShiftViewScreen> createState() => _ShiftViewScreenState();
}

class _ShiftViewScreenState extends ConsumerState<ShiftViewScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final allShiftsAsync = ref.watch(allShiftsProvider);
    final mockService = ref.read(mockDataServiceProvider);
    final users =
        mockService.allUsers.where((u) => u.role == UserRole.staff).toList();

    // Sort users: Hall -> Kitchen -> Both
    users.sort((a, b) {
      final sectionOrder = {
        StaffSection.hall: 0,
        StaffSection.kitchen: 1,
        StaffSection.both: 2,
      };
      final aOrder = sectionOrder[a.section] ?? 3;
      final bOrder = sectionOrder[b.section] ?? 3;
      return aOrder.compareTo(bOrder);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('確定シフト確認')),
      body: allShiftsAsync.when(
        data: (shifts) {
          return Column(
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
                eventLoader: (day) {
                  // Return a list if there are any shifts on this day
                  final hasShift = shifts.any((s) => isSameDay(s.date, day));
                  return hasShift ? [true] : [];
                },
                calendarStyle: const CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Divider(),
              if (_selectedDay != null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    '${DateFormat('M月d日(E)', 'ja').format(_selectedDay!)} のシフト',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (_selectedDay == null) {
                      return const Center(child: Text('日付を選択してください'));
                    }
                    final dayShifts =
                        shifts
                            .where((s) => isSameDay(s.date, _selectedDay))
                            .toList();

                    if (dayShifts.isEmpty) {
                      return const Center(child: Text('シフトはありません'));
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 1020, // Fixed width for the content
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeaderRow(), // Sticky Header
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: Column(
                                  children: _buildGroupedUserRows(
                                    context,
                                    users,
                                    dayShifts,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('エラー: $e')),
      ),
    );
  }

  List<Widget> _buildGroupedUserRows(
    BuildContext context,
    List<User> users,
    List<Shift> shifts,
  ) {
    List<Widget> rows = [];
    StaffSection? currentSection;

    for (var user in users) {
      if (user.section != currentSection) {
        currentSection = user.section;
        rows.add(_buildSectionHeader(currentSection));
      }
      rows.add(_buildUserRow(context, user, shifts));
    }
    return rows;
  }

  Widget _buildSectionHeader(StaffSection? section) {
    String title = '';
    switch (section) {
      case StaffSection.hall:
        title = '--- ホール ---';
        break;
      case StaffSection.kitchen:
        title = '--- キッチン ---';
        break;
      case StaffSection.both:
        title = '--- 両方 ---';
        break;
      default:
        title = '--- その他 ---';
    }
    return Container(
      width: 1020, // 120 + 15 * 60
      color: Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Row(
      children: [
        const SizedBox(
          width: 120,
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              '名前 / 区分',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        ...List.generate(15, (index) {
          final hour = 9 + index; // 9:00 to 23:00
          return SizedBox(
            width: 60,
            child: Center(
              child: Text('$hour:00', style: const TextStyle(fontSize: 12)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildUserRow(BuildContext context, User user, List<Shift> shifts) {
    final userShift = shifts.firstWhere(
      (s) => s.userId == user.id,
      orElse:
          () => Shift(
            id: '',
            userId: '',
            date: DateTime.now(),
            startTime: const TimeOfDay(hour: 0, minute: 0),
            endTime: const TimeOfDay(hour: 0, minute: 0),
            isConfirmed: false,
          ),
    );

    final hasShift = userShift.id.isNotEmpty;

    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  _getSectionName(user.section),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 50,
          width: 15 * 60.0,
          child: Stack(
            children: [
              // Background Grid
              Row(
                children: List.generate(15, (index) {
                  return Container(
                    width: 60,
                    height: 50,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                  );
                }),
              ),
              // Shift Segments (Overlay)
              if (hasShift)
                ...userShift.segments.map((segment) {
                  return Positioned(
                    left: _calculateOffset(segment.startTime),
                    width: _calculateWidth(segment.startTime, segment.endTime),
                    top: 5,
                    bottom: 5,
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            segment.isBreak
                                ? Colors.grey.shade400
                                : Color(segment.color),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          segment.isBreak ? '休憩' : (segment.label ?? ''),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  double _calculateOffset(TimeOfDay time) {
    final startHour = 9;
    final minutes = (time.hour - startHour) * 60 + time.minute;
    return minutes.toDouble();
  }

  double _calculateWidth(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    return (endMinutes - startMinutes).toDouble();
  }

  String _getSectionName(StaffSection? section) {
    switch (section) {
      case StaffSection.hall:
        return 'ホール';
      case StaffSection.kitchen:
        return 'キッチン';
      case StaffSection.both:
        return '両方';
      default:
        return '-';
    }
  }
}
