import 'package:flutter_run_tracker_app/views/splash_screen_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

//-----------------------------------------------------
void main() async {
  // ตั้งค่าการเชื่อมต่อกับ Supabase
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://fhifcknxfbqhmmotlzjd.supabase.co',
    publishableKey: 'sb_publishable_DwHCNdVJBXFAgIyMRKY-HA_pqdqaV1S',
  );

  //================================
  runApp(FlutterRunTrackerApp());
}

//-------------------------------------------------------
// คลาสที่เรียกใช้ Widget หลักของแอพ จบข่าว ^l^ นอนได้

class FlutterRunTrackerApp extends StatefulWidget {
  const FlutterRunTrackerApp({super.key});

  @override
  State<FlutterRunTrackerApp> createState() => _FlutterRunTrackerAppState();
}

class _FlutterRunTrackerAppState extends State<FlutterRunTrackerApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreenUi(),
      theme: ThemeData(
        textTheme: Theme.of(context).textTheme.apply(
              fontFamily: GoogleFonts.kanit().fontFamily,
              fontFamilyFallback: GoogleFonts.kanit().fontFamilyFallback,
            ),
      ),
    );
  }
}
