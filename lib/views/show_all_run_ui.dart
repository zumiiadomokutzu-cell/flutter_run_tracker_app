import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/supabase_service.dart';
import 'package:flutter_run_tracker_app/views/add_run_ui.dart';
import 'package:flutter_run_tracker_app/views/update_delete_run_ui.dart';
import 'package:material_ui/material_ui.dart';

class ShowAllRunUi extends StatefulWidget {
  const ShowAllRunUi({super.key});

  @override
  State<ShowAllRunUi> createState() => _ShowAllRunUiState();
}

class _ShowAllRunUiState extends State<ShowAllRunUi> {
  //--------------------------------------------------
  // ส่วนของการดึงข้อมูลการวิ่งจาก Supabase มาแสดง
  // ลำดับการทำงาน: เปิดหน้า -> initState() -> fetchAllRuns()
  //              -> ได้ข้อมูล -> setState() -> build ใหม่ -> ListView แสดงข้อมูล

  //สร้างตัวแปรเก็บข้อมูลการวิ่งที่จะไปดึงจาก Supabase
  // เป็น List ของ Run หลายตัว เลยตั้งชื่อ runs
  // ใส่ ? เพราะตอนเปิดหน้าครั้งแรกยังไม่มีข้อมูล (เป็น null ไปก่อน)
  List<Run>? runs;

  // Method ดึงข้อมูลการวิ่งทั้งหมดจาก Supabase
  // ใช้ Future + async เพราะต้องรอข้อมูลจาก Internet
  Future<void> fetchAllRuns() async {
    //ไปดึงข้อมูลที่ Supabase ผ่านทาง SupabaseService() (Method ที่ 3)
    // แล้วรอ (await) ให้ได้ข้อมูลกลับมาก่อน
    final data = await SupabaseService().getAllDataFromTableRun();

    //เอาข้อมูลที่ได้ไปกำหนดให้กับตัวแปร runs ด้านบนที่สร้างไว้ เพื่อเอาไปใช้ที่หน้าจอ
    // ต้องอยู่ใน setState() เพื่อให้หน้าจอ build ใหม่ แล้วแสดงข้อมูล
    // ถ้าไม่ใส่ setState() ข้อมูลเข้าตัวแปรแล้ว แต่หน้าจอจะไม่เปลี่ยน
    setState(() {
      runs = data;
    });
  }

  // initState() คำสั่งข้างในจะทำงานตอนหน้าจอนี้ถูกเปิด (ถูกสร้างขึ้นมาใหม่)
  // เพราะทุกครั้งที่หน้าจอนี้ถูกเปิด ต้องไปดึงข้อมูลมาแสดง
  // *** แต่ถ้าหน้านี้เปิดอยู่แล้ว (เช่น กดย้อนกลับมา) จะไม่ทำงานซ้ำ
  // *** Hot Reload ก็ไม่เรียก initState() ใหม่ ต้อง Hot Restart
  // (เรื่องลำดับ fetchAllRuns() กับ super.initState() ดูหมายเหตุ 2 ท้ายไฟล์)
  @override
  void initState() {
    // เรียกใช้งานคำสั่งที่ดึงข้อมูลจาก Supabase
    fetchAllRuns();
    super.initState();
  }

