import '/components/app_navigation_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'class_schedule_list_widget.dart' show ClassScheduleListWidget;
import 'package:flutter/material.dart';

class ClassScheduleListModel extends FlutterFlowModel<ClassScheduleListWidget> {
  ///  State fields for stateful widgets in this page.

  // Model for AppNavigation.
  late AppNavigationModel appNavigationModel;

  @override
  void initState(BuildContext context) {
    appNavigationModel = createModel(context, () => AppNavigationModel());
  }

  @override
  void dispose() {
    appNavigationModel.dispose();
  }
}
