// ไฟล์นี้เป็นไฟล์ที่จะทำงานกับ Supabase (DB, Storage.....)
import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  //*** ก่อนจะทำงานใดๆ อย่าลืมสร้าง
  // instance/object/ตัวแทน ของ supabase เพื่อที่จะทำงานใดๆ   */
  final supabase = Supabase.instance.client;

  // 1. Method อัพโหลดรูปไปยัง Bucket: run_bk
  Future<String> uploadFileToBucketRun(XFile xFile) async {
    // คำสั่งเปลี่ยนชื่อไฟล์
    final newFileName =
        '${DateTime.now().millisecondsSinceEpoch}_${xFile.name}';

    // คำสั่งอัพโหลดไฟล์ แต่ทำเป็น Binary File เพราะจะได้ Run บน Chrome ได้
    await supabase.storage.from('run_bk').uploadBinary(
          //ต้องการ 3 Parameters (ชื่อไฟล์ใหม่, ไฟล์ที่แปลงเป็น Binary, File Option)
          newFileName,
          await xFile.readAsBytes(),
          fileOptions: FileOptions(contentType: xFile.mimeType),
        );

    // คำสั่งส่งกลับที่อยู่ไฟล์บน Supabase ของไฟล์ที่อัปโหลดไปเพื่อเอาไปใช้งาน
    return supabase.storage.from('run_bk').getPublicUrl(newFileName);
  }

  //2. Method เพิ่มข้อมูลไปยัง Table:run_tb
  Future<void> insertDataToTableRun(Run run) async {
    await supabase.from('run_tb').insert(run.toJson());
  }

  //3. Method ดึงข้อมูลทั้งหมดจาก Table:run_tb
  Future<List<Run>> getAllDataFromTableRun() async {
    final response = await supabase.from('run_tb').select('*');
    return response.map((e) => Run.fromJson(e)).toList();
  }

  //4. Method ลบรูป ออกจาก Bucket: run_bk
  Future<void> deleteFileFromBucketRun(String fileName) async {
    await supabase.storage.from('run_bk').remove([fileName]);
  }

  //5. Method แก้ไขข้อมูลใน Table:run_tb
  Future<void> updateDataToTableRun(Run run, String id) async {
    await supabase.from('run_tb').update(run.toJson()).eq('id', id);
  }

  //6. Method ลบข้อมูลออกจาก Table:run_tb
  Future<void> deleteDataFromTableRun(String id) async {
    await supabase.from('run_tb').delete().eq('id', id);
  }
}
