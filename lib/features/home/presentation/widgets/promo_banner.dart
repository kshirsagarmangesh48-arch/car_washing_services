import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/home/domain/entities/slider_banner.dart';
import 'package:car_washing_services/features/home/presentation/controllers/slider_controller.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

class PromoBanner extends StatefulWidget {
  const PromoBanner({super.key});

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  final _controller = PageController();
  final _sliderController = sl<SliderController>();

  @override
  void initState() {
    super.initState();
    _sliderController.loadSliders();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _sliderController,
      builder: (context, _) {
        if (_sliderController.isLoading) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (_sliderController.error != null) {
          return const SizedBox.shrink(); // Automatically hide on error
        }

        final sliders = _sliderController.sliders;

        if (sliders.isEmpty) {
          // Fallback static banner if no sliders
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: _controller,
                itemCount: sliders.length,
                itemBuilder: (context, index) {
                  return _buildBannerItem(sliders[index]);
                },
              ),
            ),
            if (sliders.length > 1) ...[
              const SizedBox(height: 16),
              SmoothPageIndicator(
                controller: _controller,
                count: sliders.length,
                effect: ExpandingDotsEffect(
                  dotHeight: 8,
                  dotWidth: 8,
                  activeDotColor: Colors.black,
                  dotColor: Colors.black.withAlpha(50),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildBannerItem(SliderBanner slider) {
    return GestureDetector(
      onTap: () => _launchUrl(slider.link),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: DecorationImage(
            image: NetworkImage(slider.imageUrl),
            fit: BoxFit.cover,
            onError: (_, __) {}, // Handle image error silently
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withAlpha(204), // 0.8 opacity
                Colors.transparent,
              ],
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                slider.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                slider.subtitle,
                style: TextStyle(
                  color: Colors.white.withAlpha(230), // 0.9 opacity
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
