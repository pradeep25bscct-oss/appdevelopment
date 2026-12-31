// Core immutable data models for AntenatalVault.

class PregnancyProfile {
  const PregnancyProfile({
    required this.motherName,
    required this.lmpDate,
    this.babyNickname = '',
    this.babyCount = 'Single',
    this.accountEmail = '',
    this.motherPhone = '',
    this.husbandName = '',
    this.husbandPhone = '',
    this.doctorName = '',
    this.clinicName = '',
    this.emergencyContact = '',
    this.bloodGroup = 'O+',
    this.onboardingCompleted = false,
  });

  final String motherName;
  final DateTime lmpDate;
  final String babyNickname;
  final String babyCount; // Single, Twins, Triplets
  final String accountEmail;
  final String motherPhone;
  final String husbandName;
  final String husbandPhone;
  final String doctorName;
  final String clinicName;
  final String emergencyContact;
  final String bloodGroup;
  final bool onboardingCompleted;

  PregnancyProfile copyWith({
    String? motherName,
    DateTime? lmpDate,
    String? babyNickname,
    String? babyCount,
    String? accountEmail,
    String? motherPhone,
    String? husbandName,
    String? husbandPhone,
    String? doctorName,
    String? clinicName,
    String? emergencyContact,
    String? bloodGroup,
    bool? onboardingCompleted,
  }) {
    return PregnancyProfile(
      motherName: motherName ?? this.motherName,
      lmpDate: lmpDate ?? this.lmpDate,
      babyNickname: babyNickname ?? this.babyNickname,
      babyCount: babyCount ?? this.babyCount,
      accountEmail: accountEmail ?? this.accountEmail,
      motherPhone: motherPhone ?? this.motherPhone,
      husbandName: husbandName ?? this.husbandName,
      husbandPhone: husbandPhone ?? this.husbandPhone,
      doctorName: doctorName ?? this.doctorName,
      clinicName: clinicName ?? this.clinicName,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'motherName': motherName,
        'lmpDate': lmpDate.toIso8601String(),
        'babyNickname': babyNickname,
        'babyCount': babyCount,
        'accountEmail': accountEmail,
        'motherPhone': motherPhone,
        'husbandName': husbandName,
        'husbandPhone': husbandPhone,
        'doctorName': doctorName,
        'clinicName': clinicName,
        'emergencyContact': emergencyContact,
        'bloodGroup': bloodGroup,
        'onboardingCompleted': onboardingCompleted,
      };

  factory PregnancyProfile.fromJson(Map<String, dynamic> json) {
    return PregnancyProfile(
      motherName: (json['motherName'] as String?) ?? 'Expectant Mom',
      lmpDate: DateTime.tryParse((json['lmpDate'] as String?) ?? '') ??
          DateTime.now().subtract(const Duration(days: 126)),
      babyNickname: (json['babyNickname'] as String?) ?? '',
      babyCount: (json['babyCount'] as String?) ?? 'Single',
      accountEmail: (json['accountEmail'] as String?) ?? '',
      motherPhone: (json['motherPhone'] as String?) ?? '',
      husbandName: (json['husbandName'] as String?) ?? '',
      husbandPhone: (json['husbandPhone'] as String?) ?? '',
      doctorName: (json['doctorName'] as String?) ?? '',
      clinicName: (json['clinicName'] as String?) ?? '',
      emergencyContact: (json['emergencyContact'] as String?) ?? '',
      bloodGroup: (json['bloodGroup'] as String?) ?? 'O+',
      onboardingCompleted: (json['onboardingCompleted'] as bool?) ?? false,
    );
  }
}

class AntenatalVisit {
  const AntenatalVisit({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.weekDue,
    required this.trimester,
    required this.purpose,
    this.isCompleted = false,
    this.completedDate,
    this.notes = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final int weekDue;
  final int trimester;
  final String purpose;
  final bool isCompleted;
  final DateTime? completedDate;
  final String notes;

  AntenatalVisit copyWith({
    String? id,
    String? title,
    String? subtitle,
    int? weekDue,
    int? trimester,
    String? purpose,
    bool? isCompleted,
    DateTime? completedDate,
    bool clearCompletedDate = false,
    String? notes,
  }) {
    return AntenatalVisit(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      weekDue: weekDue ?? this.weekDue,
      trimester: trimester ?? this.trimester,
      purpose: purpose ?? this.purpose,
      isCompleted: isCompleted ?? this.isCompleted,
      completedDate:
          clearCompletedDate ? null : (completedDate ?? this.completedDate),
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'weekDue': weekDue,
        'trimester': trimester,
        'purpose': purpose,
        'isCompleted': isCompleted,
        'completedDate': completedDate?.toIso8601String(),
        'notes': notes,
      };

  factory AntenatalVisit.fromJson(Map<String, dynamic> json) {
    return AntenatalVisit(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Antenatal Visit',
      subtitle: (json['subtitle'] as String?) ?? '',
      weekDue: (json['weekDue'] as num?)?.toInt() ?? 12,
      trimester: (json['trimester'] as num?)?.toInt() ?? 1,
      purpose: (json['purpose'] as String?) ?? '',
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      completedDate: DateTime.tryParse((json['completedDate'] as String?) ?? ''),
      notes: (json['notes'] as String?) ?? '',
    );
  }
}

class AntenatalTest {
  const AntenatalTest({
    required this.id,
    required this.title,
    required this.category,
    required this.weekDue,
    required this.trimester,
    required this.description,
    this.isCompleted = false,
    this.resultNote = '',
    this.isCritical = true,
  });

  final String id;
  final String title;
  final String category; // Blood, Urine, Scan, Screening
  final int weekDue;
  final int trimester;
  final String description;
  final bool isCompleted;
  final String resultNote;
  final bool isCritical;

  AntenatalTest copyWith({
    String? id,
    String? title,
    String? category,
    int? weekDue,
    int? trimester,
    String? description,
    bool? isCompleted,
    String? resultNote,
    bool? isCritical,
  }) {
    return AntenatalTest(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      weekDue: weekDue ?? this.weekDue,
      trimester: trimester ?? this.trimester,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      resultNote: resultNote ?? this.resultNote,
      isCritical: isCritical ?? this.isCritical,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'weekDue': weekDue,
        'trimester': trimester,
        'description': description,
        'isCompleted': isCompleted,
        'resultNote': resultNote,
        'isCritical': isCritical,
      };

  factory AntenatalTest.fromJson(Map<String, dynamic> json) {
    return AntenatalTest(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Antenatal Test',
      category: (json['category'] as String?) ?? 'Blood',
      weekDue: (json['weekDue'] as num?)?.toInt() ?? 12,
      trimester: (json['trimester'] as num?)?.toInt() ?? 1,
      description: (json['description'] as String?) ?? '',
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      resultNote: (json['resultNote'] as String?) ?? '',
      isCritical: (json['isCritical'] as bool?) ?? true,
    );
  }
}

class VaultReminder {
  const VaultReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.dueDate,
    this.timeLabel = '09:00 AM',
    this.category = 'Visit', // Visit, Test, Medicine, Custom
    this.isEnabled = true,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime dueDate;
  final String timeLabel;
  final String category;
  final bool isEnabled;
  final bool isDone;

  VaultReminder copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? dueDate,
    String? timeLabel,
    String? category,
    bool? isEnabled,
    bool? isDone,
  }) {
    return VaultReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      dueDate: dueDate ?? this.dueDate,
      timeLabel: timeLabel ?? this.timeLabel,
      category: category ?? this.category,
      isEnabled: isEnabled ?? this.isEnabled,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'dueDate': dueDate.toIso8601String(),
        'timeLabel': timeLabel,
        'category': category,
        'isEnabled': isEnabled,
        'isDone': isDone,
      };

  factory VaultReminder.fromJson(Map<String, dynamic> json) {
    return VaultReminder(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Reminder',
      body: (json['body'] as String?) ?? '',
      dueDate: DateTime.tryParse((json['dueDate'] as String?) ?? '') ??
          DateTime.now(),
      timeLabel: (json['timeLabel'] as String?) ?? '09:00 AM',
      category: (json['category'] as String?) ?? 'Custom',
      isEnabled: (json['isEnabled'] as bool?) ?? true,
      isDone: (json['isDone'] as bool?) ?? false,
    );
  }
}

class VitalLog {
  const VitalLog({
    required this.id,
    required this.date,
    required this.weekNumber,
    required this.weightKg,
    required this.systolicBp,
    required this.diastolicBp,
    this.note = '',
  });

  final String id;
  final DateTime date;
  final int weekNumber;
  final double weightKg;
  final int systolicBp;
  final int diastolicBp;
  final String note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'weekNumber': weekNumber,
        'weightKg': weightKg,
        'systolicBp': systolicBp,
        'diastolicBp': diastolicBp,
        'note': note,
      };

  factory VitalLog.fromJson(Map<String, dynamic> json) {
    return VitalLog(
      id: (json['id'] as String?) ?? '',
      date: DateTime.tryParse((json['date'] as String?) ?? '') ?? DateTime.now(),
      weekNumber: (json['weekNumber'] as num?)?.toInt() ?? 1,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 60.0,
      systolicBp: (json['systolicBp'] as num?)?.toInt() ?? 118,
      diastolicBp: (json['diastolicBp'] as num?)?.toInt() ?? 76,
      note: (json['note'] as String?) ?? '',
    );
  }
}

class BabyMilestone {
  const BabyMilestone({
    required this.week,
    required this.sizeLabel,
    required this.lengthCm,
    required this.tip,
  });

