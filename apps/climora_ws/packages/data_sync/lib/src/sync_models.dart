enum SyncScopeKind { clinic, org }

/// وصف جدول قابل للمزامنة. قائمة الأعمدة صريحة (لا select *).
class SyncTable {
  const SyncTable({
    required this.name,
    required this.columns,
    required this.scopeKind,
    required this.scopeColumn,
    this.windowColumn,
  });

  final String name;
  final String columns;
  final SyncScopeKind scopeKind;

  /// عمود التصفية: 'id' لجدول clinics، و'clinic_id' أو 'org_id' للباقي.
  final String scopeColumn;

  /// عمود نافذة زمنية اختيارية (المواعيد: starts_at).
  final String? windowColumn;
}

/// ما يحتاج هذا الجهاز مزامنته: المستشفى والعيادات والجداول.
class SyncJob {
  const SyncJob({
    required this.orgId,
    required this.clinicIds,
    required this.tables,
  });

  final String orgId;
  final List<String> clinicIds;
  final List<SyncTable> tables;
}

class PageRequest {
  const PageRequest({
    required this.table,
    required this.scopeValue,
    required this.after,
    required this.limit,
    this.afterId,
    this.windowFrom,
    this.windowTo,
  });

  final SyncTable table;
  final String scopeValue;

  /// قيمة updated_at بصيغة ISO. في الصفحة الأولى هي المؤشر - دقيقتين،
  /// وفي التالية هي القيمة الخام لآخر صف (لحفظ الميكروثانية على الويب).
  final String after;
  final String? afterId;
  final int limit;
  final DateTime? windowFrom;
  final DateTime? windowTo;
}

class Tombstone {
  const Tombstone({
    required this.tableName,
    required this.recordId,
    required this.deletedAt,
  });
  final String tableName;
  final String recordId;
  final DateTime deletedAt;
}

enum RemoteErrorKind { network, conflict, forbidden, other }

class RemoteException implements Exception {
  const RemoteException(this.kind, this.message, {this.code});
  final RemoteErrorKind kind;
  final String message;
  final String? code;

  @override
  String toString() => 'RemoteException($kind${code == null ? '' : ' $code'}): $message';
}

class SyncReport {
  const SyncReport({
    this.pulled = 0,
    this.pushed = 0,
    this.needsAttention = 0,
    this.networkDown = false,
    this.fullResync = false,
  });

  final int pulled;
  final int pushed;
  final int needsAttention;
  final bool networkDown;
  final bool fullResync;
}
