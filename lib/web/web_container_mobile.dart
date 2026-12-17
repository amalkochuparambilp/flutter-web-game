import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

Widget createWebContainer(String url) {
  return MobileWebContainer(url: url);
}

class MobileWebContainer extends StatefulWidget {
  final String url;

  const MobileWebContainer({
    super.key,
    required this.url,
  });

  @override
  State<MobileWebContainer> createState() =>
      _MobileWebContainerState();
}

class _MobileWebContainerState extends State<MobileWebContainer> {
  late final WebViewController controller;

  int progress = 0;
  bool hasError = false;
  bool canGoBack = false;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF050505))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (!mounted) return;

            setState(() {
              progress = value;
            });
          },

          onPageStarted: (url) {
            if (!mounted) return;

            setState(() {
              hasError = false;
              progress = 0;
            });
          },

          onPageFinished: (url) async {
            await _keepNavigationInsideApp();

            final back = await controller.canGoBack();

            if (!mounted) return;

            setState(() {
              progress = 100;
              canGoBack = back;
            });
          },

          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);

            if (uri == null) {
              return NavigationDecision.prevent;
            }

            // Only allow normal web navigation.
            if (uri.scheme == 'https' || uri.scheme == 'http') {
              return NavigationDecision.navigate;
            }

            // Block external apps and unsupported schemes.
            return NavigationDecision.prevent;
          },

          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() {
                hasError = true;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  // Convert target="_blank" links and window.open()
  // into navigation in the current WebView.
  Future<void> _keepNavigationInsideApp() async {
    const script = '''
      (function() {
        function fixLinks() {
          document.querySelectorAll('a[target="_blank"]').forEach(function(a) {
            a.setAttribute('target', '_self');
          });
        }

        fixLinks();

        document.addEventListener('click', function(event) {
          var link = event.target.closest('a[target="_blank"]');

          if (link) {
            link.setAttribute('target', '_self');
          }
        }, true);

        window.open = function(url) {
          if (url) {
            window.location.href = url;
          }
          return window;
        };
      })();
    ''';

    try {
      await controller.runJavaScript(script);
    } catch (_) {
      // Some pages may prevent JavaScript injection.
    }
  }

  Future<void> _refresh() async {
    setState(() {
      hasError = false;
      progress = 0;
    });

    await controller.reload();
  }

  Future<void> _goBack() async {
    if (await controller.canGoBack()) {
      await controller.goBack();

      final back = await controller.canGoBack();

      if (mounted) {
        setState(() {
          canGoBack = back;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !canGoBack,

      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _goBack();
        }
      },

      child: Column(
        children: [
          if (progress < 100 && !hasError)
            LinearProgressIndicator(
              value: progress / 100,
              minHeight: 2,
              backgroundColor: Colors.black,
              color: const Color(0xFF2563EB),
            ),

          Expanded(
            child: Stack(
              children: [
                if (!hasError)
                  WebViewWidget(
                    controller: controller,
                  ),

                if (hasError)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            size: 55,
                            color: Colors.white54,
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'Unable to load website',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Check your internet connection and try again.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white60,
                            ),
                          ),

                          const SizedBox(height: 20),

                          ElevatedButton.icon(
                            onPressed: _refresh,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // In-app navigation controls.
          Container(
            height: 55,
            color: const Color(0xFF101010),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: canGoBack ? _goBack : null,
                  icon: const Icon(Icons.arrow_back),
                ),

                IconButton(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                ),

                IconButton(
                  onPressed: () async {
                    if (await controller.canGoForward()) {
                      await controller.goForward();

                      final back = await controller.canGoBack();

                      if (mounted) {
                        setState(() {
                          canGoBack = back;
                        });
                      }
                    }
                  },
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}