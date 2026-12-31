import '../models/antenatal_models.dart';

enum ScheduleStatus {
  completed,
  dueNow,
  upcoming,
  overdue,
}

/// Obstetric week/EDD calculator based on Naegele's rule (LMP + 280 days).
abstract final class PregnancyCalculator {
  static const int totalPregnancyDays = 280;

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Estimated Due Date (40 weeks from LMP).
  static DateTime estimatedDueDate(DateTime lmp) {
    return dateOnly(lmp).add(const Duration(days: totalPregnancyDays));
  }

  /// Total gestational days elapsed since LMP.
  static int gestationalDays(DateTime lmp, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final diff = today.difference(dateOnly(lmp)).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Completed weeks (0..42+).
  static int completedWeeks(DateTime lmp, {DateTime? now}) {
    final days = gestationalDays(lmp, now: now);
    return (days ~/ 7).clamp(0, 44);
  }

  /// Remaining days within the current week (0..6).
  static int extraDays(DateTime lmp, {DateTime? now}) {
    final days = gestationalDays(lmp, now: now);
    return days % 7;
  }

  /// Friendly display week (1..42).
  static int currentWeek(DateTime lmp, {DateTime? now}) {
    final cw = completedWeeks(lmp, now: now);
    return (cw == 0 ? 1 : cw).clamp(1, 42);
  }

  /// Days remaining until Estimated Due Date (0 if past due).
  static int daysRemaining(DateTime lmp, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final edd = estimatedDueDate(lmp);
    final diff = edd.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Pregnancy progress between 0.0 and 1.0.
  static double progress(DateTime lmp, {DateTime? now}) {
    final days = gestationalDays(lmp, now: now);
    return (days / totalPregnancyDays).clamp(0.0, 1.0);
  }

  /// Trimester 1 (1–12), 2 (13–27), or 3 (28–40+).
  static int trimesterForWeek(int week) {
    if (week <= 12) return 1;
    if (week <= 27) return 2;
    return 3;
  }

  static String trimesterLabel(int trimester) {
    switch (trimester) {
      case 1:
        return '1st Trimester';
      case 2:
        return '2nd Trimester';
      default:
        return '3rd Trimester';
    }
  }

  /// Calendar date corresponding to the start of [week] from LMP.
  static DateTime dueDateForWeek(DateTime lmp, int week) {
    return dateOnly(lmp).add(Duration(days: (week - 1) * 7));
  }

  /// Estimates LMP if the mother enters her Known Due Date (EDD).
  static DateTime lmpFromDueDate(DateTime edd) {
    return dateOnly(edd).subtract(const Duration(days: totalPregnancyDays));
  }

  /// Determines status of a visit/test relative to the current pregnancy week.
  static ScheduleStatus statusForDueWeek({
    required bool isCompleted,
    required int dueWeek,
    required int currentWeek,
  }) {
    if (isCompleted) return ScheduleStatus.completed;
    if (dueWeek < currentWeek) return ScheduleStatus.overdue;
    if (dueWeek == currentWeek || dueWeek == currentWeek + 1) {
      return ScheduleStatus.dueNow;
    }
    return ScheduleStatus.upcoming;
  }

  static String statusLabel(ScheduleStatus status) {
    switch (status) {
      case ScheduleStatus.completed:
        return 'Done';
      case ScheduleStatus.dueNow:
        return 'Due Soon';
      case ScheduleStatus.upcoming:
        return 'Upcoming';
      case ScheduleStatus.overdue:
        return 'Missed / Due';
    }
  }

  static String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = months[(date.month - 1).clamp(0, 11)];
    final day = date.day.toString().padLeft(2, '0');
    return '$day $m ${date.year}';
  }

  static String formatShortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = months[(date.month - 1).clamp(0, 11)];
    final day = date.day.toString().padLeft(2, '0');
    return '$day $m';
  }

  static String daysAwayLabel(DateTime date, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final target = dateOnly(date);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff > 1) return 'In $diff days';
    if (diff == -1) return 'Yesterday';
    return '${diff.abs()} days ago';
  }

  /// Closest baby size & care tip for any gestational week.
  static BabyMilestone milestoneForWeek(int week) {
    const milestones = <BabyMilestone>[
      BabyMilestone(
        week: 6,
        sizeLabel: 'Sweet Pea',
        lengthCm: '0.6 cm',
        tip: 'Start daily folic acid (400–500 mcg) and stay well hydrated.',
      ),
      BabyMilestone(
        week: 8,
        sizeLabel: 'Raspberry',
        lengthCm: '1.6 cm',
        tip: 'Book your first antenatal visit and baseline blood tests.',
      ),
      BabyMilestone(
        week: 12,
        sizeLabel: 'Plum',
        lengthCm: '5.4 cm',
        tip: 'Schedule your NT scan & first-trimester screening window.',
      ),
      BabyMilestone(
        week: 16,
        sizeLabel: 'Avocado',
        lengthCm: '11.6 cm',
        tip: 'Keep up iron & calcium-rich foods; discuss TT/Td vaccines.',
      ),
      BabyMilestone(
        week: 20,
        sizeLabel: 'Banana',
        lengthCm: '25.6 cm',
        tip: 'Halfway there! Complete your detailed anomaly scan (TIFFA).',
      ),
      BabyMilestone(
        week: 24,
        sizeLabel: 'Corn Cob',
        lengthCm: '30.0 cm',
        tip: 'Plan for your glucose tolerance test (OGTT) around weeks 24–28.',
      ),
      BabyMilestone(
        week: 28,
        sizeLabel: 'Eggplant',
        lengthCm: '37.6 cm',
        tip: 'Third trimester begins — start noticing daily baby movements.',
      ),
      BabyMilestone(
        week: 32,
        sizeLabel: 'Squash',
        lengthCm: '42.4 cm',
        tip: 'Bi-weekly checkups begin. Watch blood pressure & ankle swelling.',
      ),
      BabyMilestone(
        week: 36,
        sizeLabel: 'Papaya',
        lengthCm: '47.4 cm',
        tip: 'Pack your hospital bag and keep your ANC records ready.',
      ),
      BabyMilestone(
        week: 40,
        sizeLabel: 'Watermelon',
        lengthCm: '51.2 cm',
        tip: 'Full term! Review labor signs and emergency contacts with family.',
      ),
    ];

    BabyMilestone best = milestones.first;
    for (final m in milestones) {
      if (week >= m.week) {
        best = m;
      } else {
        break;
      }
    }
    return best;
  }
}
