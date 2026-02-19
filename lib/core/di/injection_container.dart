import 'package:car_washing_services/core/utils/snackbar_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:car_washing_services/core/utils/location_service.dart';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../network/dio_client.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/datasources/firebase_auth_data_source.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/auth/domain/usecases/send_email_verification_usecase.dart';
import '../../features/auth/domain/usecases/send_password_reset_email_usecase.dart';
import '../../features/auth/domain/usecases/check_email_verification_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/history/presentation/controllers/history_controller.dart';
import '../../features/history/domain/usecases/get_service_history_usecase.dart';
import '../../features/history/domain/repositories/service_history_repository.dart';
import '../../features/history/data/repositories/service_history_repository_impl.dart';
import '../../features/history/data/datasources/history_remote_data_source.dart';
import '../../features/cars/presentation/controllers/car_controller.dart';
import '../../features/cars/domain/usecases/add_car_usecase.dart';
import '../../features/cars/domain/usecases/get_user_cars_usecase.dart';
import '../../features/cars/domain/usecases/upload_car_image_usecase.dart';
import '../../features/cars/domain/usecases/get_vehicle_types_usecase.dart';
import '../../features/cars/domain/repositories/car_repository.dart';
import '../../features/cars/data/repositories/car_repository_impl.dart';
import '../../features/cars/data/datasources/car_remote_data_source.dart';
import '../../features/home/data/datasources/slider_remote_data_source.dart';
import '../../features/home/data/repositories/slider_repository_impl.dart';
import '../../features/home/domain/repositories/slider_repository.dart';
import '../../features/home/domain/usecases/get_sliders_usecase.dart';
import '../../features/home/presentation/controllers/slider_controller.dart';
import '../../features/home/presentation/controllers/category_controller.dart';
import '../../features/home/domain/usecases/get_categories_usecase.dart';
import '../../features/home/domain/usecases/get_category_by_id_usecase.dart';
import '../../features/home/domain/repositories/category_repository.dart';
import '../../features/home/data/repositories/category_repository_impl.dart';
import '../../features/home/data/datasources/category_remote_data_source.dart';
import '../../features/services/data/datasources/service_remote_data_source.dart';
import '../../features/services/data/repositories/service_repository_impl.dart';
import '../../features/services/domain/repositories/service_repository.dart';
import '../../features/services/domain/usecases/get_service_by_id_usecase.dart';
import '../../features/services/domain/usecases/get_services_by_category_id_usecase.dart';
import '../../features/services/domain/usecases/get_services_usecase.dart';
import '../../features/services/presentation/controllers/service_controller.dart';
import '../../features/home/presentation/controllers/video_controller.dart';
import '../../features/home/domain/usecases/get_videos_usecase.dart';
import '../../features/home/data/repositories/video_repository_impl.dart';
import '../../features/home/domain/repositories/video_repository.dart';
import '../../features/home/data/datasources/video_remote_data_source.dart';
import '../../features/address/presentation/controllers/address_controller.dart';
import '../../features/address/domain/usecases/add_address.dart';
import '../../features/address/domain/usecases/update_address.dart';
import '../../features/address/domain/usecases/delete_address.dart';
import '../../features/address/domain/usecases/get_user_addresses.dart';
import '../../features/address/domain/repositories/address_repository.dart';
import '../../features/address/data/repositories/address_repository_impl.dart';
import '../../features/address/data/datasources/address_remote_data_source.dart';
import '../../features/enquiries/presentation/controllers/enquiry_controller.dart';
import '../../features/enquiries/domain/usecases/create_enquiry_usecase.dart';
import '../../features/enquiries/domain/usecases/get_user_enquiries_usecase.dart';
import '../../features/enquiries/domain/repositories/enquiry_repository.dart';
import '../../features/enquiries/data/repositories/enquiry_repository_impl.dart';

import '../../features/shops/presentation/controllers/shop_controller.dart';
import '../../features/shops/domain/usecases/get_shops_usecase.dart';
import '../../features/shops/domain/repositories/shop_repository.dart';
import '../../features/shops/data/repositories/shop_repository_impl.dart';
import '../../features/shops/data/datasources/shop_remote_data_source.dart';

import '../../features/bookings/presentation/controllers/booking_controller.dart';
import '../../features/bookings/domain/usecases/create_booking_usecase.dart';
import '../../features/bookings/domain/usecases/get_user_bookings_usecase.dart';
import '../../features/bookings/domain/usecases/cancel_booking_usecase.dart';
import '../../features/bookings/domain/repositories/booking_repository.dart';
import '../../features/bookings/data/repositories/booking_repository_impl.dart';
import '../../features/bookings/data/datasources/booking_remote_data_source.dart';

