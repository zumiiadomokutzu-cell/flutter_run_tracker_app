// ignore_for_file: sort_child_properties_last
import 'dart:typed_data';
import 'package:flutter_run_tracker_app/services/supabase_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_run_tracker_app/models/run.dart';

class AddRunUi extends StatefulWidget {
  const AddRunUi({super.key});

  @override
  State<AddRunUi> createState() => _AddRunUiState();
}

class _AddRunUiState extends State<AddRunUi> {
  //--------------------------------------------------
  // ส่วนของการเปิดกล้องหรือ Gallery
  Uint8List? imageByte; // เก็บรูปที่จะใช้แสดงบน UI
  XFile? xFile; // เก็บรูปที่จะใช้อัพโหลดไปที่ supabase

  // Method เปิดกล้อง
  Future<void> openCameraAndTakePicture() async {
    //คำสั่งเปิดกล้องเพื่อถ่ายรูป
    final pickImage = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    //เอารูปที่ถ่ายไปกำหนดให้กับตัวแปรด้านบนที่สร้างไว้
    // โดยต้องตรวจสอบก่อนว่า pickImage มีค่าหรือไม่ บางทีคนอาจจะเปิดกล้องแต่ไม่ถ่าย
    if (pickImage != null) {
      final bytes = await pickImage.readAsBytes();
      setState(() {
        imageByte = bytes;
        xFile = pickImage;
      });
    }
  }

  // Method เปิด Gallery
  Future<void> openGalleryAndSelectPicture() async {
    //คำสั่งเปิด Gallery เพื่อเลือกรูป
    final pickImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    //เอารูปที่เลือกไปกำหนดให้กับตัวแปรด้านบนที่สร้างไว้
    // โดยต้องตรวจสอบก่อนว่า pickImage มีค่าหรือไม่ บางทีคนอาจจะเปิดเลือกแต่ไม่เลือก
    if (pickImage != null) {
      final bytes = await pickImage.readAsBytes();
      setState(() {
        imageByte = bytes;
        xFile = pickImage;
      });
    }
  }

  //----------------------------------------------------

  // สร้างตัวคสบคุม TextField

  TextEditingController runWhereCtrl = TextEditingController();
  TextEditingController runPersonCtrl = TextEditingController();
  TextEditingController runDistanceCtrl = TextEditingController();

  
//-------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ส่วนของ appBar
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 2, 36, 65),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
          ),
        ),
        title: Text(
          'Run Tracker (เพิ่ม)',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            top: 50,
            left: 40,
            right: 40,
            bottom: 50,
          ),
          child: Center(
            child: Column(
              children: [
                // ใช้ Ternary Operator -> ________? _____(T)_______:___(F)_______
                xFile == null
                //ไอคอนรูป
                ?InkWell(
                  onTap: () {
                    // เปิดกล้องหรือเปิด Galery
                    openGalleryAndSelectPicture();
                  },
                  child: Icon(
                    Icons.add_a_photo,
                    size: MediaQuery.of(context).size.width * 0.35,
                    color: Colors.grey[300],
                  ),
                )
                :InkWell(
                  onTap: () {
                    // เปิดกล้องหรือเปิด Galery
                    openGalleryAndSelectPicture();
                  },
                  child: Image.memory(
                    imageByte!,
                    width: MediaQuery.of(context).size.width * 0.35,
                    height: MediaQuery.of(context).size.width * 0.35,
                    fit: BoxFit.cover,
                  ),
                ),

                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.055,
                ),

                //วิ่งที่ไหน
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'วิ่งที่ไหน',
                  ),
                ),
                TextField(
                  controller: runWhereCtrl,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    hintText: 'เช่น สวนสาธารณะ, สนามกีฬา หรือ อื่นๆ',
                  ),
                ),

                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.025,
                ),
                //วิ่งกับใคร
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'วิ่งกับใคร',
                  ),
                ),
                TextField(
                  controller: runPersonCtrl,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    hintText: 'เช่น เพื่อน 3 คน, แฟน หรือ อื่นๆ',
                  ),
                ),

                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.025,
                ),
                //ระยะทาง
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ระยะทาง',
                  ),
                ),
                TextField(
                  controller: runDistanceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    hintText: 'เช่น 1, 5, 11 หรืออื่นๆ',
                  ),
                ),

                //ปุ่มบันทึกข้อมูล
                SizedBox(height: MediaQuery.of(context).size.height * 0.042),
                SizedBox(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.054,
                  child: ElevatedButton(
                    onPressed: () async {
                      //Validate UI
                      if(runWhereCtrl.text.isEmpty || runPersonCtrl.text.isEmpty || runDistanceCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('กรุณากรอกข้อมูลให้ครบถ้วน'),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 2),
                            ),
                        );
                        return; //****** อย่าลืมนะ */
                      }


                       // อัพโหลดไฟล์ไป Bucket และบันทึกข้อมูลลง Table 
                       // ใช้ Method อัพโหลด และ Method insert

                       // เริ่มจาก Upload
                       // ตรวจสอบว่าถ่ายหรือเลือกไหมคือ xFile มีค่าไม่เท่ากับ null ไหม
                       // สร้างตัวแปรเพื่อเก็บรูปกรณีมีการอัพโหลด
                       String? imageUrl = '';
                       if(xFile != null){
                        // แปลว่าได้ถ่ายหรือเลือก ก็จะทำการอัพโหลด
                        // แต่เมื่ออัพโหลดแล้วต้องได้ที่อยู่ไฟล์เพื่อบันทึกลง Table
                        imageUrl = await SupabaseService().uploadFileToBucketRun(xFile!);
                       }

                       // อัปโหลดแล้วต่อไปจะบันทึกลง Table
                       // โดยจะต้องแพ็กข้อมูลก่อนผ่าน Constructor ของ Run model
                       Run run = Run(
                        runWhere: runWhereCtrl.text,
                        runPerson: runPersonCtrl.text,
                        runDistance: int.parse(runDistanceCtrl.text),
                        runImageUrl: imageUrl,
                       );

                       //ส่งข้อมูลที่แพ็คไปบันทึกลง Table
                       await SupabaseService().insertDataToTableRun(run);

                       // แจ้งเตือนบันทึกข้อมูลสำเร็จบน Snackbar
                       ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('บันทึกข้อมูลสำเร็จ'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                          ),
                       );

                       // ปิดหน้าเพจ หลังแจ้งข้อความเสร็จกลับไปหน้าหลัก
                       Navigator.pop(context);
                       
                    },
                    child: Text(
                      'บันทึกข้อมูล',
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.035,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 29, 189, 77),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),

                //ปุ่มยกเลิก
                SizedBox(height: MediaQuery.of(context).size.height * 0.021),
                SizedBox(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.054,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: Text(
                      'ยกเลิก',
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.035,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 249, 48, 41),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
