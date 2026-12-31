import '../models/antenatal_models.dart';
import 'pregnancy_calculator.dart';

/// WHO & maternal-health-aligned default antenatal schedule, tests, and guides.
abstract final class DefaultAntenatalData {
  static PregnancyProfile defaultProfile() {
    // Default sample: 18 weeks pregnant so all states (completed, due, upcoming) show nicely.
    final sampleLmp =
        PregnancyCalculator.dateOnly(DateTime.now()).subtract(const Duration(days: 128));
    return PregnancyProfile(
      motherName: 'Expectant Mom',
      lmpDate: sampleLmp,
      accountEmail: '',
      motherPhone: '',
      husbandName: '',
      husbandPhone: '',
      doctorName: '',
      clinicName: '',
      emergencyContact: '',
      bloodGroup: 'O+',
      onboardingCompleted: false,
    );
  }

  static List<AntenatalVisit> defaultVisits() => const [
        AntenatalVisit(
          id: 'v1',
          title: 'Booking & Registration Visit',
          subtitle: 'Confirm pregnancy, LMP & medical history',
          weekDue: 8,
          trimester: 1,
          purpose:
              'Establish baseline weight, blood pressure, EDD calculation, folic acid advice, and order initial blood/urine panel.',
          isCompleted: true,
          notes: 'BP 116/74, started folic acid 5mg.',
        ),
        AntenatalVisit(
          id: 'v2',
          title: '12-Week NT Scan & Review',
          subtitle: 'First-trimester screening & risk review',
          weekDue: 12,
          trimester: 1,
          purpose:
              'Review NT scan, dual marker results, thyroid function, and discuss morning sickness or nutrition.',
          isCompleted: true,
          notes: 'NT scan normal, heartbeat steady.',
        ),
        AntenatalVisit(
          id: 'v3',
          title: 'Early 2nd Trimester Checkup',
          subtitle: 'Iron, calcium & vaccine planning',
          weekDue: 16,
          trimester: 2,
          purpose:
              'Check weight gain, blood pressure, start iron & calcium supplements, and confirm first Td/TT vaccine dose.',
          isCompleted: false,
        ),
        AntenatalVisit(
          id: 'v4',
          title: 'Anomaly Scan Review Visit',
          subtitle: 'Detailed organ development check',
          weekDue: 20,
          trimester: 2,
          purpose:
              'Review TIFFA/anomaly ultrasound, fetal growth, placental position, and discuss second vaccine dose.',
        ),
        AntenatalVisit(
          id: 'v5',
          title: 'Mid-Pregnancy Screening Visit',
          subtitle: 'GDM glucose test & BP monitoring',
          weekDue: 26,
          trimester: 2,
          purpose:
              'Review oral glucose tolerance test (OGTT), hemoglobin check, fundal height, and screen for swelling.',
        ),
        AntenatalVisit(
          id: 'v6',
          title: 'Third Trimester Kickoff Visit',
          subtitle: 'Fetal growth & Rh antibody check',
          weekDue: 30,
          trimester: 3,
          purpose:
              'Check fetal presentation, discuss kick counting habits, review repeat hemoglobin and anti-D need if Rh-negative.',
        ),
        AntenatalVisit(
          id: 'v7',
          title: '34-Week Growth & Wellness Visit',
          subtitle: 'Bi-weekly monitoring begins',
          weekDue: 34,
          trimester: 3,
          purpose:
              'Monitor fetal heart rate, amniotic fluid, maternal BP, urine protein, and birth-plan preferences.',
        ),
        AntenatalVisit(
          id: 'v8',
          title: '36-Week Birth Readiness Visit',
          subtitle: 'Baby position & hospital bag prep',
          weekDue: 36,
          trimester: 3,
          purpose:
              'Confirm head-down presentation, discuss delivery mode, emergency contact plan, and review labor warning signs.',
        ),
        AntenatalVisit(
          id: 'v9',
          title: '38-Week Weekly Checkup',
          subtitle: 'Weekly fetal wellbeing & NST',
          weekDue: 38,
          trimester: 3,
          purpose:
              'Weekly BP, weight, urine check, and fetal movement/NST assessment to ensure safe progression.',
        ),
        AntenatalVisit(
          id: 'v10',
          title: '40-Week Full-Term Review',
          subtitle: 'Final EDD check & delivery plan',
          weekDue: 40,
          trimester: 3,
          purpose:
              'Assess readiness for labor and discuss next steps if delivery extends past the estimated due date.',
        ),
      ];

