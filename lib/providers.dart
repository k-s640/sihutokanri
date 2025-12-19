import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/mock_data_service.dart';
import 'models/user.dart';
import 'models/shift_request.dart';
import 'models/shift.dart';

final mockDataServiceProvider = Provider<MockDataService>((ref) {
  return MockDataService();
});

final currentUserProvider = StateProvider<User?>((ref) => null);

// Requests Provider (Simple list for now, could be Stream/Future)
final myRequestsProvider = FutureProvider<List<ShiftRequest>>((ref) async {
  final service = ref.watch(mockDataServiceProvider);
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return service.getRequestsByUser(user.id);
});

final allRequestsProvider = FutureProvider<List<ShiftRequest>>((ref) async {
  final service = ref.watch(mockDataServiceProvider);
  return service.getAllRequests();
});

final allShiftsProvider = FutureProvider<List<Shift>>((ref) async {
  final service = ref.watch(mockDataServiceProvider);
  return service.getShifts();
});

final isScheduleConfirmedProvider = FutureProvider.family<bool, DateTime>((
  ref,
  date,
) async {
  final service = ref.watch(mockDataServiceProvider);
  return service.isScheduleConfirmed(date);
});
