import 'package:flutter/foundation.dart';
import '../../domain/entities/slider_banner.dart';
import '../../domain/usecases/get_sliders_usecase.dart';

class SliderController extends ChangeNotifier {
  final GetSlidersUseCase getSlidersUseCase;

  List<SliderBanner> _sliders = [];
  bool _isLoading = false;
  String? _error;

  List<SliderBanner> get sliders => _sliders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  SliderController({required this.getSlidersUseCase});

  Future<void> loadSliders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _sliders = await getSlidersUseCase();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