  static List<AntenatalTest> defaultTests() => const [
        AntenatalTest(
          id: 't1',
          title: 'CBC, Blood Group & Rh Typing',
          category: 'Blood',
          weekDue: 8,
          trimester: 1,
          description: 'Screens for anemia, platelet levels, and Rh compatibility.',
          isCompleted: true,
          resultNote: 'Hb 12.1 g/dL, O Positive',
        ),
        AntenatalTest(
          id: 't2',
          title: 'HIV, HBsAg & VDRL Screening',
          category: 'Blood',
          weekDue: 8,
          trimester: 1,
          description: 'Essential maternal infection screening to protect baby.',
          isCompleted: true,
          resultNote: 'All non-reactive',
        ),
        AntenatalTest(
          id: 't3',
          title: 'Thyroid Profile (TSH)',
          category: 'Blood',
          weekDue: 9,
          trimester: 1,
          description: 'Ensures healthy thyroid levels for baby brain development.',
          isCompleted: true,
          resultNote: 'TSH 1.9 mIU/L (Normal)',
        ),
        AntenatalTest(
          id: 't4',
          title: 'Urine Routine & Culture',
          category: 'Urine',
          weekDue: 10,
          trimester: 1,
          description: 'Detects asymptomatic urinary infections, sugar, or protein.',
          isCompleted: true,
          resultNote: 'Clear',
        ),
        AntenatalTest(
          id: 't5',
          title: 'NT Scan (Nuchal Translucency)',
          category: 'Scan',
          weekDue: 12,
          trimester: 1,
          description: 'Ultrasound between 11–13+6 weeks for early chromosomal screening.',
          isCompleted: true,
          resultNote: 'NT 1.3 mm (Low risk)',
        ),
        AntenatalTest(
          id: 't6',
          title: 'Dual Marker Blood Test',
          category: 'Screening',
          weekDue: 12,
          trimester: 1,
          description: 'Paired with NT scan to evaluate trisomy risk accurately.',
          isCompleted: false,
        ),
        AntenatalTest(
          id: 't7',
          title: 'Anomaly Scan (TIFFA)',
          category: 'Scan',
          weekDue: 20,
          trimester: 2,
          description: 'Detailed ultrasound checking baby’s organs, heart, spine, and placenta.',
        ),
        AntenatalTest(
          id: 't8',
          title: 'OGTT / Glucose Test (GDM)',
          category: 'Blood',
          weekDue: 25,
          trimester: 2,
          description: 'Screens for gestational diabetes between 24–28 weeks.',
        ),
        AntenatalTest(
          id: 't9',
          title: 'Repeat Hemoglobin & Urine Protein',
          category: 'Blood',
          weekDue: 28,
          trimester: 3,
          description: 'Re-checks anemia and screens for early preeclampsia signs.',
        ),
        AntenatalTest(
          id: 't10',
          title: 'Growth & Doppler Ultrasound',
          category: 'Scan',
          weekDue: 32,
          trimester: 3,
          description: 'Evaluates baby’s growth curve, fluid volume, and blood flow.',
        ),
        AntenatalTest(
          id: 't11',
          title: 'GBS Swab / Pre-Delivery Panel',
          category: 'Screening',
          weekDue: 36,
          trimester: 3,
          description: 'Optional Group B Strep screening & pre-delivery blood check.',
          isCritical: false,
        ),
        AntenatalTest(
          id: 't12',
          title: 'Non-Stress Test (NST)',
          category: 'Scan',
          weekDue: 38,
          trimester: 3,
          description: 'Monitors baby’s heart rate patterns with fetal movements.',
        ),
      ];

  static List<VaultReminder> defaultReminders(DateTime lmp) => [
        VaultReminder(
          id: 'r1',
          title: 'Daily Iron & Folic Acid',
          body: 'Take after lunch with vitamin C (lemon/orange) for better absorption.',
          dueDate: PregnancyCalculator.dateOnly(DateTime.now()),
          timeLabel: '01:30 PM',
          category: 'Medicine',
        ),
        VaultReminder(
          id: 'r2',
          title: 'Dual Marker Blood Test Pending',
          body: 'Check with your clinic to confirm or close this first-trimester test.',
          dueDate: PregnancyCalculator.dateOnly(DateTime.now()).add(const Duration(days: 1)),
          timeLabel: '09:00 AM',
          category: 'Test',
        ),
        VaultReminder(
          id: 'r3',
          title: 'Anomaly Scan Booking (Week 20)',
          body: 'Reserve your TIFFA ultrasound slot 1–2 weeks in advance.',
          dueDate: PregnancyCalculator.dueDateForWeek(lmp, 19),
          timeLabel: '10:30 AM',
          category: 'Visit',
        ),
        VaultReminder(
          id: 'r4',
          title: 'Evening Walk & Hydration',
          body: '20 minutes gentle walk + 2.5L water goal today.',
          dueDate: PregnancyCalculator.dateOnly(DateTime.now()),
          timeLabel: '05:30 PM',
          category: 'Custom',
        ),
      ];