  //----------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ส่วนของ appBar
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 2, 36, 65),
        title: Text(
          'Run Tracker',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),

      // ส่วนของ floatingActionButton
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          //เมื่อกดจะไปหน้า AddRunUi() แบบย้อนกลับได้
          // ใส่ await = รอจนกว่าจะย้อนกลับมาหน้านี้ ถึงจะทำบรรทัดต่อไป
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddRunUi(),
            ),
          );

          //เรียกใช้งานดึงข้อมูลจาก Supabase มาใหม่
          // ไม่ว่าจะย้อนกลับมาแบบไหน (บันทึกเสร็จ/กดปุ่มย้อนกลับ) ก็ดึงใหม่หมด
          // เพราะตอนย้อนกลับมา หน้านี้เปิดอยู่แล้ว initState() เลยไม่ทำงาน
          // (เขียนแบบ .then() ก็ได้ ดูหมายเหตุ 1 ท้ายไฟล์)
          fetchAllRuns();
        },
        child: Icon(
          Icons.add,
          color: Colors.white,
        ),
        backgroundColor: const Color.fromARGB(255, 2, 36, 65),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      // ส่วนของ body
      body: Center(
        child: Column(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.05,
            ),
            Image.asset('assets/images/logo.png',
                width: MediaQuery.of(context).size.width * 0.35,
                height: MediaQuery.of(context).size.width * 0.35,
                fit: BoxFit.cover),
            Text(
              'วิ่งกันเถอะ',
              style: TextStyle(
                  fontSize: MediaQuery.of(context).size.height * 0.029,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.04,
            ),
            // ส่วนแสดงข้อมูลการวิ่งที่ไปดึงมา
            // Expanded ใช้ให้ ListView กินพื้นที่ที่เหลือทั้งหมดของ Column
            // (ถ้าไม่ใส่จะ Error เพราะ ListView ไม่รู้ว่าตัวเองสูงเท่าไหร่)
            Expanded(
              // ListView.separated คือ ListView ที่มีเส้นคั่นระหว่างแต่ละรายการ
              child: ListView.separated(
                // จำนวนรายการ = จำนวนข้อมูลใน runs
                // ถ้า runs ยังเป็น null (ยังโหลดไม่เสร็จ) ให้เป็น 0 รายการ
                // ?.  -> ถ้า runs เป็น null ไม่ต้องไปเอา length (ไม่ Error) ได้ null แทน
                // ??  -> ถ้าค่าด้านซ้ายเป็น null ให้ใช้ค่าด้านขวา (0) แทน
                itemCount: runs?.length ?? 0,
                // ตัวคั่นระหว่างแต่ละรายการ (เส้นขีด)
                separatorBuilder: (context, index) => Divider(),
                // สร้างหน้าตาของแต่ละรายการ index คือลำดับ (0, 1, 2, ...)
                // มันจะวนสร้างให้เองตามจำนวน itemCount
                itemBuilder: (context, index) {
                  return ListTile(
                    // เมื่อกดที่รายการ จะไปหน้าแก้ไข/ลบ ของรายการนั้น
                    onTap: () async {
                      // เปิดไปหน้าจอ UpdateDeleteRunUi() แบบย้อนกลับได้
                      // เวลาย้อนกลับมาอย่าลืมดึงข้อมูลมาใหม่
                      // ใส่ await = รอจนกว่าจะย้อนกลับมาหน้านี้ ถึงจะทำบรรทัดต่อไป (หลักเดียวกับปุ่ม +)
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          // ฝั่งส่งข้อมูล -> ส่งข้อมูลวิ่งรายการที่กดไปให้หน้าแก้ไข/ลบ
                          // runs มีข้อมูลหลายตัว เลยต้องใส่ [index] จะได้รู้ว่าส่งรายการไหนไป
                          // runDataShowUD: คือชื่อตัวแปรฝั่งรับที่สร้างไว้ในหน้า UpdateDeleteRunUi
                          builder: (context) => UpdateDeleteRunUi(
                            runDataShowUD: runs![index],
                          ),
                        ),
                      );

                      //ไปดึงข้อมูลมาใหม่
                      fetchAllRuns();
                    },
                    tileColor: index % 2 == 0 ? Colors.green[100] : Colors.green[50],
                    // ข้อความบรรทัดบน -> วิ่งที่ไหน
                    // ใส่ ! เพื่อบอกว่า runs ไม่เป็น null แน่นอน (เพราะ itemCount > 0)
                    // runs![index] = ข้อมูลการวิ่งตัวที่ index แล้ว .runWhere เอาคอลัมน์ที่ต้องการ
                    // ${...} = เอาค่าตัวแปรมาใส่ในข้อความ (String)
                    title: Text(
                      'วิ่งที่ไหน: ${runs![index].runWhere}',
                    ),
                    // ข้อความบรรทัดล่าง -> วิ่งไปกี่กม.
                    subtitle: Text(
                      'วิ่งไปเท่าไหร่ ${runs![index].runDistance} กม.',
                    ),
                    // ไอคอนด้านขวาของรายการ
                    trailing: Icon(
                      Icons.info,
                      color: Colors.deepOrange,
                    ),
                    // รูปด้านซ้ายของรายการ
                    // เช็คก่อนว่ามีรูปไหม (ใช้ ? : แบบ if-else ย่อ)
                    // ถ้า runImageUrl เป็น "" (ไม่ได้อัพรูป) -> ใช้รูป logo ในเครื่อง (Image.asset)
                    // ถ้ามีรูป -> ไปโหลดรูปจาก URL บน Supabase (Image.network)
                    leading: runs![index].runImageUrl == ""
                      ? Image.asset(
                        'assets/images/logo.png',
                        width: MediaQuery.of(context).size.width * 0.1,
                        height: MediaQuery.of(context).size.width * 0.1,
                        fit: BoxFit.cover,
                      )
                      :Image.network(
                        // ใส่ ! เพราะเช็คแล้วว่ามีรูป (ไม่เป็น null)
                        runs![index].runImageUrl!,
                        width: MediaQuery.of(context).size.width * 0.1,
                        height: MediaQuery.of(context).size.width * 0.1,
                        fit: BoxFit.cover,
                      ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//====================================================
// หมายเหตุ (เอาไว้อ่านสอบ)
//
// 1. await กับ .then() ได้ผลเหมือนกัน = รอให้งานเสร็จก่อนแล้วค่อยทำต่อ
//    แบบ await (อาจารย์ใช้) อ่านจากบนลงล่าง ง่ายกว่า แต่ต้องใส่ async ที่ onPressed
//      onPressed: () async {
//        await Navigator.push(...);
//        fetchAllRuns();
//      },
//    แบบ .then() ไม่ต้องใส่ async แต่ต้องซ้อนวงเล็บเพิ่ม (รกกว่า)
//    value คือค่าที่หน้า AddRunUi() ส่งกลับมาตอน pop (ไม่ได้ใช้)
//      onPressed: () {
//        Navigator.push(...).then((value) {
//          fetchAllRuns();
//        });
//      },
//
// 2. ลำดับใน initState()
//    อาจารย์เรียก fetchAllRuns() ก่อน แล้วค่อย super.initState() -> ใช้ได้
//    แต่ Flutter แนะนำให้ super.initState() เป็นบรรทัดแรก
//    (ให้คลาสแม่ State เตรียมตัวให้เสร็จก่อน แล้วค่อยทำของเรา)
//      void initState() {
//        super.initState();
//        fetchAllRuns();
//      }
//    ที่แบบอาจารย์ไม่ Error เพราะ fetchAllRuns() เป็น async
//    กว่าข้อมูลจะกลับมาเรียก setState() ตัว super.initState() ก็ทำเสร็จไปแล้ว
//====================================================
