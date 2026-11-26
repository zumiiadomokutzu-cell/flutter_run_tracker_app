// ignore_for_file: sort_child_properties_last

import 'package:flutter/services.dart';
import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class UpdateDeleteRunUi extends StatefulWidget {
  //--------------------------------------------------
  // ส่วนของฝั่งรับข้อมูล (ฝั่งส่งอยู่ที่ onTap ของ ListTile ในหน้า ShowAllRunUi)
  // STF มี 2 Class -> Class แรก (อันนี้) เอาไว้รับค่าที่ส่งมา

  // สร้างตัวแปรรับข้อมูลวิ่งที่ส่งมา (ข้อมูลวิ่ง 1 รายการที่ถูกกด)
  // ใส่ ? เพราะอาจจะไม่ได้ส่งมาก็ได้ (เป็น null)
  Run? runDataShowUD;

  //เอาตัวแปรที่สร้างไว้มารับค่าที่ส่งมา
  // this.runDataShowUD = ค่าที่ส่งมาจะถูกเก็บลงตัวแปรด้านบนให้เลย
  // อยู่ใน { } = ตอนส่งต้องระบุชื่อ เช่น UpdateDeleteRunUi(runDataShowUD: ...)
  // *** ต้องเอา const ออก เพราะตัวแปร runDataShowUD ไม่ใช่ final
  // (ขีดเหลืองที่ชื่อ Class คือคำเตือนเรื่องนี้ ไม่ใช่ Error รันได้ปกติ)
  // ใน Class ที่ 2 (_State) จะเรียกใช้ผ่าน widget.runDataShowUD
  UpdateDeleteRunUi({super.key, this.runDataShowUD});

  //----------------------------------------------------

  @override
  State<UpdateDeleteRunUi> createState() => _UpdateDeleteRunUiState();
}