  static List<VitalLog> defaultVitals(DateTime lmp) => [
        VitalLog(
          id: 'vt1',
          date: PregnancyCalculator.dueDateForWeek(lmp, 8),
          weekNumber: 8,
          weightKg: 58.2,
          systolicBp: 116,
          diastolicBp: 74,
          note: 'First booking checkup',
        ),
        VitalLog(
          id: 'vt2',
          date: PregnancyCalculator.dueDateForWeek(lmp, 12),
          weekNumber: 12,
          weightKg: 59.0,
          systolicBp: 118,
          diastolicBp: 76,
          note: 'Feeling less nauseous',
        ),
        VitalLog(
          id: 'vt3',
          date: PregnancyCalculator.dueDateForWeek(lmp, 16),
          weekNumber: 16,
          weightKg: 60.4,
          systolicBp: 115,
          diastolicBp: 74,
          note: 'Good energy levels',
        ),
      ];

  static const List<DangerSign> dangerSigns = [
    DangerSign(
      title: 'Vaginal Bleeding or Fluid Leak',
      description: 'Any spotting, bleeding, or sudden watery gush before labor.',
      urgency: 'Immediate ER',
    ),
    DangerSign(
      title: 'Severe Headache or Blurred Vision',
      description: 'May indicate dangerously elevated blood pressure (preeclampsia).',
      urgency: 'Urgent Doctor',
    ),
    DangerSign(
      title: 'Reduced Baby Movements',
      description: 'Fewer than 10 kicks in 2 hours during the 3rd trimester.',
      urgency: 'Urgent Doctor',
    ),
    DangerSign(
      title: 'High Fever or Persistent Vomiting',
      description: 'Temperature above 38°C / 100.4°F or inability to keep fluids down.',
      urgency: 'Same-Day Visit',
    ),
    DangerSign(
      title: 'Sudden Face or Hand Swelling',
      description: 'Rapid swelling in face, eyes, or fingers accompanied by pain.',
      urgency: 'Urgent Doctor',
    ),
    DangerSign(
      title: 'Severe Abdominal Pain or Contractions',
      description: 'Sharp cramping or regular painful tightening before 37 weeks.',
      urgency: 'Immediate ER',
    ),
  ];

  static List<SupplementItem> defaultSupplements() => const [
        SupplementItem(
          id: 's1',
          name: 'Folic Acid',
          dosage: '400–500 mcg',
          timeSlot: 'Morning',
          takenToday: true,
        ),
        SupplementItem(
          id: 's2',
          name: 'Iron (Ferrous Sulfate)',
          dosage: '1 tablet after lunch',
          timeSlot: 'Afternoon',
          takenToday: false,
        ),
        SupplementItem(
          id: 's3',
          name: 'Calcium + Vitamin D3',
          dosage: '500 mg (gap 2h from iron)',
          timeSlot: 'Evening',
          takenToday: false,
        ),
        SupplementItem(
          id: 's4',
          name: 'Omega-3 / DHA',
          dosage: '200 mg capsule',
          timeSlot: 'Night',
          takenToday: false,
        ),
      ];

  static List<BagItem> defaultBagItems() => const [
        BagItem(
          id: 'b1',
          title: 'ANC Records, Scan Reports & Blood Group Card',
          category: 'Documents',
          isPacked: true,
        ),
        BagItem(
          id: 'b2',
          title: 'Government ID & Hospital Insurance Card',
          category: 'Documents',
        ),
        BagItem(
          id: 'b3',
          title: 'Emergency Contacts List',
          category: 'Documents',
        ),
        BagItem(
          id: 'b4',
          title: 'Front-Open Cotton Nightgowns (3)',
          category: 'Mother',
        ),
        BagItem(
          id: 'b5',
          title: 'Maternity Pads, Toiletries & Slippers',
          category: 'Mother',
        ),
        BagItem(
          id: 'b6',
          title: 'Phone Charger, Water Bottle & Light Snacks',
          category: 'Mother',
        ),
        BagItem(
          id: 'b7',
          title: 'Soft Cotton Onesies & Cap (4 sets)',
          category: 'Baby',
        ),
        BagItem(
          id: 'b8',
          title: 'Newborn Diapers, Wet Wipes & Rash Cream',
          category: 'Baby',
        ),
        BagItem(
          id: 'b9',
          title: 'Swaddle Blankets & Receiving Towel (2)',
          category: 'Baby',
        ),
      ];
}
