import 'package:get_it/get_it.dart';
import '../database/sqlite_helper.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/check_session_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/login_with_pin_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/auth/domain/usecases/update_user_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/returns/data/repositories/return_repository_impl.dart';
import '../../features/returns/domain/repositories/return_repository.dart';
import '../../features/returns/domain/usecases/process_return_usecase.dart';
import '../../features/returns/presentation/bloc/return_bloc.dart';
import '../../features/business_profile/data/repositories/business_repository_impl.dart';
import '../../features/business_profile/domain/repositories/business_repository.dart';
import '../../features/business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../features/inventory/data/datasources/inventory_local_datasource.dart';
import '../../features/inventory/data/repositories/inventory_repository_impl.dart';
import '../../features/inventory/domain/repositories/inventory_repository.dart';
import '../../features/inventory/presentation/bloc/inventory_bloc.dart';
import '../../features/pos/presentation/bloc/cart_bloc.dart';
import '../../features/pos/presentation/bloc/sales_bloc.dart';
import '../../features/pos/presentation/bloc/customer_bloc.dart';
import '../../features/pos/data/datasources/pos_local_datasource.dart';
import '../../features/pos/data/repositories/pos_repository_impl.dart';
import '../../features/pos/domain/repositories/pos_repository.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ── Core ────────────────────────────────────────────────────
  sl.registerLazySingleton<SqliteHelper>(() => SqliteHelper.instance);

  // ── Features - Auth ─────────────────────────────────────────
  
  // Data Sources
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => CheckSessionUseCase(sl()));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LoginWithPinUseCase(sl()));
  sl.registerLazySingleton(() => SignupUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserUseCase(sl()));

  // Bloc
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      checkSessionUseCase: sl(),
      loginUseCase: sl(),
      loginWithPinUseCase: sl(),
      signupUseCase: sl(),
      logoutUseCase: sl(),
      updateUserUseCase: sl(),
    ),
  );

  // ── Features - Returns ──────────────────────────────────────
  
  // Repositories
  sl.registerLazySingleton<ReturnRepository>(
    () => ReturnRepositoryImpl(sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => ProcessReturnUseCase(sl()));

  // Bloc
  sl.registerFactory<ReturnBloc>(
    () => ReturnBloc(processReturnUseCase: sl()),
  );

  // ── Features - Business Profile ─────────────────────────────
  
  // Repositories
  sl.registerLazySingleton<BusinessRepository>(
    () => BusinessRepositoryImpl(sl()),
  );

  // Bloc
  sl.registerFactory<BusinessProfileBloc>(
    () => BusinessProfileBloc(repository: sl()),
  );

  // ── Features - Inventory ────────────────────────────────────

  // Data Sources
  sl.registerLazySingleton<InventoryLocalDataSource>(
    () => InventoryLocalDataSourceImpl(sqliteHelper: sl()),
  );

  // Repositories
  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepositoryImpl(localDataSource: sl()),
  );

  // Bloc
  sl.registerFactory<InventoryBloc>(
    () => InventoryBloc(repository: sl<InventoryRepository>()),
  );

  // ── Features - POS ──────────────────────────────────────────
  
  // Data Sources
  sl.registerLazySingleton<POSLocalDataSource>(
    () => POSLocalDataSourceImpl(sqliteHelper: sl()),
  );

  // Repositories
  sl.registerLazySingleton<POSRepository>(
    () => POSRepositoryImpl(localDataSource: sl()),
  );

  // Bloc
  sl.registerFactory<CartBloc>(
    () => CartBloc(posRepository: sl()),
  );
  sl.registerFactory<SalesBloc>(
    () => SalesBloc(repository: sl()),
  );
  sl.registerFactory<CustomerBloc>(
    () => CustomerBloc(posRepository: sl()),
  );
}
