import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
// Auth screens
import 'screens/auth/login.dart';
import 'screens/auth/register.dart';
// Profile screens
import 'screens/profile/profile.dart';
// Home & navigation screens
import 'screens/home/home_screen.dart';
import 'screens/home/map_screen.dart';
import 'screens/home/search_screen.dart';
import 'screens/home/place_detail_screen.dart';
import 'screens/home/notifications_screen.dart';
import 'screens/home/cart_screen.dart';
import 'screens/home/deals_screen.dart';
// Tour screens
import 'screens/tour/tours_screen.dart';
import 'screens/tour/all_tours_screen.dart';
import 'screens/tour/tour_detail_screen.dart';
import 'screens/tour/tour_booking_screen.dart';
import 'screens/tour/tour_payment_screen.dart';
// Lodging screens
import 'screens/lodging/lodging_screen.dart';
import 'screens/lodging/lodging_search_screen.dart';
import 'screens/lodging/lodging_results_screen.dart';
import 'screens/lodging/lodging_detail_screen.dart';
import 'screens/lodging/lodging_booking_screen.dart';
// Flight booking screens
import 'screens/flight/booking_confirm_screen.dart';
import 'screens/flight/booking_success_screen.dart';
import 'screens/flight/flight_booking_screen.dart';
import 'screens/flight/flight_search_screen.dart';
import 'screens/flight/date_selection_screen.dart';
import 'screens/flight/flight_list_screen.dart';
import 'screens/flight/seat_selection_screen.dart';
import 'screens/flight/baggage_selection_screen.dart';
import 'screens/flight/passenger_info_screen.dart';
import 'screens/flight/flight_confirm_screen.dart';
import 'screens/flight/payment_confirm_screen.dart';
import 'screens/flight/payment_success_screen.dart';
import 'screens/flight/ticket_screen.dart';
// Services
import 'services/service_locator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Ensure repositories are available as early as possible to avoid
  // LateInitializationError when any screen accesses Services.*.
  // This is safe to call again later inside _initializeApp().
  Services.useMocks();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Travel App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const AuthGate(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/home': (_) => const HomeScreen(),
        '/map': (_) => const MapScreen(),
        '/search': (_) => const SearchScreen(),
        '/place': (_) => const PlaceDetailScreen(),
        '/notifications': (_) => const NotificationsScreen(),
        '/cart': (_) => const CartScreen(),
        '/tours': (_) => const ToursScreen(),
        '/all-tours': (_) => const AllToursScreen(),
        '/tour-detail': (_) => const TourDetailScreen(),
        '/tour-booking': (_) => const TourBookingScreen(),
        '/tour-payment': (_) => const TourPaymentScreen(),
        '/lodging': (_) => const LodgingScreen(),
        '/lodging-search': (_) => const LodgingSearchScreen(),
        '/lodging-results': (_) => const LodgingResultsScreen(),
        '/lodging-detail': (_) => const LodgingDetailScreen(),
        '/lodging-booking': (_) => const LodgingBookingScreen(),
        '/booking-confirm': (_) => const BookingConfirmScreen(),
        '/booking-success': (_) => const BookingSuccessScreen(),
        '/flight-booking': (_) => const FlightBookingScreen(),
        '/flight-search': (_) => const FlightSearchScreen(),
        '/date-selection': (_) => const DateSelectionScreen(),
        '/flight-list': (_) => const FlightListScreen(),
        '/seat-selection': (_) => const SeatSelectionScreen(),
        '/baggage-selection': (_) => const BaggageSelectionScreen(),
        '/passenger-info': (_) => const PassengerInfoScreen(),
        '/flight-confirm': (_) => const FlightConfirmScreen(),
        '/payment-confirm': (_) => const PaymentConfirmScreen(),
        '/payment-success': (_) => const PaymentSuccessScreen(),
        '/ticket': (_) => const TicketScreen(),
        '/deals': (_) => const DealsScreen(),
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Future<void>? _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (e) {
      debugPrint('[ENV] Load failed: $e');
    }

    bool firebaseInitialized = false;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseInitialized = true;
      debugPrint('[Firebase] Initialized successfully');

      // *** SWITCH BETWEEN FIRESTORE AND API ***
      // Uncomment ONE of the following:

      // Option 1: Use REST API (SQL Server backend)
      Services.useApi();
      debugPrint('[Services] Using REST API repositories (SQL Server)');

      // Option 2: Use Firestore (original backend)
      // Services.useFirestore(FirebaseFirestore.instance);
      // debugPrint('[Services] Using Firestore repositories');
    } catch (e) {
      debugPrint('[Firebase] Init failed: $e');
      // Fallback to mocks if Firebase fails
      if (!firebaseInitialized) {
        Services.useMocks();
        debugPrint('[Services] Using Mock repositories as fallback');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initialization,
      builder: (context, snapshot) {
        // Show loading while initializing
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.teal),
                  SizedBox(height: 16),
                  Text('Khởi động...', style: TextStyle(color: Colors.black87)),
                ],
              ),
            ),
          );
        }

        // After init, listen to auth state
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, authSnapshot) {
            if (authSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: CircularProgressIndicator(color: Colors.teal),
                ),
              );
            }
            if (authSnapshot.hasData && authSnapshot.data != null) {
              return const HomeScreen();
            }
            return const LoginScreen();
          },
        );
      },
    );
  }
}
