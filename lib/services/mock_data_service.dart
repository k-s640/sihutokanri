import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../models/shift_request.dart';
import '../models/shift.dart';

class MockDataService {
  final _uuid = const Uuid();

  // Mock Users
  final List<User> _users = [
    const User(id: 'u1', name: '店長', role: UserRole.manager),
    const User(
      id: 'u2',
      name: '佐藤 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u3',
      name: '田中 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u4',
      name: '鈴木 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u5',
      name: '高橋 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u6',
      name: '伊藤 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u7',
      name: '渡辺 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u8',
      name: '山本 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u9',
      name: '中村 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u10',
      name: '小林 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u11',
      name: '加藤 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u12',
      name: '吉田 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u13',
      name: '佐々木 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u14',
      name: '山口 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u15',
      name: '松本 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u16',
      name: '井上 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u17',
      name: '木村 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u18',
      name: '林 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u19',
      name: '斎藤 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u20',
      name: '清水 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u21',
      name: '山崎 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u22',
      name: '森 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u23',
      name: '阿部 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u24',
      name: '池田 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u25',
      name: '橋本 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u26',
      name: '山下 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u27',
      name: '石川 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u28',
      name: '近藤 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u29',
      name: '藤田 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u30',
      name: '岡田 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u31',
      name: '後藤 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u32',
      name: '長谷川 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u33',
      name: '村上 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u34',
      name: '近藤 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u35',
      name: '石井 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u36',
      name: '中島 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u37',
      name: '前田 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u38',
      name: '藤井 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u39',
      name: '小川 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
    const User(
      id: 'u40',
      name: '金子 (バイト)',
      role: UserRole.staff,
      section: StaffSection.kitchen,
    ),
    const User(
      id: 'u41',
      name: '和田 (バイト)',
      role: UserRole.staff,
      section: StaffSection.hall,
    ),
    const User(
      id: 'u42',
      name: '中山 (バイト)',
      role: UserRole.staff,
      section: StaffSection.both,
    ),
  ];

  // Mock Requests
  final List<ShiftRequest> _requests = [];

  // Mock Shifts
  final List<Shift> _shifts = [];

  // Confirmed Dates
  final Set<DateTime> _confirmedDates = {};

  User? _currentUser;

  // Auth Methods
  Future<User?> login(String userId) async {
    try {
      final user = _users.firstWhere((u) => u.id == userId);
      _currentUser = user;
      return user;
    } catch (e) {
      return null;
    }
  }

  User? get currentUser => _currentUser;
  List<User> get allUsers => _users;

  // Request Methods
  Future<void> submitRequest(
    DateTime date,
    TimeOfDay start,
    TimeOfDay end,
  ) async {
    if (_currentUser == null) return;
    final request = ShiftRequest(
      id: _uuid.v4(),
      userId: _currentUser!.id,
      date: date,
      startTime: start,
      endTime: end,
    );
    _requests.add(request);
  }

  List<ShiftRequest> getRequestsByUser(String userId) {
    return _requests.where((r) => r.userId == userId).toList();
  }

  List<ShiftRequest> getAllRequests() {
    return _requests;
  }

  // Shift Methods
  Future<void> createShift(
    String userId,
    DateTime date,
    TimeOfDay start,
    TimeOfDay end, {
    int breakTime = 0,
    int color = 0xFF2196F3,
    String? label,
  }) async {
    // Create a default segment for the whole shift
    final segment = ShiftSegment(
      startTime: start,
      endTime: end,
      color: color,
      label: label,
      isBreak: false,
    );

    final shift = Shift(
      id: _uuid.v4(),
      userId: userId,
      date: date,
      startTime: start,
      endTime: end,
      isConfirmed: true,
      breakTimeMinutes: breakTime,
      color: color,
      label: label,
      segments: [segment],
    );
    _shifts.add(shift);
  }

  Future<void> updateShift(Shift shift) async {
    final index = _shifts.indexWhere((s) => s.id == shift.id);
    if (index != -1) {
      _shifts[index] = shift;
    }
  }

  Future<void> deleteShift(String shiftId) async {
    _shifts.removeWhere((s) => s.id == shiftId);
  }

  List<Shift> getShifts() {
    return _shifts;
  }

  // Confirmation Methods
  bool isScheduleConfirmed(DateTime date) {
    // Normalize date to ignore time
    final d = DateTime(date.year, date.month, date.day);
    return _confirmedDates.contains(d);
  }

  Future<void> confirmSchedule(DateTime date) async {
    final d = DateTime(date.year, date.month, date.day);
    _confirmedDates.add(d);
  }
}
