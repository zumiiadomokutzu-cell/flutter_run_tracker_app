class Run {
  // สร้างชื่อตัวแปรให้ล้อกับชื่อ Column ใน Table ของ Supabase
  String? id;
  String? runWhere;
  String? runPerson;
  int? runDistance;
  String? runImageUrl;

  // สร้าง Constructor
  Run({
    this.id,
    this.runWhere,
    this.runPerson,
    this.runDistance,
    this.runImageUrl,
  });

  // แปลงข้อมูลจาก Supabase เพื่อเอามาใช้ใน Flutter -> From JSON
  factory Run.fromJson(Map<String, dynamic> json) {
    return Run(
      id: json['id'],
      runWhere: json['runWhere'] as String?,
      runPerson: json['runPerson'] as String?,
      runDistance: json['runDistance'] as int?,
      runImageUrl: json['runImageUrl'] as String?,
    );
  }


  // แปลงข้อมูลจาก Flutter -> To JSON เพื่อส่งไปเก็บใน Supabase
  Map<String, dynamic> toJson() {
    return {
      'runWhere': runWhere,
      'runPerson': runPerson,
      'runDistance': runDistance,
      'runImageUrl': runImageUrl,
    };
  }
}