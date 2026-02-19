import 'package:get/get.dart';
import '../../domain/entities/service_history_entity.dart';
import '../../domain/usecases/get_service_history_usecase.dart';
import '../../../auth/data/datasources/firebase_auth_data_source.dart';
import 'package:get_it/get_it.dart';

import 'package:car_washing_services/core/utils/snackbar_service.dart';

class HistoryController extends GetxController {
  final GetServiceHistoryUseCase getServiceHistoryUseCase;
  final SnackBarService snackBarService;

  HistoryController(this.getServiceHistoryUseCase, this.snackBarService);

  final RxList<ServiceHistoryEntity> historyList = <ServiceHistoryEntity>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    isLoading.value = true;
    try {
      final userId = GetIt.I<FirebaseAuthDataSource>().currentUser?.uid;
      if (userId != null) {
        final results = await getServiceHistoryUseCase(userId);
        historyList.assignAll(results);
      }
    } catch (e) {
      snackBarService.showError('Failed to load history');
    } finally {
      isLoading.value = false;
    }
  }
}
