import '/components/switch_component_widget.dart';
import '/components/text_field_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import 'add_class_schedule_widget.dart' show AddClassScheduleWidget;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AddClassScheduleModel extends FlutterFlowModel<AddClassScheduleWidget> {
  ///  Local state fields for this page.

  bool isProcessingSnackBar = false;

  ///  State fields for stateful widgets in this page.

  // Model for className.
  late TextFieldModel classNameModel;
  // Model for classLocation.
  late TextFieldModel classLocationModel;
  DateTime? datePicked1;
  DateTime? datePicked2;
  // State field(s) for meetingDays widget.
  FormFieldController<List<String>>? meetingDaysValueController;
  List<String>? get meetingDaysValues => meetingDaysValueController?.value;
  set meetingDaysValues(List<String>? val) =>
      meetingDaysValueController?.value = val;
  // Model for Switch.
  late SwitchComponentModel switchModel;

  @override
  void initState(BuildContext context) {
    classNameModel = createModel(context, () => TextFieldModel());
    classLocationModel = createModel(context, () => TextFieldModel());
    switchModel = createModel(context, () => SwitchComponentModel());
  }

  @override
  void dispose() {
    classNameModel.dispose();
    classLocationModel.dispose();
    switchModel.dispose();
  }
}
