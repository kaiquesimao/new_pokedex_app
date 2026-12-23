import 'package:pokedex_app/core/support/web_install_banner_policy.dart';

/// Non-web stub returning an unsupported [WebInstallEnvironment].
Future<WebInstallEnvironment> detectWebInstallEnvironment() async {
  return WebInstallEnvironment.unsupported;
}
