import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ลงทะเบียนกิจกรรมนิสิต',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const ActivityRegistrationScreen(),
    );
  }
}

class ActivityRegistrationScreen extends StatefulWidget {
  const ActivityRegistrationScreen({super.key});

  @override
  State<ActivityRegistrationScreen> createState() =>
      _ActivityRegistrationScreenState();
}

class _ActivityRegistrationScreenState
    extends State<ActivityRegistrationScreen> {
  // GlobalKey สำหรับควบคุมและสั่ง validate/reset ฟอร์ม
  final _formKey = GlobalKey<FormState>();

  // สร้าง Controller สำหรับรับและล้างค่าในฟิลด์ (ใช้ 4 ฟิลด์ เกินขั้นต่ำ 2 ฟิลด์ตามเงื่อนไข)
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _emailController = TextEditingController();
  final _dateController = TextEditingController();
  DateTime? _selectedDate;

  // ตัวแปรสำหรับ DropdownButtonFormField (ประเภทกิจกรรม)
  String? _selectedCategory;
  final List<String> _categories = [
    'วิชาการ',
    'กีฬาและนันทนาการ',
    'จิตอาสาและบำเพ็ญประโยชน์',
    'ศิลปวัฒนธรรม',
  ];

  // ตัวแปรสำหรับ RadioListTile (รูปแบบการเข้าร่วม)
  String _participationMode = 'Onsite';

  // ตัวแปรสำหรับ CheckboxListTile (ทักษะที่ได้รับ)
  final Map<String, bool> _skills = {
    'การทำงานเป็นทีม (Teamwork)': false,
    'ภาวะผู้นำ (Leadership)': false,
    'การสื่อสาร (Communication)': false,
    'การแก้ปัญหา (Problem Solving)': false,
  };

  // ตัวแปรสำหรับ SwitchListTile (สถานะกิจกรรมเร่งด่วน)
  bool _isUrgent = false;

  // คืนหน่วยความจำเมื่อปิดหน้าจอ ป้องกัน Memory Leak
  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // ตัดเวลาออกให้เหลือแค่วัน/เดือน/ปี ปัจจุบัน
    final today = DateTime(now.year, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: DateTime(now.year + 2),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        // จัดรูปแบบวันที่เป็น วัน/เดือน/ปี แล้วนำไปแสดงในช่อง TextFormField
        _dateController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  // ฟังก์ชันสำหรับปุ่ม "บันทึกข้อมูล"
  void _submitForm() {
    // ตรวจสอบความถูกต้องของทุกฟิลด์ใน Form
    if (_formKey.currentState!.validate()) {
      // ดึงเฉพาะทักษะที่ถูกติ๊กเลือก (value == true)
      final selectedSkills = _skills.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      // แสดงข้อมูลทั้งหมดออกทาง Console
      debugPrint('========== ข้อมูลการลงทะเบียนกิจกรรม ==========');
      debugPrint('ชื่อกิจกรรม: ${_nameController.text}');
      debugPrint('รายละเอียด: ${_descController.text}');
      debugPrint('สถานที่: ${_locationController.text}');
      debugPrint('อีเมลผู้สมัคร: ${_emailController.text}');
      debugPrint('ประเภทกิจกรรม: $_selectedCategory');
      debugPrint('รูปแบบการเข้าร่วม: $_participationMode');
      debugPrint(
        'ทักษะที่ได้รับ: ${selectedSkills.isEmpty ? "ไม่ได้เลือก" : selectedSkills.join(", ")}',
      );
      debugPrint('กิจกรรมเร่งด่วน: ${_isUrgent ? "ใช่" : "ไม่ใช่"}');
      debugPrint('วันที่จัดกิจกรรม: ${_dateController.text}');
      debugPrint('============================================');

      // แสดง SnackBar แจ้งเตือนเมื่อข้อมูลถูกต้อง
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกข้อมูลการลงทะเบียนสำเร็จ!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ฟังก์ชันสำหรับปุ่ม "ล้างข้อมูล"
  void _resetForm() {
    // 1. Reset สถานะของ Form (ล้างข้อความ Error แดงๆ ออกด้วย)
    _formKey.currentState!.reset();

    // 2. ล้างค่าทั้งหมดใน Controller
    _nameController.clear();
    _descController.clear();
    _locationController.clear();
    _emailController.clear();
    _dateController.clear();

    // 3. คืนค่า Selection Widgets และวันที่กลับเป็นค่าเริ่มต้น
    setState(() {
      _selectedCategory = null;
      _participationMode = 'Onsite';
      _skills.updateAll((key, value) => false);
      _isUrgent = false;
      _selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ลงทะเบียนเข้าร่วมกิจกรรมนิสิต'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // SingleChildScrollView ช่วยให้เลื่อนหน้าจอได้เมื่อคีย์บอร์ดเด้งขึ้นมา
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'ข้อมูลพื้นฐาน',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // 1. ชื่อกิจกรรม
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'ชื่อกิจกรรม *',
                  prefixIcon: Icon(Icons.event),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกชื่อกิจกรรม';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 2. รายละเอียดกิจกรรม (ห้ามว่าง และยาวไม่น้อยกว่า 10 ตัวอักษร)
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'รายละเอียดกิจกรรม *',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกรายละเอียดกิจกรรม';
                  }
                  if (value.trim().length < 10) {
                    return 'รายละเอียดกิจกรรมต้องมีความยาวไม่น้อยกว่า 10 ตัวอักษร';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 3. สถานที่จัดกิจกรรม
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'สถานที่จัดกิจกรรม *',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกสถานที่จัดกิจกรรม';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 4. อีเมลผู้สมัคร (ห้ามว่าง และเช็กรูปแบบอีเมลด้วย RegExp)
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'อีเมลผู้สมัคร *',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกอีเมลผู้สมัคร';
                  }
                  final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(value.trim())) {
                    return 'รูปแบบอีเมลไม่ถูกต้อง';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              const Text(
                'รายละเอียดเพิ่มเติม',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // 1. ประเภทกิจกรรม (DropdownButtonFormField)
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'ประเภทกิจกรรม *',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณาเลือกประเภทกิจกรรม';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 2. รูปแบบการเข้าร่วม (RadioListTile)
              const Text(
                'รูปแบบการเข้าร่วม',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              RadioGroup<String>(
                groupValue: _participationMode,
                onChanged: (value) {
                  setState(() => _participationMode = value!);
                },
                child: Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Onsite'),
                        value: 'Onsite',
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Online'),
                        value: 'Online',
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),

              // 3. ทักษะที่ได้รับ (CheckboxListTile)
              const Text(
                'ทักษะที่ได้รับ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              ..._skills.keys.map((skill) {
                return CheckboxListTile(
                  title: Text(skill),
                  value: _skills[skill],
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (bool? value) {
                    setState(() {
                      _skills[skill] = value ?? false;
                    });
                  },
                );
              }),
              const Divider(),

              // 4. สถานะกิจกรรมเร่งด่วน (SwitchListTile)
              SwitchListTile(
                title: const Text(
                  'สถานะกิจกรรมเร่งด่วน',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'เปิดใช้งานหากเป็นกิจกรรมที่ต้องดำเนินการด่วน',
                ),
                value: _isUrgent,
                contentPadding: EdgeInsets.zero,
                onChanged: (bool value) {
                  setState(() {
                    _isUrgent = value;
                  });
                },
              ),
              const SizedBox(height: 24),

              const Text(
                'วันที่จัดกิจกรรม',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'เลือกวันที่จัดกิจกรรม *',
                  prefixIcon: Icon(Icons.calendar_today),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณาเลือกวันที่จัดกิจกรรม';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _resetForm,
                      icon: const Icon(Icons.refresh),
                      label: const Text('ล้างข้อมูล'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submitForm,
                      icon: const Icon(Icons.save),
                      label: const Text('บันทึกข้อมูล'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
