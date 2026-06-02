import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/theme/app_colors.dart';

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key});

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final AuthService _authService = AuthService();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _universityController = TextEditingController();
  final _majorController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  String _selectedCourse = '1';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (currentUser?.displayName != null) {
      _nameController.text = currentUser!.displayName!;
    }
  }

  Future<void> _saveData() async {
    setState(() => _isLoading = true);
    try {
      if (currentUser != null) {
        Map<String, dynamic> data = {
          'age': int.tryParse(_ageController.text) ?? 0,
          'university': _universityController.text,
          'major': _majorController.text,
          'course': int.parse(_selectedCourse),
          'weight': double.tryParse(_weightController.text) ?? 0.0,
          'height': double.tryParse(_heightController.text) ?? 0.0,
          if (currentUser!.displayName == null && _nameController.text.isNotEmpty)
            'displayName': _nameController.text,
        };

        await _authService.updateUserDetails(currentUser!.uid, data);

        if (currentUser!.displayName == null && _nameController.text.isNotEmpty) {
          await currentUser!.updateDisplayName(_nameController.text);
        }

        if (mounted) context.go('/home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Xato: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _skip() {
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    bool isGoogleUser = currentUser?.photoURL != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ma'lumotlarni to'ldirish"),
        actions: [
          TextButton(
            onPressed: _skip,
            child: const Text("O'tkazib yuborish", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (!isGoogleUser)
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rasm yuklash tez orada qo'shiladi")));
                },
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey.shade300,
                  child: const Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                ),
              )
            else
              CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(currentUser!.photoURL!),
              ),

            const SizedBox(height: 20),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Ism Familiya", border: OutlineInputBorder()),
              readOnly: isGoogleUser,
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Yoshingiz", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _universityController,
              decoration: const InputDecoration(labelText: "Universitet nomi", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _majorController,
              decoration: const InputDecoration(labelText: "Yo'nalish (Fakultet)", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _selectedCourse,
              decoration: const InputDecoration(labelText: "Kurs", border: OutlineInputBorder()),
              items: ['1', '2', '3', '4', 'Magistr'].map((e) => DropdownMenuItem(value: e, child: Text("$e-kurs"))).toList(),
              onChanged: (v) => setState(() => _selectedCourse = v!),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Vazn (kg)", border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Bo'y (sm)", border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveData,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("SAQLASH VA DAVOM ETISH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}