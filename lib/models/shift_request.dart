import 'package:flutter/material.dart';

class ShiftRequest {
  final String id;
  final String userId;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;

  const ShiftRequest({
    required this.id,
    required this.userId,
    required this.date,
    required this.startTime,
    required this.endTime,
  });
}
