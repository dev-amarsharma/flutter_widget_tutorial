import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme/glow_theme.dart';
import '../widgets/glow_widgets.dart';

class CodePlaygroundScreen extends StatefulWidget {
  final String? initialHtml;
  final String? initialCss;
  final String? initialJs;

  const CodePlaygroundScreen({
    super.key,
    this.initialHtml,
    this.initialCss,
    this.initialJs,
  });

  @override
  State<CodePlaygroundScreen> createState() =>
      _CodePlaygroundScreenState();
}

class _CodePlaygroundScreenState extends State<CodePlaygroundScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _htmlController;
  late TextEditingController _cssController;
  late TextEditingController _jsController;
  late WebViewController _webViewController;

  static const _defaultHtml = '<h1>Hello, World!</h1>\n'
      '<p>Edit the HTML, CSS, and JavaScript tabs, then tap Run!</p>\n'
      '<button onclick="greet()">Click me</button>';

  static const _defaultCss = 'body {\n'
      '  font-family: sans-serif;\n'
      '  padding: 20px;\n'
      '  background: #f5f5f5;\n'
      '}\n\n'
      'h1 { color: #ff6b35; }\n\n'
      'button {\n'
      '  background: #ff6b35;\n'
      '  color: white;\n'
      '  border: none;\n'
      '  padding: 8px 16px;\n'
      '  border-radius: 4px;\n'
      '  cursor: pointer;\n'
      '}';

  static const _defaultJs = 'function greet() {\n'
      "  alert('Hello from JavaScript!');\n"
      '}\n\n'
      "console.log('Playground ready!');";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _htmlController =
        TextEditingController(text: widget.initialHtml ?? _defaultHtml);
    _cssController =
        TextEditingController(text: widget.initialCss ?? _defaultCss);
    _jsController =
        TextEditingController(text: widget.initialJs ?? _defaultJs);

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white);

    WidgetsBinding.instance.addPostFrameCallback((_) => _runCode());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _htmlController.dispose();
    _cssController.dispose();
    _jsController.dispose();
    super.dispose();
  }

  String _buildHtmlPage() => '''<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
${_cssController.text}
</style>
</head>
<body>
${_htmlController.text}
<script>
${_jsController.text}
</script>
</body>
</html>''';

  void _runCode() {
    HapticFeedback.lightImpact();
    _webViewController.loadHtmlString(_buildHtmlPage());
  }

  @override
  Widget build(BuildContext context) {
    const tabColors = [GlowColors.orange, GlowColors.cyan, GlowColors.gold];

    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: Row(
                  children: [
                    GlowIconButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SANDBOX',
                            style: GlowText.label(size: 10),
                          ),
                          Text(
                            'Code playground',
                            style: GlowText.title(size: 19),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 108,
                      child: GlowButton(
                        label: 'Run',
                        icon: Icons.play_arrow_rounded,
                        height: 44,
                        onPressed: _runCode,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: GlowColors.moss,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: GlowColors.border),
                  ),
                  child: AnimatedBuilder(
                    animation: _tabController,
                    builder: (context, _) => TabBar(
                      controller: _tabController,
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: tabColors[_tabController.index]
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: tabColors[_tabController.index],
                        ),
                      ),
                      labelColor: GlowColors.mist,
                      unselectedLabelColor: GlowColors.mistMuted,
                      labelStyle: GlowText.body(size: 13, weight: FontWeight.w800),
                      tabs: const [
                        Tab(text: 'HTML'),
                        Tab(text: 'CSS'),
                        Tab(text: 'JS'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final editorHeight = constraints.maxHeight * 0.45;
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      child: Column(
                        children: [
                          SizedBox(
                            height: editorHeight,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: GlowColors.deepNight
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: GlowColors.border),
                                ),
                                child: TabBarView(
                                  controller: _tabController,
                                  children: [
                                    _buildEditor(_htmlController),
                                    _buildEditor(_cssController),
                                    _buildEditor(_jsController),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.preview_rounded,
                                size: 16,
                                color: GlowColors.mistMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'PREVIEW',
                                style: GlowText.label(
                                  size: 10,
                                  color: GlowColors.mistMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: WebViewWidget(
                                controller: _webViewController,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditor(TextEditingController controller) {
    return TextField(
      controller: controller,
      maxLines: null,
      expands: true,
      keyboardType: TextInputType.multiline,
      textAlignVertical: TextAlignVertical.top,
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 13,
        height: 1.5,
        color: GlowColors.mist,
      ),
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.all(14),
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    );
  }
}
