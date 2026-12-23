import 'package:material_ui/material_ui.dart';

String _galleryHeroTag(int index, String asset) => 'gallery-$index-$asset';

class MovieGallery extends StatefulWidget {
  final List<String> assets;

  const MovieGallery({super.key, required this.assets});

  @override
  State<MovieGallery> createState() => _MovieGalleryState();
}

class _MovieGalleryState extends State<MovieGallery> {
  final ScrollController _scrollController = ScrollController();
  bool _canScrollBackward = false;
  bool _canScrollForward = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollState);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollState());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateScrollState)
      ..dispose();
    super.dispose();
  }

  void _updateScrollState() {
    if (!_scrollController.hasClients || !mounted) return;

    final canGoBackward = _scrollController.offset > 0;
    final canGoForward =
        _scrollController.offset < _scrollController.position.maxScrollExtent;
    if (canGoBackward == _canScrollBackward &&
        canGoForward == _canScrollForward) {
      return;
    }

    setState(() {
      _canScrollBackward = canGoBackward;
      _canScrollForward = canGoForward;
    });
  }

  void _scrollBy(double direction) {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final target = (_scrollController.offset + direction * 240)
        .clamp(0.0, position.maxScrollExtent)
        .toDouble();
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.assets.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Galerie photos', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: 126,
          child: Row(
            children: [
              IconButton.filled(
                tooltip: 'Faire défiler vers la gauche',
                onPressed: _canScrollBackward ? () => _scrollBy(-1) : null,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFB3132F),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ListView.separated(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.assets.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) => AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Semantics(
                      button: true,
                      label:
                          'Ouvrir l’image ${index + 1} sur ${widget.assets.length}',
                      child: InkWell(
                        key: ValueKey('movie-gallery-thumbnail-$index'),
                        borderRadius: BorderRadius.circular(9),
                        onTap: () => _showImageViewer(context, index),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Hero(
                                tag: _galleryHeroTag(
                                  index,
                                  widget.assets[index],
                                ),
                                child: Image.asset(
                                  widget.assets[index],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const ColoredBox(
                                      color: Color(0xFF17060A),
                                      child: Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Color(0x99000000),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 9,
                                bottom: 8,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: .72,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: .2,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        '${(index + 1).toString().padLeft(2, '0')}'
                                        ' / ${widget.assets.length.toString().padLeft(2, '0')}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const Positioned(
                                right: 9,
                                bottom: 8,
                                child: IgnorePointer(
                                  child: Icon(
                                    Icons.open_in_full_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                tooltip: 'Faire défiler vers la droite',
                onPressed: _canScrollForward ? () => _scrollBy(1) : null,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFB3132F),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showImageViewer(BuildContext context, int initialIndex) {
    showDialog<void>(
      context: context,
      builder: (context) =>
          _GalleryViewer(assets: widget.assets, initialIndex: initialIndex),
    );
  }
}

class _GalleryViewer extends StatefulWidget {
  final List<String> assets;
  final int initialIndex;

  const _GalleryViewer({required this.assets, required this.initialIndex});

  @override
  State<_GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<_GalleryViewer> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.assets.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) => InteractiveViewer(
                panEnabled: true,
                minScale: 1,
                maxScale: 4,
                boundaryMargin: const EdgeInsets.all(48),
                child: Center(
                  child: Hero(
                    tag: _galleryHeroTag(index, widget.assets[index]),
                    child: Image.asset(
                      widget.assets[index],
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white,
                          size: 48,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (widget.assets.length > 1) ...[
              Positioned(
                left: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton.filled(
                    tooltip: 'Image précédente',
                    onPressed: _currentIndex == 0
                        ? null
                        : () => _goToPage(_currentIndex - 1),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFB3132F),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton.filled(
                    tooltip: 'Image suivante',
                    onPressed: _currentIndex == widget.assets.length - 1
                        ? null
                        : () => _goToPage(_currentIndex + 1),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFB3132F),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: Text(
                        '${_currentIndex + 1} / ${widget.assets.length}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            Positioned(
              top: 16,
              right: 16,
              child: IconButton.filled(
                tooltip: 'Fermer la galerie',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFB3132F),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
