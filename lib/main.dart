import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';
import 'package:inventory_onffline_first/data/datasources/local/product_local_datasource.dart';
import 'package:inventory_onffline_first/data/datasources/local/store_local_datasoure.dart';
import 'package:inventory_onffline_first/data/datasources/local/user_local_datasource.dart';
import 'package:inventory_onffline_first/data/datasources/local/warehouse_local_datasource.dart';
import 'package:inventory_onffline_first/data/datasources/remote/product_remote_datasource.dart';
import 'package:inventory_onffline_first/data/datasources/remote/user_remote_data_source.dart';
import 'package:inventory_onffline_first/data/repositories_impl/product_repository_impl.dart';
import 'package:inventory_onffline_first/data/repositories_impl/user_repository_impl.dart';
import 'package:inventory_onffline_first/data/repositories_impl/warehouse_repository_impl.dart';
import 'package:inventory_onffline_first/data/repositories_impl/store_repository_impl.dart';
import 'package:inventory_onffline_first/domain/usecases/product/create_product.dart';
import 'package:inventory_onffline_first/domain/usecases/product/delete_product.dart';
import 'package:inventory_onffline_first/domain/usecases/product/get_products.dart';
import 'package:inventory_onffline_first/domain/usecases/product/update_product.dart';
import 'package:inventory_onffline_first/domain/usecases/store/create_store.dart';
import 'package:inventory_onffline_first/domain/usecases/user/add_user.dart';
import 'package:inventory_onffline_first/domain/usecases/user/delete_user.dart';
import 'package:inventory_onffline_first/domain/usecases/user/get_current_user.dart';
import 'package:inventory_onffline_first/domain/usecases/user/get_users_.dart';
import 'package:inventory_onffline_first/domain/usecases/user/login_user.dart';
import 'package:inventory_onffline_first/domain/usecases/user/logout_user.dart';
import 'package:inventory_onffline_first/domain/usecases/user/update_user.dart';
import 'package:inventory_onffline_first/domain/usecases/warehouse/create_warehouse.dart';
import 'package:inventory_onffline_first/domain/usecases/warehouse/get_warehouses.dart';
import 'package:inventory_onffline_first/domain/usecases/warehouse/update_warehouse.dart';
import 'package:inventory_onffline_first/domain/usecases/warehouse/delete_warehouse.dart';
import 'package:inventory_onffline_first/domain/usecases/store/get_stores.dart';
import 'package:inventory_onffline_first/domain/usecases/store/update_store.dart';
import 'package:inventory_onffline_first/domain/usecases/store/delete_store.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_event.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';
import 'package:inventory_onffline_first/features/bloc/product/product_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/user/user_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
import 'package:inventory_onffline_first/features/pages/auth/home_page.dart';
import 'package:inventory_onffline_first/features/pages/auth/login_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appDeps = await _initDependencies();
  runApp(DecorInventoryApp(dependencies: appDeps));
}

class AppDependencies {
  final IsarService isarService;
  final UserRepositoryImpl userRepository;
  final WarehouseRepositoryImpl warehouseRepository;
  final StoreRepositoryImpl storeRepository;
  final ProductRepositoryImpl productRepository;

  AppDependencies({
    required this.isarService,
    required this.userRepository,
    required this.warehouseRepository,
    required this.storeRepository,
    required this.productRepository,
  });
}

