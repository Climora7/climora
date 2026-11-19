// AppointmentStatus enum مشترك من حزمة data (shared kernel): قيمه هي قيم Postgres نفسها.
import 'package:data/data.dart' show AppointmentStatus;

class QueueItem {
  const QueueItem({
    required this.id,
    required this.queueNumber,
    required this.patientName,
    required this.scheduledAt,
    required this.typeName,
    required this.status,
    this.checkedInAt,
  });

  final String id;
  final int? queueNumber; // للعرض فقط، وقد يتكرر أو يغيب (القسم 4)
  final String patientName;
  final DateTime scheduledAt;
  final String typeName;
  final AppointmentStatus status;
  final DateTime? checkedInAt;
}
