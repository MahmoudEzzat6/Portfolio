import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';

/// Opens a full-screen gallery with the showcase slides of [project].
Future<void> showProjectShowcase(
  BuildContext context, {
  required Project project,
  required PortfolioThemeData theme,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.9),
    builder: (_) => ShowcaseViewer(project: project, theme: theme),
  );
}

class ShowcaseViewer extends StatefulWidget {
  final Project project;
  final PortfolioThemeData theme;

  const ShowcaseViewer({super.key, required this.project, required this.theme});

  @override
  State<ShowcaseViewer> createState() => _ShowcaseViewerState();
}

class _ShowcaseViewerState extends State<ShowcaseViewer> {
  final PageController _controller = PageController();
  int _index = 0;

  int get _count => widget.project.showcaseImages.length;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _count) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _goTo(_index - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _goTo(_index + 1),
      },
      child: Focus(
        autofocus: true,
        child: Dialog.fullscreen(
          backgroundColor: Colors.transparent,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.project.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: t.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: t.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      // Keeps the neighbouring slides loaded.
                      allowImplicitScrolling: true,
                      itemCount: _count,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (context, i) => Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            widget.project.showcaseImages[i],
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.medium,
                            semanticLabel:
                                '${widget.project.title}, slide ${i + 1} of $_count',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Previous',
                        onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
                        color: t.textPrimary,
                        disabledColor: t.textMuted,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${_index + 1} / $_count',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: t.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        tooltip: 'Next',
                        onPressed: _index < _count - 1
                            ? () => _goTo(_index + 1)
                            : null,
                        color: t.textPrimary,
                        disabledColor: t.textMuted,
                        icon: const Icon(Icons.arrow_forward_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
