import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_api/amplify_api.dart';
import 'models/ModelProvider.dart'; // adjust path if needed
import 'amplifyconfiguration.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _configureAmplify();
  runApp(const ProviderScope(child: BemaxoApp()));
}

Future<void> _configureAmplify() async {
  try {
    await Amplify.addPlugins([
      AmplifyAuthCognito(),
      AmplifyAPI(
        options: APIPluginOptions(modelProvider: ModelProvider.instance),
      ),
    ]);
    await Amplify.configure(amplifyconfig);
    debugPrint('✅ Amplify configured');
  } on AmplifyAlreadyConfiguredException {
    debugPrint('⚠️ Amplify already configured');
  } catch (e) {
    debugPrint('❌ Amplify error: $e');
  }
}
