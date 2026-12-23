import 'package:app/main.dart';
import 'package:app/router.dart';
import 'package:app/viewmodels/auth_viewmodel.dart';
import 'package:app/viewmodels/map_navigation_viewmodel.dart';
import 'package:app/viewmodels/venue_search_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('FoodRoute opens login screen when logged out', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final authVm = AuthViewModel();
    await authVm.initialize();

    final venueSearchVm = VenueSearchViewModel();
    await venueSearchVm.initialize();

    final mapNavVm = MapNavigationViewModel();
    final router = createRouter(authVm);

    await tester.pumpWidget(
      FoodRouteApp(
        authVm: authVm,
        venueSearchVm: venueSearchVm,
        mapNavVm: mapNavVm,
        router: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Giriş Yap'), findsOneWidget);
    expect(find.text('Kaydol'), findsOneWidget);
  });
}