import 'package:car_washing_services/core/theme/theme_controller.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Features - Auth
  // Controllers
  sl.registerFactory(
    () => AuthController(
      loginUseCase: sl(),
      signUpUseCase: sl(),
      sendEmailVerificationUseCase: sl(),
      checkEmailVerificationUseCase: sl(),
      sendPasswordResetEmailUseCase: sl(),
      logoutUseCase: sl(),
      getUserCarsUseCase: sl(), // Added
      carController: sl(),
      snackBarService: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => SendEmailVerificationUseCase(sl()));
  sl.registerLazySingleton(() => SendPasswordResetEmailUseCase(sl()));
  sl.registerLazySingleton(() => CheckEmailVerificationUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSourceImpl(firebaseAuth: sl(), firestore: sl()),
  );

  // Features - History
  // Controllers
  sl.registerFactory(() => HistoryController(sl(), sl()));

  // Use cases
  sl.registerLazySingleton(() => GetServiceHistoryUseCase(sl()));

  // Repository
  sl.registerLazySingleton<ServiceHistoryRepository>(
    () => ServiceHistoryRepositoryImpl(sl()),
  );

  // Data sources
  sl.registerLazySingleton<HistoryRemoteDataSource>(
    () => HistoryRemoteDataSourceImpl(sl()),
  );

  // Core
  sl.registerLazySingleton(() => SnackBarService());
  sl.registerLazySingleton(() => LocationService());
  sl.registerLazySingleton(() => DioClient(sl()));
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => ThemeController(sharedPreferences: sl()));

  // External
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Cars
  sl.registerLazySingleton(
    () => CarController(
      addCarUseCase: sl(),
      getUserCarsUseCase: sl(),
      getVehicleTypesUseCase: sl(),
      uploadCarImageUseCase: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton(() => AddCarUseCase(sl()));
  sl.registerLazySingleton(() => GetUserCarsUseCase(sl()));
  sl.registerLazySingleton(() => UploadCarImageUseCase(sl()));
  sl.registerLazySingleton(() => GetVehicleTypesUseCase(sl()));
  sl.registerLazySingleton<CarRepository>(
    () => CarRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CarRemoteDataSource>(
    () => CarRemoteDataSourceImpl(firestore: sl(), storage: sl()),
  );

  // Home - Sliders
  sl.registerFactory(() => SliderController(getSlidersUseCase: sl()));
  sl.registerLazySingleton(() => GetSlidersUseCase(sl()));
  sl.registerLazySingleton<SliderRepository>(
    () => SliderRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<SliderRemoteDataSource>(
    () => SliderRemoteDataSourceImpl(firestore: sl()),
  );

  // Home - Categories
  sl.registerFactory(
    () => CategoryController(
      getCategoriesUseCase: sl(),
      getCategoryByIdUseCase: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetCategoriesUseCase(repository: sl()));
  sl.registerLazySingleton(() => GetCategoryByIdUseCase(sl()));
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSourceImpl(firestore: sl()),
  );

  // Services
  sl.registerLazySingleton(
    () => ServiceController(
      getServiceByIdUseCase: sl(),
      getServicesByCategoryIdUseCase: sl(), // Added
      getServicesUseCase: sl(), // Added
      getUserCarsUseCase: sl(),
      firebaseAuth: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetServiceByIdUseCase(sl()));
  sl.registerLazySingleton(() => GetServicesByCategoryIdUseCase(sl())); // Added
  sl.registerLazySingleton(() => GetServicesUseCase(sl())); // Added
  sl.registerLazySingleton<ServiceRepository>(
    () => ServiceRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ServiceRemoteDataSource>(
    () => ServiceRemoteDataSourceImpl(firestore: sl()),
  );

  // Videos
  sl.registerFactory(() => VideoController(getVideosUseCase: sl()));
  sl.registerLazySingleton(() => GetVideosUseCase(sl()));
  sl.registerLazySingleton<VideoRepository>(
    () => VideoRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<VideoRemoteDataSource>(
    () => VideoRemoteDataSourceImpl(firestore: sl()),
  );

  // Enquiries
  sl.registerFactory(
    () => EnquiryController(
      createEnquiryUseCase: sl(),
      getUserEnquiriesUseCase: sl(),
    ),
  );
  sl.registerLazySingleton(() => CreateEnquiryUseCase(sl()));
  sl.registerLazySingleton(() => GetUserEnquiriesUseCase(sl()));
  sl.registerLazySingleton<EnquiryRepository>(
    () => EnquiryRepositoryImpl(firestore: sl()),
  );

  // Address
  sl.registerFactory(
    () => AddressController(
      addAddressUseCase: sl(),
      updateAddressUseCase: sl(),
      deleteAddressUseCase: sl(),
      getUserAddressesUseCase: sl(),
    ),
  );
  sl.registerLazySingleton(() => AddAddress(sl()));
  sl.registerLazySingleton(() => UpdateAddress(sl()));
  sl.registerLazySingleton(() => DeleteAddress(sl()));
  sl.registerLazySingleton(() => GetUserAddresses(sl()));
  sl.registerLazySingleton<AddressRepository>(
    () => AddressRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AddressRemoteDataSource>(
    () => AddressRemoteDataSourceImpl(firestore: sl()),
  );

  // Shops
  sl.registerFactory(() => ShopController(getShopsUseCase: sl()));
  sl.registerLazySingleton(() => GetShopsUseCase(sl()));
  sl.registerLazySingleton<ShopRepository>(() => ShopRepositoryImpl(sl()));
  sl.registerLazySingleton(() => ShopRemoteDataSource(sl()));

  // Bookings
  sl.registerFactory(
    () => BookingController(
      createBookingUseCase: sl(),
      getUserBookingsUseCase: sl(),
      cancelBookingUseCase: sl(),
    ),
  );
  sl.registerLazySingleton(() => CreateBookingUseCase(sl()));
  sl.registerLazySingleton(() => GetUserBookingsUseCase(sl()));
  sl.registerLazySingleton(() => CancelBookingUseCase(sl()));
  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => BookingRemoteDataSource(sl()));
}
