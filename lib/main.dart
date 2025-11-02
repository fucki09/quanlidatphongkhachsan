import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:quanlidatphongkhachsan/services/destination_service.dart';
import 'package:quanlidatphongkhachsan/services/hotel_service.dart';
import 'package:quanlidatphongkhachsan/global.dart' as g;

// Screens
import 'package:quanlidatphongkhachsan/ui/screens/main_shell.dart';
import 'package:quanlidatphongkhachsan/ui/screens/landing_screen.dart';
import 'package:quanlidatphongkhachsan/ui/screens/login_screen.dart';
import 'package:quanlidatphongkhachsan/ui/screens/details_screen.dart';
import 'package:quanlidatphongkhachsan/ui/screens/search_screen.dart';
import 'package:quanlidatphongkhachsan/ui/screens/search_form.dart';
import 'package:quanlidatphongkhachsan/ui/screens/search_results.dart';
import 'package:quanlidatphongkhachsan/ui/screens/bookings_list.dart';
import 'package:quanlidatphongkhachsan/ui/screens/booking_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Load data từ assets
  final ds = DestinationService();
  try {
    g.destinationsList = await ds.loadFromAssets();
  } catch (_) {
    g.destinationsList = [];
  }

  // Load hotels từ Firestore
  final hs = HotelService();
  try {
    g.hotelsList = await hs.loadHotels();
    print('✅ Đã load ${g.hotelsList.length} khách sạn từ Firestore');
  } catch (_) {
    g.hotelsList = [];
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quản Lý Đặt Phòng',
      locale: const Locale('vi', 'VN'), // Set locale tiếng Việt
      supportedLocales: const [
        Locale('vi', 'VN'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0A64EB)),
        scaffoldBackgroundColor: Colors.grey[50],
        textTheme: GoogleFonts.interTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0A64EB),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF0A64EB),
            side: const BorderSide(color: Color(0xFF0A64EB)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF0A64EB), width: 1.2),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
        ),
      ),

      // Màn đầu tiên: Landing Screen
      initialRoute: '/',
      routes: {
        '/': (context) => const LandingScreen(),
        '/home': (context) => const MainShell(),
        '/main': (context) => const MainShell(),
        '/login': (context) => const LoginScreen(),
        '/details': (context) => const DetailsScreen(),
        '/search': (context) => const SearchScreen(),
        '/search_form': (context) => const SearchFormScreen(),
        '/search_results': (context) => const SearchResultsScreen(),
        '/bookings': (context) => const BookingsListScreen(),
        '/book': (context) => BookingScreen(
          hotelName: 'Demo Hotel',
          placeName: 'Hanoi',
          basePrice: 120.0,
        ),
      },
    );
  }
}
