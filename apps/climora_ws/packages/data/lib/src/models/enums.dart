/// أسماء القيم كما في Postgres enums بالضبط.
enum AppRole {
  orgAdmin('org_admin'),
  doctor('doctor'),
  secretary('secretary');

  const AppRole(this.wire);
  final String wire;

  static AppRole fromWire(String s) => values.firstWhere(
        (r) => r.wire == s,
        orElse: () => throw FormatException('app_role غير معروف: $s'),
      );
}

enum AppointmentStatus {
  booked('booked'),
  confirmed('confirmed'),
  checkedIn('checked_in'),
  inConsultation('in_consultation'),
  completed('completed'),
  cancelled('cancelled'),
  noShow('no_show');

  const AppointmentStatus(this.wire);
  final String wire;

  static AppointmentStatus fromWire(String s) => values.firstWhere(
        (r) => r.wire == s,
        orElse: () => throw FormatException('appointment_status غير معروف: $s'),
      );
}

enum AppointmentSource {
  secretary('secretary'),
  patientApp('patient_app'),
  webLink('web_link'),
  walkIn('walk_in');

  const AppointmentSource(this.wire);
  final String wire;

  static AppointmentSource fromWire(String s) => values.firstWhere(
        (r) => r.wire == s,
        orElse: () => throw FormatException('appointment_source غير معروف: $s'),
      );
}

enum PaymentMethod {
  cash('cash'),
  card('card'),
  wallet('wallet'),
  instapay('instapay'),
  other('other');

  const PaymentMethod(this.wire);
  final String wire;

  static PaymentMethod fromWire(String s) => values.firstWhere(
        (r) => r.wire == s,
        orElse: () => throw FormatException('payment_method غير معروف: $s'),
      );
}

/// SQLSTATE لتعارض الموعد (قيد EXCLUDE): exclusion_violation.
const String kPgExclusionViolation = '23P01';

/// SQLSTATE لنقص الصلاحية عند الكتابة (insufficient_privilege / RLS).
const String kPgInsufficientPrivilege = '42501';
