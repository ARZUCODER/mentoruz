import 'dart:convert'; // JSON decoding uchun
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Assetlarni o'qish uchun
import '../../../../core/theme/app_colors.dart';
import '../../data/famous_data.dart'; // Model joylashgan manzil

class FamousHabitsScreen extends StatefulWidget {
  const FamousHabitsScreen({super.key});

  @override
  State<FamousHabitsScreen> createState() => _FamousHabitsScreenState();
}

class _FamousHabitsScreenState extends State<FamousHabitsScreen> {
  // JSON faylni o'qish funksiyasi
  Future<List<FamousPerson>> _loadFamousPeople() async {
    final String response = await rootBundle.loadString('assets/data/famous_habits.json');
    final List<dynamic> data = json.decode(response);
    return data.map((json) => FamousPerson.fromJson(json)).toList();
  }

  // Rasm provayderi (agar rasm internetdan bo'lsa Network, mahalliy bo'lsa Asset)
  ImageProvider? _getImageProvider(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) return null;
    if (imageUrl.startsWith('http')) {
      return NetworkImage(imageUrl);
    }
    return AssetImage(imageUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mashhurlar Odatlari")),
      body: FutureBuilder<List<FamousPerson>>(
        future: _loadFamousPeople(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Xatolik: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Ma'lumot topilmadi"));
          }

          final people = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: people.length,
            itemBuilder: (context, index) {
              final person = people[index];
              final bool hasImage = person.imageUrl != null;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FamousDetailScreen(person: person),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        // Ro'yxatdagi avatar
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                          backgroundImage: hasImage ? _getImageProvider(person.imageUrl) : null,
                          child: !hasImage
                              ? Text(
                            person.name.isNotEmpty ? person.name[0] : "?",
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryBlue
                            ),
                          )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                person.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                person.role,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class FamousDetailScreen extends StatelessWidget {
  final FamousPerson person;

  const FamousDetailScreen({super.key, required this.person});

  ImageProvider _getImageProvider(String imageUrl) {
    if (imageUrl.startsWith('http')) {
      return NetworkImage(imageUrl);
    }
    return AssetImage(imageUrl);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImage = person.imageUrl != null;

    return Scaffold(
      appBar: AppBar(title: Text(person.name)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. RASM QISMI (Agar rasm bo'lsa ko'rinadi, bo'lmasa yo'qoladi)
            if (hasImage)
              Container(
                width: double.infinity,
                height: 250,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: _getImageProvider(person.imageUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            // 2. MATN QISMI
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Agar rasm yo'q bo'lsa, tepadagi bo'shliqni chiroyli qilish uchun
                  if (!hasImage) const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Chip(
                          label: Text(person.role),
                          backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                          labelStyle: const TextStyle(color: AppColors.primaryBlue),
                        ),
                      ),
                      Text(
                        person.years,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    "Tarjimai hol",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    person.bio,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // Odatlar kartasi
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5F0FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.lightbulb, color: Colors.orange),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                person.habitTitle,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          person.habitDescription,
                          style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}