Future<AppDependencies> _initDependencies() async {
  // 🔹 Supabase
  await Supabase.initialize(
    url: 'https://clvkinmyaswvqljogsqa.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNsdmtpbm15YXN3dnFsam9nc3FhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA2MjkzNTAsImV4cCI6MjA3NjIwNTM1MH0.J0UaJY2kZK6fJ2FaB_HHwZpH0stzZFPMM5yn2IfgRGk',
  );

  // 🔹 Isar
  final isarService = await IsarService.getInstance();

  // 🔹 Usuarios
  final userLocalDS = UserLocalDataSource(isarService);
  final userRemoteDS = UserRemoteDataSource(Supabase.instance.client);
  final userRepository = UserRepositoryImpl(
    localDataSource: userLocalDS,
    remoteDataSource: userRemoteDS,
  );

  final seedUserExists = await userLocalDS.userExists('admin@local.com');
  if (!seedUserExists) {
    await userLocalDS.addUserSeed(
      email: 'admin@local.com',
      password: 'admin123',
      username: 'Usuario Semilla',
      role: 'admin',
    );
  }

  // 🔹 Almacenes
  final warehouseLocalDS = WarehouseLocalDataSource(isarService);
  final warehouseRepository = WarehouseRepositoryImpl(warehouseLocalDS);

  // 🔹 Tiendas
  final storeLocalDS = StoreLocalDataSource(isarService);
  final storeRepository = StoreRepositoryImpl(storeLocalDS);
  // 🔹 Productos
  final productLocalDS = ProductLocalDataSource(isarService);
  final productRemoteDS = ProductRemoteDataSource(Supabase.instance.client);
  final productRepository = ProductRepositoryImpl(
    local: productLocalDS,
    remote: productRemoteDS,
  );

  return AppDependencies(
    isarService: isarService,
    userRepository: userRepository,
    warehouseRepository: warehouseRepository,
    storeRepository: storeRepository,
    productRepository: productRepository,
  );
}

class DecorInventoryApp extends StatelessWidget {
  final AppDependencies dependencies;

  const DecorInventoryApp({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    // Casos de uso usuario
    final loginUser = LoginUser(dependencies.userRepository);
    final logoutUser = LogoutUser(dependencies.userRepository);
    final getCurrentUser = GetCurrentUser(dependencies.userRepository);
    final getUsers = GetUsers(dependencies.userRepository);
    final addUser = AddUser(dependencies.userRepository);
    final deleteUser = DeleteUser(dependencies.userRepository);
    final updateUser = UpdateUser(dependencies.userRepository);

    // Casos de uso almacenes
    final getWarehouses = GetWarehouses(dependencies.warehouseRepository);
    final addWarehouse = AddWarehouse(dependencies.warehouseRepository);
    final updateWarehouse = UpdateWarehouse(dependencies.warehouseRepository);
    final deleteWarehouse = DeleteWarehouse(dependencies.warehouseRepository);

    // Casos de uso tiendas
    final getStores = GetStores(dependencies.storeRepository);
    final addStore = AddStore(dependencies.storeRepository);
    final updateStore = UpdateStore(dependencies.storeRepository);
    final deleteStore = DeleteStore(dependencies.storeRepository);

    // Casos de uso products
    final getProducts = GetProducts(dependencies.productRepository);
    final addProduct = AddProduct(dependencies.productRepository);
    final updateProduct = UpdateProduct(dependencies.productRepository);
    final deleteProduct = DeleteProduct(dependencies.productRepository);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: dependencies.userRepository),
        RepositoryProvider.value(value: dependencies.warehouseRepository),
        RepositoryProvider.value(value: dependencies.storeRepository),
        RepositoryProvider.value(value: dependencies.productRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthBloc(
              loginUser: loginUser,
              logoutUser: logoutUser,
              getCurrentUser: getCurrentUser,
            )..add(AuthCheckRequested()),
          ),
          BlocProvider(
            create: (_) => UserBloc(
              getUsers: getUsers,
              addUser: addUser,
              deleteUser: deleteUser,
              updateUser: updateUser,
            ),
          ),
          BlocProvider(
            create: (_) => WarehouseBloc(
              getWarehouses: getWarehouses,
              addWarehouse: addWarehouse,
              updateWarehouse: updateWarehouse,
              deleteWarehouse: deleteWarehouse,
            )..add(LoadWarehouses()),
          ),
          BlocProvider(
            create: (_) => StoreBloc(
              getStores: getStores,
              addStore: addStore,
              updateStore: updateStore,
              deleteStore: deleteStore,
            )..add(LoadStores()),
          ),
          BlocProvider(
            create: (_) => ProductBloc(
              getProducts: getProducts,
              addProduct: addProduct,
              updateProduct: updateProduct,
              deleteProduct: deleteProduct,
            )..add(LoadProducts()),
          ),
        ],
        child: MaterialApp(
          title: 'Decor Inventory',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
            useMaterial3: true,
          ),
          debugShowCheckedModeBanner: false,
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthLoading) {
                return const SplashScreen();
              } else if (state is AuthAuthenticated) {
                return HomePage(currentUser: state.user);
              } else {
                return const LoginPage();
              }
            },
          ),
        ),
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
