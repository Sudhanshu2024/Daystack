import 'package:flutter/material.dart';

enum ShiftType { morning, evening, night, custom }

class TimeSlot {
  final String id;
  final String name;
  final Duration relativeOffset;

  const TimeSlot({
    required this.id,
    required this.name,
    required this.relativeOffset,
  });
}

class SlotConfig {
  final ShiftType type;
  final List<TimeSlot> slots;

  const SlotConfig({
    required this.type,
    required this.slots,
  });
}

class ShiftCalculator {
  static SlotConfig getSlotConfig(ShiftType shiftType) {
    switch (shiftType) {
      case ShiftType.morning:
        return const SlotConfig(
          type: ShiftType.morning,
          slots: [
            TimeSlot(id: 'before_shift', name: 'Before shift', relativeOffset: Duration(hours: -1)),
            TimeSlot(id: 'lunch_break', name: 'Lunch break', relativeOffset: Duration(hours: 4)),
            TimeSlot(id: 'after_shift', name: 'After shift', relativeOffset: Duration(hours: 9)),
            TimeSlot(id: 'evening', name: 'Evening', relativeOffset: Duration(hours: 12)),
          ],
        );
      case ShiftType.evening:
        return const SlotConfig(
          type: ShiftType.evening,
          slots: [
            TimeSlot(id: 'before_shift', name: 'Before shift', relativeOffset: Duration(hours: -1)),
            TimeSlot(id: 'mid_shift_break', name: 'Mid-shift break', relativeOffset: Duration(hours: 4)),
            TimeSlot(id: 'after_shift', name: 'After shift', relativeOffset: Duration(hours: 9)),
            TimeSlot(id: 'wind_down', name: 'Wind down', relativeOffset: Duration(hours: 12)),
          ],
        );
      case ShiftType.night:
        return const SlotConfig(
          type: ShiftType.night,
          slots: [
            TimeSlot(id: 'before_shift', name: 'Before shift', relativeOffset: Duration(hours: -1)),
            TimeSlot(id: 'mid_shift', name: 'Mid-shift', relativeOffset: Duration(hours: 4)),
            TimeSlot(id: 'after_shift', name: 'After shift', relativeOffset: Duration(hours: 9)),
            TimeSlot(id: 'pre_sleep', name: 'Pre-sleep', relativeOffset: Duration(hours: 11)),
          ],
        );
      case ShiftType.custom:
        return const SlotConfig(
          type: ShiftType.custom,
          slots: [
            TimeSlot(id: 'morning', name: 'Morning', relativeOffset: Duration(hours: 0)),
            TimeSlot(id: 'afternoon', name: 'Afternoon', relativeOffset: Duration(hours: 4)),
            TimeSlot(id: 'evening', name: 'Evening', relativeOffset: Duration(hours: 8)),
            TimeSlot(id: 'night', name: 'Night', relativeOffset: Duration(hours: 12)),
          ],
        );
    }
  }

  static bool isWorkDay({
    required DateTime date,
    required DateTime patternStartDate,
    required int daysOn,
    required int daysOff,
  }) {
    if (daysOn == 0 && daysOff == 0) return true;
    
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedStart = DateTime(patternStartDate.year, patternStartDate.month, patternStartDate.day);
    
    final int diffInDays = normalizedDate.difference(normalizedStart).inDays;
    final int patternLength = daysOn + daysOff;
    
    int dayInPattern = diffInDays % patternLength;
    if (dayInPattern < 0) dayInPattern += patternLength;
    
    return dayInPattern < daysOn;
  }
}
