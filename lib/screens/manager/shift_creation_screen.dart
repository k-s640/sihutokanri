import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../providers.dart';
import '../../models/user.dart';
import '../../models/shift_request.dart';
import '../../models/shift.dart';

class ShiftCreationScreen extends ConsumerStatefulWidget {
  const ShiftCreationScreen({super.key});

  @override
  ConsumerState<ShiftCreationScreen> createState() =>
      _ShiftCreationScreenState();
}

class _ShiftCreationScreenState extends ConsumerState<ShiftCreationScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final allRequestsAsync = ref.watch(allRequestsProvider);
    final allShiftsAsync = ref.watch(allShiftsProvider);
    final isConfirmedAsync = ref.watch(
      isScheduleConfirmedProvider(_selectedDay),
    );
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
      appBar: AppBar(
        title: const Text('シフト作成 (Gantt View)'),
        actions: [
          isConfirmedAsync.when(
            data:
                (isConfirmed) =>
                    isConfirmed
                        ? const Chip(
                          label: Text(
                            '確定済',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.green,
                        )
                        : TextButton(
                          onPressed: () async {
                            await mockService.confirmSchedule(_selectedDay);
                            ref.invalidate(
                              isScheduleConfirmedProvider(_selectedDay),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('シフトを確定しました')),
                              );
                            }
                          },
                          child: const Text(
                            '確定する',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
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
            calendarFormat: CalendarFormat.week,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              '${DateFormat('M月d日(E)', 'ja').format(_selectedDay)} のシフト状況',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: allRequestsAsync.when(
              data: (requests) {
                return allShiftsAsync.when(
                  data: (shifts) {
                    final dayRequests =
                        requests
                            .where((r) => isSameDay(r.date, _selectedDay))
                            .toList();
                    final dayShifts =
                        shifts
                            .where((s) => isSameDay(s.date, _selectedDay))
                            .toList();
                    final isConfirmed = isConfirmedAsync.value ?? false;

                    return SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeaderRow(),
                            ..._buildGroupedUserRows(
                              context,
                              users,
                              dayRequests,
                              dayShifts,
                              mockService,
                              isConfirmed,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  loading:
                      () => const Center(child: CircularProgressIndicator()),
                  error: (e, s) => Center(child: Text('Error: $e')),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedUserRows(
    BuildContext context,
    List<User> users,
    List<ShiftRequest> requests,
    List<Shift> shifts,
    dynamic mockService,
    bool isConfirmed,
  ) {
    List<Widget> rows = [];
    StaffSection? currentSection;

    for (var user in users) {
      if (user.section != currentSection) {
        currentSection = user.section;
        rows.add(_buildSectionHeader(currentSection));
      }
      rows.add(
        _buildUserRow(
          context,
          user,
          requests,
          shifts,
          mockService,
          isConfirmed,
        ),
      );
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

  Widget _buildUserRow(
    BuildContext context,
    User user,
    List<ShiftRequest> requests,
    List<Shift> shifts,
    dynamic mockService,
    bool isConfirmed,
  ) {
    final userRequest = requests.firstWhere(
      (r) => r.userId == user.id,
      orElse:
          () => ShiftRequest(
            id: '',
            userId: '',
            date: DateTime.now(),
            startTime: const TimeOfDay(hour: 0, minute: 0),
            endTime: const TimeOfDay(hour: 0, minute: 0),
          ),
    );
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

    final hasRequest = userRequest.id.isNotEmpty;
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
          width: 15 * 60.0, // Total width for time slots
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
              // Request Bar (Underlay)
              if (hasRequest)
                Positioned(
                  left: _calculateOffset(userRequest.startTime),
                  width: _calculateWidth(
                    userRequest.startTime,
                    userRequest.endTime,
                  ),
                  top: 10,
                  bottom: 10,
                  child: GestureDetector(
                    onTap:
                        isConfirmed
                            ? null
                            : () async {
                              if (!hasShift) {
                                await mockService.createShift(
                                  user.id,
                                  userRequest.date,
                                  userRequest.startTime,
                                  userRequest.endTime,
                                );
                                ref.invalidate(allShiftsProvider);
                              }
                            },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              // Shift Segments (Overlay)
              if (hasShift)
                ...userShift.segments.map((segment) {
                  return Positioned(
                    left: _calculateOffset(segment.startTime),
                    width: _calculateWidth(segment.startTime, segment.endTime),
                    top: 5,
                    bottom: 5,
                    child: GestureDetector(
                      onTap:
                          isConfirmed
                              ? null
                              : () {
                                _showEditShiftDialog(
                                  context,
                                  userShift,
                                  userRequest,
                                  mockService,
                                );
                              },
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
    return minutes.toDouble(); // 1 minute = 1 pixel width (since 60px = 1 hour)
  }

  double _calculateWidth(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    return (endMinutes - startMinutes).toDouble();
  }

  Future<void> _showEditShiftDialog(
    BuildContext context,
    Shift shift,
    ShiftRequest request,
    dynamic mockService,
  ) async {
    // Clone segments to edit
    List<ShiftSegment> editedSegments = List.from(shift.segments);

    // Helper to sort segments
    void sortSegments() {
      editedSegments.sort((a, b) {
        final aMin = a.startTime.hour * 60 + a.startTime.minute;
        final bMin = b.startTime.hour * 60 + b.startTime.minute;
        return aMin.compareTo(bMin);
      });
    }

    // Generate 30-minute interval options for the request range
    final reqStartMin = request.startTime.hour * 60 + request.startTime.minute;
    final reqEndMin = request.endTime.hour * 60 + request.endTime.minute;

    final List<TimeOfDay> timeOptions = [];
    for (int m = reqStartMin; m <= reqEndMin; m += 30) {
      timeOptions.add(TimeOfDay(hour: m ~/ 60, minute: m % 60));
    }

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('シフト編集 (セグメント)'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('時間帯ごとの設定'),
                      const SizedBox(height: 8),
                      ...editedSegments.asMap().entries.map((entry) {
                        final index = entry.key;
                        final segment = entry.value;
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    // Start Time Dropdown
                                    DropdownButton<TimeOfDay>(
                                      value:
                                          timeOptions.contains(
                                                segment.startTime,
                                              )
                                              ? segment.startTime
                                              : timeOptions.first,
                                      items:
                                          timeOptions
                                              .map(
                                                (t) => DropdownMenuItem(
                                                  value: t,
                                                  child: Text(
                                                    t.format(context),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                      onChanged: (v) {
                                        if (v == null) return;
                                        // Validate: Start < End
                                        final newStartMin =
                                            v.hour * 60 + v.minute;
                                        final endMin =
                                            segment.endTime.hour * 60 +
                                            segment.endTime.minute;
                                        if (newStartMin >= endMin)
                                          return; // Ignore invalid

                                        setState(() {
                                          editedSegments[index] = ShiftSegment(
                                            startTime: v,
                                            endTime: segment.endTime,
                                            color: segment.color,
                                            label: segment.label,
                                            isBreak: segment.isBreak,
                                          );
                                          sortSegments();
                                        });
                                      },
                                    ),
                                    const Text(' - '),
                                    // End Time Dropdown
                                    DropdownButton<TimeOfDay>(
                                      value:
                                          timeOptions.contains(segment.endTime)
                                              ? segment.endTime
                                              : timeOptions.last,
                                      items:
                                          timeOptions
                                              .map(
                                                (t) => DropdownMenuItem(
                                                  value: t,
                                                  child: Text(
                                                    t.format(context),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                      onChanged: (v) {
                                        if (v == null) return;
                                        // Validate: Start < End
                                        final startMin =
                                            segment.startTime.hour * 60 +
                                            segment.startTime.minute;
                                        final newEndMin =
                                            v.hour * 60 + v.minute;
                                        if (startMin >= newEndMin)
                                          return; // Ignore invalid

                                        setState(() {
                                          editedSegments[index] = ShiftSegment(
                                            startTime: segment.startTime,
                                            endTime: v,
                                            color: segment.color,
                                            label: segment.label,
                                            isBreak: segment.isBreak,
                                          );
                                          sortSegments();
                                        });
                                      },
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          editedSegments.removeAt(index);
                                        });
                                      },
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: segment.isBreak,
                                      onChanged: (v) {
                                        setState(() {
                                          editedSegments[index] = ShiftSegment(
                                            startTime: segment.startTime,
                                            endTime: segment.endTime,
                                            color: segment.color,
                                            label: segment.label,
                                            isBreak: v ?? false,
                                          );
                                        });
                                      },
                                    ),
                                    const Text('休憩'),
                                    const SizedBox(width: 8),
                                    if (!segment.isBreak) ...[
                                      Expanded(
                                        child: TextField(
                                          decoration: const InputDecoration(
                                            labelText: 'ラベル',
                                            isDense: true,
                                          ),
                                          controller: TextEditingController(
                                            text: segment.label,
                                          ),
                                          onChanged: (v) {
                                            editedSegments[index] =
                                                ShiftSegment(
                                                  startTime: segment.startTime,
                                                  endTime: segment.endTime,
                                                  color: segment.color,
                                                  label: v,
                                                  isBreak: segment.isBreak,
                                                );
                                          },
                                        ),
                                      ),
                                      _colorPickerButton(segment.color, (c) {
                                        setState(() {
                                          editedSegments[index] = ShiftSegment(
                                            startTime: segment.startTime,
                                            endTime: segment.endTime,
                                            color: c,
                                            label: segment.label,
                                            isBreak: segment.isBreak,
                                          );
                                        });
                                      }),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('時間帯を追加'),
                        onPressed: () async {
                          // Add a new segment (default 1 hour after last segment or start of request)
                          TimeOfDay newStart = request.startTime;
                          if (editedSegments.isNotEmpty) {
                            newStart = editedSegments.last.endTime;
                          }
                          // Ensure within request bounds
                          final reqEndMin =
                              request.endTime.hour * 60 +
                              request.endTime.minute;
                          final startMin = newStart.hour * 60 + newStart.minute;

                          if (startMin >= reqEndMin) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('これ以上追加できません')),
                            );
                            return;
                          }

                          int endMin = startMin + 60;
                          if (endMin > reqEndMin) endMin = reqEndMin;

                          TimeOfDay newEnd = TimeOfDay(
                            hour: endMin ~/ 60,
                            minute: endMin % 60,
                          );

                          setState(() {
                            editedSegments.add(
                              ShiftSegment(
                                startTime: newStart,
                                endTime: newEnd,
                                color: 0xFF2196F3,
                                isBreak: false,
                              ),
                            );
                            sortSegments();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await mockService.deleteShift(shift.id);
                    ref.invalidate(allShiftsProvider);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text(
                    'シフト削除',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('キャンセル'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Validate segments
                    // 1. Must be within request bounds (Checked on add, but double check?)
                    // 2. No overlaps? (For MVP, we trust the user or simple sort)

                    // Update Shift
                    final newShift = Shift(
                      id: shift.id,
                      userId: shift.userId,
                      date: shift.date,
                      startTime:
                          shift
                              .startTime, // Keep original bounds or update based on segments?
                      // Let's keep original bounds as "Shift Bounds" but segments define actual work
                      endTime: shift.endTime,
                      isConfirmed: true,
                      segments: editedSegments,
                    );
                    await mockService.updateShift(newShift);
                    ref.invalidate(allShiftsProvider);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _colorPickerButton(int currentColor, Function(int) onColorSelected) {
    final colors = [
      0xFF2196F3, // Blue
      0xFFF44336, // Red
      0xFF4CAF50, // Green
      0xFFFF9800, // Orange
      0xFF9C27B0, // Purple
      0xFF009688, // Teal
      0xFF795548, // Brown
      0xFFE91E63, // Pink
      0xFF607D8B, // Grey
    ];

    return PopupMenuButton<int>(
      initialValue: currentColor,
      icon: Icon(Icons.circle, color: Color(currentColor)),
      onSelected: onColorSelected,
      itemBuilder: (context) {
        return colors
            .map(
              (c) => PopupMenuItem(
                value: c,
                child: Row(
                  children: [
                    Icon(Icons.circle, color: Color(c)),
                    const SizedBox(width: 8),
                    Text(c == currentColor ? '選択中' : ''),
                  ],
                ),
              ),
            )
            .toList();
      },
    );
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
