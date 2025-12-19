import 'package:flutter/material.dart';

class ShiftSegment {
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int color; // ARGB
  final String? label;
  final bool isBreak;

  const ShiftSegment({
    required this.startTime,
    required this.endTime,
    this.color = 0xFF2196F3, // Colors.blue
    this.label,
    this.isBreak = false,
  });
}

class Shift {
  final String id;
  final String userId;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final bool isConfirmed;
  final int breakTimeMinutes; // Kept for backward compatibility/summary
  final int color; // Kept for backward compatibility/summary
  final String? label; // Kept for backward compatibility/summary
  final List<ShiftSegment> segments;

  const Shift({
    required this.id,
    required this.userId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.isConfirmed = false,
    this.breakTimeMinutes = 0,
    this.color = 0xFF2196F3,
    this.label,
    this.segments = const [],
  });
}
