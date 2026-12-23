abstract class Routes {
  Routes._();
  static const welcome = _Paths.welcome;
  static const login = _Paths.login;
  static const signup = _Paths.signup;
  static const workspaceSetup = _Paths.workspaceSetup;
  static const mainScreen = _Paths.mainScreen;
  static const forgotPin = _Paths.forgotPin;
  static const crops = _Paths.crops;
}

abstract class _Paths {
  _Paths._();
  static const welcome = '/welcome';
  static const login = '/login';
  static const signup = '/signup';
  static const workspaceSetup = '/workspace-setup';
  static const mainScreen = '/main-screen';
  static const forgotPin = '/forgot-pin';
  static const crops = '/crops';
}
