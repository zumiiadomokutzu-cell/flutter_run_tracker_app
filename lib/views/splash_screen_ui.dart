import 'package:flutter_run_tracker_app/views/show_all_run_ui.dart';
import 'package:material_ui/material_ui.dart';

class SplashScreenUi extends StatefulWidget {
  const SplashScreenUi({super.key});

  @override
  State<SplashScreenUi> createState() => _SplashScreenUiState();
}

class _SplashScreenUiState extends State<SplashScreenUi> {
  @override
  void initState() {
    // Delay หน้าจอ 3 วิแล้วเปิด ShowAllRunUi แบบย้อนกลับไม่ได้
    Future.delayed(
        // เวลา
        Duration(seconds: 3),
        // ครบเวลาทำอะไร
        () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ShowAllRunUi()),
      );
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 2, 36, 65),
      body: Stack(
        children: [
          // ชั้นแรกรูปโลโก้ ชื่อแอพ progress
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: MediaQuery.of(context).size.width * 0.5,
                  fit: BoxFit.cover,
                ),
                Text(
                  'RUN TRACKER',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: MediaQuery.of(context).size.height * 0.035,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.03),
                CircularProgressIndicator(
                  strokeWidth: 4,
                  color: Colors.white,
                ),
              ],
            ),
          ),

          //ชั้นที่ 2 ข้อความด้านล่าง
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '©️ 2026 RUN TRACKER',
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  'Created by Zumi SAU TEAM',
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.05),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