class _UpdateDeleteRunUiState extends State<UpdateDeleteRunUi> {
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
//----------------------------------------
// initState() คำสั่งข้างในจะทำงานตอนหน้าจอนี้ถูกเปิด
// ทุกครั้งที่เลือกรายการ ListTile = หน้าจอนี้ถูกเปิด
// เลยเอาข้อมูลที่ส่งมาไปใส่ใน TextField ตรงนี้ (ทำผ่าน Controller ที่ผูกกับ TextField ไว้แล้ว)
@override
  void initState() {
    // เอาข้อมูลที่ส่งมากำหนดให้กับ Controller
    // widget. = เรียกใช้ตัวแปรของ Class ด้านบน (runDataShowUD อยู่ใน Class แรก)
    // ! ตัวแรก -> runDataShowUD ไม่เป็น null / ! ตัวที่สอง -> runWhere ไม่เป็น null
    // (ต้องใส่ทั้งคู่ เพราะ .text รับได้แค่ String ห้ามเป็น null)
    runWhereCtrl.text = widget.runDataShowUD!.runWhere!;
    runPersonCtrl.text = widget.runDataShowUD!.runPerson!;
    // runDistance เก็บเป็นตัวเลข (int) แต่ Controller เป็น text เลยต้อง .toString() ก่อน
    runDistanceCtrl.text = widget.runDataShowUD!.runDistance.toString();
    super.initState();
  }

//--------------------------------------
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
          'Run Tracker (แก้ไข/ลบ)',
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
                //----------------ส่วนจัดการการแสดงรูปและเลือกรูป---------------------------
                // ตรวจสอบว่ามีรูปจากการถ่ายหรือเลือกหรือไหม
                // Ternary ซ้อน 2 ชั้น เช็คทีละข้อจากบนลงล่าง:
                //   1. มีรูปใหม่ (ถ่าย/เลือก) ไหม -> มี: แสดงรูปใหม่
                //   2. ไม่มีรูปใหม่ -> รายการนี้มีรูปเดิมบน Supabase ไหม -> มี: แสดงรูปเดิม
                //   3. ไม่มีทั้งคู่ -> แสดง logo
                // ทุกแบบครอบ InkWell ไว้ กดแล้วเปิดกล้องได้หมด
                xFile != null
                // (1) มีรูปใหม่ -> แสดงจาก imageByte (Image.memory)
                ? InkWell(
                  onTap: () {
                    openCameraAndTakePicture();
                  },
                  child: Image.memory(
                      imageByte!,
                      width: MediaQuery.of(context).size.width * 0.45,
                      height: MediaQuery.of(context).size.width * 0.45,
                      fit: BoxFit.cover,
                  ),
                )
                // ไม่มีรูปใหม่ -> เช็คต่อว่ามีรูปเดิมไหม
                : widget.runDataShowUD!.runImageUrl! != ''
                // (2) มีรูปเดิม -> โหลดจาก URL (Image.network)
                ? InkWell(
                  onTap: () {
                    openCameraAndTakePicture();
                  },
                  child: Image.network(
                      widget.runDataShowUD!.runImageUrl!,
                      width: MediaQuery.of(context).size.width * 0.45,
                      height: MediaQuery.of(context).size.width * 0.45,
                      fit: BoxFit.cover,
                  ),
                )
                // (3) ไม่มีรูปเลย -> ใช้ logo ในเครื่อง (Image.asset)
                :InkWell(
                  onTap: () {
                    openCameraAndTakePicture();
                  },
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: MediaQuery.of(context).size.width * 0.45,
                    height: MediaQuery.of(context).size.width * 0.45,
                    fit: BoxFit.cover,
                  ),
                ),

                //----------------------------------------------------------------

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

                //ปุ่มบันทึกแก้ไขข้อมูล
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
                       // ใช้ Method อัพโหลด และ Method update

                       // เริ่มจาก Upload -> เช็ครูป มี 3 กรณี
                       //   กรณี 1: ไม่มีรูปเดิม -> อัพรูปใหม่        = อัพรูปอย่างเดียว
                       //   กรณี 2: มีรูปเดิม -> อัพรูปใหม่           = ลบรูปเดิมก่อน แล้วอัพรูปใหม่
                       //   กรณี 3: ไม่ได้อัพรูปใหม่ (ไม่มีรูป ยังคงไม่มีเหมือนเดิม) = ใช้ค่าเดิม
                       // สร้างตัวแปรเพื่อเก็บรูปกรณีมีการอัพโหลด
                       String? imageUrl = '';
                       // ตรวจสอบว่าถ่ายหรือเลือกไหมคือ xFile มีค่าไม่เท่ากับ null ไหม
                       if(xFile != null){
                        // แปลว่าได้ถ่ายหรือเลือก ก็จะทำการอัพโหลด (กรณี 1 และ 2)
                        // กรณี 2: ก่อนอัพโหลดรูปใหม่ตรวจสอบว่ามีรูปเดิมไหม ต้องลบทิ้งหากมี
                        // (กรณี 1 ไม่มีรูปเดิม จะข้าม if นี้ไปอัพเลย)
                        if(widget.runDataShowUD!.runImageUrl != '') {
                          await SupabaseService().deleteFileFromBucketRun(
                          widget.runDataShowUD!.runImageUrl!.split('/').last,
                        );
                        }
                        // แต่เมื่ออัพโหลดแล้วต้องได้ที่อยู่ไฟล์เพื่อบันทึกลง Table
                        imageUrl = await SupabaseService().uploadFileToBucketRun(xFile!);
                       }
                       else{
                        // กรณี 3: xFile เท่ากับ null แปลว่าเขาไม่ได้แก้ไขรูป
                        // ใช้ค่าเดิม (ไม่มีรูป -> ก็ยังเป็น '' / มีรูปเดิม -> ก็ใช้ URL รูปเดิม)
                        imageUrl = widget.runDataShowUD!.runImageUrl!;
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
                       await SupabaseService().updateDataToTableRun(run, widget.runDataShowUD!.id!);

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
                      'บันทึกแก้ไขข้อมูล',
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

                //ปุ่มลบข้อมูล
                SizedBox(height: MediaQuery.of(context).size.height * 0.021),
                SizedBox(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.054,
                  child: ElevatedButton(
                    onPressed: () async {
                      // ลบข้อมูลออกจาก Table ใน DB บน Supabase
                      // แต่หากข้อมูลนั้น มีไฟล์ใน Bucket ใน Storage บน supabase ต้องลบด้วย
                      // ตรวจสอบว่ามีไฟล์ไหม ถ้ามีก็ลบนะจ๊ะ
                      if(widget.runDataShowUD!.runImageUrl! != '') {
                        //ลบไฟล์ออกจาก Bucket ใน Storage บน supabase
                        await SupabaseService().deleteFileFromBucketRun(
                          widget.runDataShowUD!.runImageUrl!.split('/').last,
                        );

                      }
                      //ลบข้อมูลออกจาก Table ใน DB บน Supabase
                      await SupabaseService().deleteDataFromTableRun(widget.runDataShowUD!.id!);
                      // แสดงข้อความแจ้งด้วย Snackbar
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'ลบข้อมูลเรียบร้อยแล้ว'
                            ),
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 2),
                        ),
                      );

                      // กลับไปหน้าหลัก
                      Navigator.pop(context);
                    },
                    child: Text(
                      'ลบข้อมูล',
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
