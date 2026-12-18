import '/components/auth_header_widget.dart';
import '/components/button_widget.dart';
import '/components/text_field_passwords_widget.dart';
import '/components/text_field_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'sign_up_and_login_real_widget.dart' show SignUpAndLoginRealWidget;
import 'package:flutter/material.dart';

class SignUpAndLoginRealModel
    extends FlutterFlowModel<SignUpAndLoginRealWidget> {
  ///  Local state fields for this page.

  bool isProcessingSnackBar = false;

  ///  State fields for stateful widgets in this page.

  // Model for AuthHeader.
  late AuthHeaderModel authHeaderModel;
  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;
  int get tabBarPreviousIndex =>
      tabBarController != null ? tabBarController!.previousIndex : 0;

  // Model for EmailLogIn.
  late TextFieldModel emailLogInModel;
  // Model for SigninPassword.
  late TextFieldPasswordsModel signinPasswordModel;
  // Model for ButtonForgotPW.
  late ButtonModel buttonForgotPWModel;
  // Model for ButtonSignIn.
  late ButtonModel buttonSignInModel;
  // Model for ButtomSSO.
  late ButtonModel buttomSSOModel;
  // Model for signupFullNameField.
  late TextFieldModel signupFullNameFieldModel;
  // Model for signupEmailField.
  late TextFieldModel signupEmailFieldModel;
  // Model for signupPasswordField.
  late TextFieldPasswordsModel signupPasswordFieldModel;
  // Model for signupConfirmPasswordField.
  late TextFieldPasswordsModel signupConfirmPasswordFieldModel;
  // Model for ButtonCreateAcc.
  late ButtonModel buttonCreateAccModel;
  // Model for ButtonGuest.
  late ButtonModel buttonGuestModel;

  @override
  void initState(BuildContext context) {
    authHeaderModel = createModel(context, () => AuthHeaderModel());
    emailLogInModel = createModel(context, () => TextFieldModel());
    signinPasswordModel = createModel(context, () => TextFieldPasswordsModel());
    buttonForgotPWModel = createModel(context, () => ButtonModel());
    buttonSignInModel = createModel(context, () => ButtonModel());
    buttomSSOModel = createModel(context, () => ButtonModel());
    signupFullNameFieldModel = createModel(context, () => TextFieldModel());
    signupEmailFieldModel = createModel(context, () => TextFieldModel());
    signupPasswordFieldModel =
        createModel(context, () => TextFieldPasswordsModel());
    signupConfirmPasswordFieldModel =
        createModel(context, () => TextFieldPasswordsModel());
    buttonCreateAccModel = createModel(context, () => ButtonModel());
    buttonGuestModel = createModel(context, () => ButtonModel());
  }

  @override
  void dispose() {
    authHeaderModel.dispose();
    tabBarController?.dispose();
    emailLogInModel.dispose();
    signinPasswordModel.dispose();
    buttonForgotPWModel.dispose();
    buttonSignInModel.dispose();
    buttomSSOModel.dispose();
    signupFullNameFieldModel.dispose();
    signupEmailFieldModel.dispose();
    signupPasswordFieldModel.dispose();
    signupConfirmPasswordFieldModel.dispose();
    buttonCreateAccModel.dispose();
    buttonGuestModel.dispose();
  }
}
