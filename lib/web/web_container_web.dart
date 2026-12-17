
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

const String viewType = 'website-iframe-preview';

bool _registered = false;

Widget createWebContainer(String url) {
  if (!_registered) {
    ui_web.platformViewRegistry.registerViewFactory(
      viewType,
      (int viewId) {
        final iframe = web.HTMLIFrameElement();

        iframe
          ..src = url
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';

        return iframe;
      },
    );

    _registered = true;
  }

  return const HtmlElementView(
    viewType: viewType,
  );
}
