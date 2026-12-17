
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../web/web_container.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: buildWebContainer(
        AppConfig.websiteUrl,
      ),
    );
  }
}
