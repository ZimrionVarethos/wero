import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'icons/solar_icon.dart';

class ContentCarousel extends StatefulWidget {
  const ContentCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.onPageChanged,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final ValueChanged<int>? onPageChanged;

  @override
  State<ContentCarousel> createState() => _ContentCarouselState();
}

class _ContentCarouselState extends State<ContentCarousel> {
  final _controller = PageController(viewportFraction: .94);
  final _heights = <int, double>{};
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ContentCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_page >= widget.itemCount) {
      _page = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) _controller.jumpToPage(0);
      });
    }
  }

  void _move(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text('Sorotan', style: AppTextStyles.sectionTitle)),
          Semantics(
            liveRegion: true,
            label: 'Sorotan ${_page + 1} dari ${widget.itemCount}',
            child: ExcludeSemantics(
              child: Text(
                '${_page + 1}/${widget.itemCount}',
                style: AppTextStyles.caption,
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Sorotan sebelumnya',
            style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
            onPressed: _page == 0 ? null : () => _move(_page - 1),
            icon: Transform.flip(
              flipX: true,
              child: SolarIcon(
                SolarSymbol.chevron,
                size: 18,
                color: _page == 0 ? AppColors.line : AppColors.navy,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sorotan berikutnya',
            style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
            onPressed: _page + 1 == widget.itemCount
                ? null
                : () => _move(_page + 1),
            icon: SolarIcon(
              SolarSymbol.chevron,
              size: 18,
              color: _page + 1 == widget.itemCount
                  ? AppColors.line
                  : AppColors.navy,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      _AnimatedHeight(
        child: SizedBox(
          height: _heights[_page] ?? 360,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: widget.itemCount,
            onPageChanged: (index) {
              setState(() => _page = index);
              widget.onPageChanged?.call(index);
            },
            itemBuilder: (context, index) => OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: 0,
              maxHeight: double.infinity,
              child: _MeasureHeight(
                onHeight: (height) {
                  if (mounted && _heights[index] != height) {
                    setState(() => _heights[index] = height);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, bottom: 6),
                  child: widget.itemBuilder(context, index),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _AnimatedHeight extends StatelessWidget {
  const _AnimatedHeight({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.topCenter,
          child: child,
        );
}

class _MeasureHeight extends SingleChildRenderObjectWidget {
  const _MeasureHeight({required this.onHeight, required super.child});
  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _HeightReporter(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _HeightReporter renderObject,
  ) {
    renderObject.onHeight = onHeight;
  }
}

class _HeightReporter extends RenderProxyBox {
  _HeightReporter(this.onHeight);
  ValueChanged<double> onHeight;
  double? _previous;

  @override
  void performLayout() {
    super.performLayout();
    if (_previous == size.height) return;
    _previous = size.height;
    final height = size.height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(height);
    });
  }
}
