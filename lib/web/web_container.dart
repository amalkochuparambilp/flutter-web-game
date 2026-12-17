import 'package:flutter/widgets.dart';

import 'web_container_stub.dart'
    if (dart.library.io) 'web_container_mobile.dart'
    if (dart.library.js_interop) 'web_container_web.dart'
    as platform;

Widget buildWebContainer(String url) {
  return platform.createWebContainer(url);
}
