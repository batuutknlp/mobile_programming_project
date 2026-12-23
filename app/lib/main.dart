import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'widgets/iphone_frame.dart';


import 'router.dart';
import 'services/venue_repository.dart';
import 'theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/filter_viewmodel.dart';
import 'viewmodels/map_navigation_viewmodel.dart';
import 'viewmodels/venue_search_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Hive.initFlutter();
    await Hive.openBox<String>(VenueRepository.cacheBoxName);
  } catch (_) {
    // Önbellek açılamazsa uygulama yerel başlangıç verisiyle devam eder.
  }

  final authVm = AuthViewModel();
  await authVm.initialize();

  final venueSearchVm = VenueSearchViewModel();
  await venueSearchVm.initialize();

  final mapNavVm = MapNavigationViewModel();
  await mapNavVm.refreshOrigin();

  final router = createRouter(authVm);

  runApp(
    FoodRouteApp(
      authVm: authVm,
      venueSearchVm: venueSearchVm,
      mapNavVm: mapNavVm,
      router: router,
    ),
  );
}

class FoodRouteApp extends StatelessWidget {
  final AuthViewModel authVm;
  final VenueSearchViewModel venueSearchVm;
  final MapNavigationViewModel mapNavVm;
  final GoRouter router;

  const FoodRouteApp({
    super.key,
    required this.authVm,
    required this.venueSearchVm,
    required this.mapNavVm,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>.value(value: authVm),
        ChangeNotifierProvider<FilterViewModel>(
          create: (_) => FilterViewModel(),
        ),
        ChangeNotifierProvider<VenueSearchViewModel>.value(
          value: venueSearchVm,
        ),
        ChangeNotifierProvider<MapNavigationViewModel>.value(value: mapNavVm),
      ],
            child: MaterialApp.router(
        title: 'FoodRoute',
        debugShowCheckedModeBanner: false,
        theme: FoodRouteTheme.theme,
        routerConfig: router,
        builder: (context, child) => IphoneFrame(
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
