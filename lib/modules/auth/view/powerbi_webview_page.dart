import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class PowerBiWebViewPage extends StatefulWidget {
  final String url;
  final String pageTitle;

  const PowerBiWebViewPage({
    super.key,
    required this.url,
    required this.pageTitle,
  });

  @override
  State<PowerBiWebViewPage> createState() => _PowerBiWebViewPageState();
}

class _PowerBiWebViewPageState extends State<PowerBiWebViewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  int _loadingProgress = 0;

  // CSS ciblé UNIQUEMENT sur la sidebar et topbar
  // — sans toucher aux sélecteurs génériques content/main qui cachent les visuels
  static const String _hideUiJs = r'''
(function() {
  try {
    var id = 'pbi-hide-ui';
    if (document.getElementById(id)) return;
    var s = document.createElement('style');
    s.id = id;
    s.textContent = `

      /* ── SIDEBAR GAUCHE — sélecteurs précis Power BI ── */
      .side-nav-container { display: none !important; }
      [data-testid="global-nav"] { display: none !important; }
      [data-testid="side-nav"] { display: none !important; }
      [class*="globalNav__"] { display: none !important; }
      [class*="sideNav__"] { display: none !important; }
      [class*="leftNav__"] { display: none !important; }
      [class*="navPane__"] { display: none !important; }

      /* ── TOPBAR — sélecteurs précis Power BI ── */
      [data-testid="app-bar"] { display: none !important; }
      [data-testid="topBar"] { display: none !important; }
      [class*="topBar__"] { display: none !important; }
      [class*="appBar__"] { display: none !important; }
      .logoContainer { display: none !important; }
      .navBar { display: none !important; }
      .actionBar { display: none !important; }

      /* ── COMPENSER LE VIDE LAISSÉ PAR LA SIDEBAR ── */
      [class*="mainContent__"],
      [class*="reportWrapper__"],
      [class*="reportEmbed__"] {
        margin-left: 0 !important;
        padding-left: 0 !important;
        left: 0 !important;
        width: 100% !important;
      }

      body {
        margin: 0 !important;
        padding: 0 !important;
        overflow-x: hidden !important;
      }
    `;
    document.head.appendChild(s);

    /* Viewport mobile */
    var meta = document.querySelector('meta[name="viewport"]');
    if (!meta) {
      meta = document.createElement('meta');
      meta.name = 'viewport';
      document.head.appendChild(meta);
    }
    meta.setAttribute('content',
      'width=device-width, initial-scale=1.0, maximum-scale=3.0, user-scalable=yes');

    window.dispatchEvent(new Event('resize'));
  } catch(e) {}
})();
''';

  // JS de diagnostic — à lancer UNE FOIS pour trouver
  // les vrais noms de classes de la sidebar dans ta version de Power BI
  static const String _diagJs = r'''
(function() {
  try {
    var nav = document.querySelector('nav, aside, [role="navigation"]');
    if (nav) {
      console.log('PBI-NAV-CLASS: ' + nav.className);
      console.log('PBI-NAV-ID: ' + nav.id);
      console.log('PBI-NAV-TESTID: ' + nav.getAttribute('data-testid'));
      var p = nav.parentElement;
      if (p) console.log('PBI-NAV-PARENT-CLASS: ' + p.className);
    }
    var topbar = document.querySelector('[class*="topBar"], [class*="appBar"], [data-testid="app-bar"]');
    if (topbar) {
      console.log('PBI-TOPBAR-CLASS: ' + topbar.className);
      console.log('PBI-TOPBAR-TESTID: ' + topbar.getAttribute('data-testid'));
    }
  } catch(e) {}
})();
''';

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
        'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) '
        'AppleWebKit/605.1.15 (KHTML, like Gecko) '
        'Version/17.0 Mobile/15E148 Safari/604.1',
      )
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) async {
          if (mounted) {
            setState(() {
              _isLoading = true;
              _hasError = false;
            });
          }
        },
        onProgress: (p) {
          if (mounted) setState(() => _loadingProgress = p);
        },
        onPageFinished: (_) async {
          // Injection 1 — immédiate
          try { await _controller.runJavaScript(_hideUiJs); } catch (_) {}

          // Diagnostic — lit les vrais noms de classes dans le logcat
          try { await _controller.runJavaScript(_diagJs); } catch (_) {}

          // Injection 2 — 1.5s
          await Future.delayed(const Duration(milliseconds: 1500));
          if (!mounted) return;
          try { await _controller.runJavaScript(_hideUiJs); } catch (_) {}

          // Injection 3 — 3s
          await Future.delayed(const Duration(milliseconds: 1500));
          if (!mounted) return;
          try { await _controller.runJavaScript(_hideUiJs); } catch (_) {}

          // Injection 4 — 5s
          await Future.delayed(const Duration(seconds: 2));
          if (!mounted) return;
          try { await _controller.runJavaScript(_hideUiJs); } catch (_) {}

          if (mounted) setState(() => _isLoading = false);
        },
        onWebResourceError: (error) {
          if ((error.isForMainFrame ?? false) && mounted) {
            setState(() {
              _isLoading = false;
              _hasError = true;
            });
          }
        },
        onNavigationRequest: (req) {
          final uri = req.url;
          final allowed = uri.contains('powerbi.com') ||
              uri.contains('microsoft.com') ||
              uri.contains('microsoftonline.com') ||
              uri.contains('live.com') ||
              uri.contains('msauth') ||
              uri.contains('msftauth') ||
              uri.contains('login.');
          return allowed
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
      ));

    if (_controller.platform is AndroidWebViewController) {
      (_controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    _controller.loadRequest(Uri.parse(widget.url));
  }

  @override
  void dispose() {
    _controller.clearCache();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C447C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C447C),
        elevation: 0,
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => Navigator.of(context).pop(),
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF185FA5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.arrow_back_rounded,
                color: Color(0xFFB5D4F4), size: 18),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.pageTitle,
                style: const TextStyle(
                  color: Color(0xFFE6F1FB),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                )),
            const Text('WorkNest Analytics',
                style: TextStyle(color: Color(0xFFB5D4F4), fontSize: 10)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: Color(0xFFB5D4F4), size: 20),
            onPressed: () {
              if (mounted) {
                setState(() {
                  _isLoading = true;
                  _hasError = false;
                });
              }
              _controller.reload();
            },
          ),
          const SizedBox(width: 4),
        ],
        bottom: _isLoading
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(
                  value: _loadingProgress > 0 ? _loadingProgress / 100 : null,
                  backgroundColor: const Color(0xFF185FA5),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFE6F1FB)),
                ),
              )
            : null,
      ),
      body: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: Stack(
          children: [

            WebViewWidget(controller: _controller),

            if (_isLoading && _loadingProgress < 20)
              Container(
                color: const Color(0xFFF0EFE9),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F1FB),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.dashboard_rounded,
                            color: Color(0xFF185FA5), size: 32),
                      ),
                      const SizedBox(height: 16),
                      const CircularProgressIndicator(
                          color: Color(0xFF185FA5), strokeWidth: 2.5),
                      const SizedBox(height: 12),
                      Text(widget.pageTitle,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0C447C),
                          )),
                      const SizedBox(height: 4),
                      const Text('Chargement du dashboard...',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),

            if (_hasError)
              Container(
                color: const Color(0xFFF0EFE9),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCEBEB),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: const Icon(Icons.wifi_off_rounded,
                              size: 40, color: Color(0xFFA32D2D)),
                        ),
                        const SizedBox(height: 16),
                        const Text('Impossible de charger le dashboard',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF0C447C),
                            )),
                        const SizedBox(height: 8),
                        const Text(
                          'Vérifiez votre connexion internet\n'
                          'et que le rapport est bien publié.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey, height: 1.6),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.arrow_back_rounded,
                                  size: 15),
                              label: const Text('Retour'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF185FA5),
                                side: const BorderSide(
                                    color: Color(0xFF185FA5)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () {
                                if (mounted) setState(() => _hasError = false);
                                _controller.reload();
                              },
                              icon: const Icon(Icons.refresh_rounded,
                                  size: 15),
                              label: const Text('Réessayer'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF185FA5),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}