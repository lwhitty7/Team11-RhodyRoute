import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ClassSchedulesRecord extends FirestoreRecord {
  ClassSchedulesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "class_name" field.
  String? _className;
  String get className => _className ?? '';
  bool hasClassName() => _className != null;

  // "location" field.
  String? _location;
  String get location => _location ?? '';
  bool hasLocation() => _location != null;

  // "start_time" field.
  DateTime? _startTime;
  DateTime? get startTime => _startTime;
  bool hasStartTime() => _startTime != null;

  // "end_time" field.
  DateTime? _endTime;
  DateTime? get endTime => _endTime;
  bool hasEndTime() => _endTime != null;

  // "route_optimization" field.
  bool? _routeOptimization;
  bool get routeOptimization => _routeOptimization ?? false;
  bool hasRouteOptimization() => _routeOptimization != null;

  // "meeting_days" field.
  List<String>? _meetingDays;
  List<String> get meetingDays => _meetingDays ?? const [];
  bool hasMeetingDays() => _meetingDays != null;

  // "user" field.
  DocumentReference? _user;
  DocumentReference? get user => _user;
  bool hasUser() => _user != null;

  // "created_at" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  void _initializeFields() {
    _className = snapshotData['class_name'] as String?;
    _location = snapshotData['location'] as String?;
    _startTime = snapshotData['start_time'] as DateTime?;
    _endTime = snapshotData['end_time'] as DateTime?;
    _routeOptimization = snapshotData['route_optimization'] as bool?;
    _meetingDays = getDataList(snapshotData['meeting_days']);
    _user = snapshotData['user'] as DocumentReference?;
    _createdAt = snapshotData['created_at'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('class_schedules');

  static Stream<ClassSchedulesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ClassSchedulesRecord.fromSnapshot(s));

  static Future<ClassSchedulesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ClassSchedulesRecord.fromSnapshot(s));

  static ClassSchedulesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ClassSchedulesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ClassSchedulesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ClassSchedulesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ClassSchedulesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ClassSchedulesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createClassSchedulesRecordData({
  String? className,
  String? location,
  DateTime? startTime,
  DateTime? endTime,
  bool? routeOptimization,
  DocumentReference? user,
  DateTime? createdAt,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'class_name': className,
      'location': location,
      'start_time': startTime,
      'end_time': endTime,
      'route_optimization': routeOptimization,
      'user': user,
      'created_at': createdAt,
    }.withoutNulls,
  );

  return firestoreData;
}

class ClassSchedulesRecordDocumentEquality
    implements Equality<ClassSchedulesRecord> {
  const ClassSchedulesRecordDocumentEquality();

  @override
  bool equals(ClassSchedulesRecord? e1, ClassSchedulesRecord? e2) {
    const listEquality = ListEquality();
    return e1?.className == e2?.className &&
        e1?.location == e2?.location &&
        e1?.startTime == e2?.startTime &&
        e1?.endTime == e2?.endTime &&
        e1?.routeOptimization == e2?.routeOptimization &&
        listEquality.equals(e1?.meetingDays, e2?.meetingDays) &&
        e1?.user == e2?.user &&
        e1?.createdAt == e2?.createdAt;
  }

  @override
  int hash(ClassSchedulesRecord? e) => const ListEquality().hash([
        e?.className,
        e?.location,
        e?.startTime,
        e?.endTime,
        e?.routeOptimization,
        const ListEquality().hash(e?.meetingDays),
        e?.user,
        e?.createdAt
      ]);

  @override
  bool isValidKey(Object? o) => o is ClassSchedulesRecord;
}