  final int week;
  final String sizeLabel;
  final String lengthCm;
  final String tip;
}

class DangerSign {
  const DangerSign({
    required this.title,
    required this.description,
    required this.urgency,
  });

  final String title;
  final String description;
  final String urgency;
}

class SupplementItem {
  const SupplementItem({
    required this.id,
    required this.name,
    required this.dosage,
    required this.timeSlot,
    this.takenToday = false,
  });

  final String id;
  final String name;
  final String dosage;
  final String timeSlot; // Morning, Afternoon, Evening, Night
  final bool takenToday;

  SupplementItem copyWith({
    String? id,
    String? name,
    String? dosage,
    String? timeSlot,
    bool? takenToday,
  }) {
    return SupplementItem(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      timeSlot: timeSlot ?? this.timeSlot,
      takenToday: takenToday ?? this.takenToday,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dosage': dosage,
        'timeSlot': timeSlot,
        'takenToday': takenToday,
      };

  factory SupplementItem.fromJson(Map<String, dynamic> json) {
    return SupplementItem(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Supplement',
      dosage: (json['dosage'] as String?) ?? '',
      timeSlot: (json['timeSlot'] as String?) ?? 'Morning',
      takenToday: (json['takenToday'] as bool?) ?? false,
    );
  }
}

class BagItem {
  const BagItem({
    required this.id,
    required this.title,
    required this.category, // Mother, Baby, Documents
    this.isPacked = false,
  });

  final String id;
  final String title;
  final String category;
  final bool isPacked;

  BagItem copyWith({
    String? id,
    String? title,
    String? category,
    bool? isPacked,
  }) {
    return BagItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      isPacked: isPacked ?? this.isPacked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'isPacked': isPacked,
      };

  factory BagItem.fromJson(Map<String, dynamic> json) {
    return BagItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Item',
      category: (json['category'] as String?) ?? 'Mother',
      isPacked: (json['isPacked'] as bool?) ?? false,
    );
  }
}
