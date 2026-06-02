import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

class ParentDashboardScreen extends StatelessWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parentUid = FirebaseAuth.instance.currentUser?.uid;

    if (parentUid == null) {
      return const Scaffold(
        body: Center(child: Text("Xatolik: Tizimga qaytadan kiring")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text("Farzandlar Nazorati"),
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: FloatingActionButton.extended(
            onPressed: () => context.push('/add-child'),
            backgroundColor: AppColors.primaryBlue,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
            label: const Text(
              "Yangi Farzand Qo'shish",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(parentUid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Ma'lumot topilmadi"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>?;
          final List<dynamic> childrenIds = data?['childrenIds'] ?? [];

          if (childrenIds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.family_restroom, size: 80, color: AppColors.primaryBlue.withValues(alpha: 0.3)),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Hozircha farzandlar qo'shilmagan",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Pastdagi tugma orqali farzandingizni\nilovaga ulang.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: childrenIds.length,
            itemBuilder: (context, index) {
              return _buildChildCard(context, childrenIds[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildChildCard(BuildContext context, String childId) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(childId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final childData = snapshot.data!.data() as Map<String, dynamic>?;
        if (childData == null) return const SizedBox();

        final String name = childData['displayName'] ?? "Farzand";
        final String? photoUrl = childData['photoUrl'];
        final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(childId)
              .collection('daily_stats')
              .doc(today)
              .snapshots(),
          builder: (context, statsSnapshot) {
            double totalMinutes = 0;
            String statusText = "Ma'lumot yo'q";
            Color statusColor = Colors.grey;
            IconData statusIcon = Icons.help_outline;

            if (statsSnapshot.hasData && statsSnapshot.data!.exists) {
              final stats = statsSnapshot.data!.data() as Map<String, dynamic>;
              totalMinutes = (stats['totalMinutes'] ?? 0).toDouble();

              if (totalMinutes > 180) {
                statusText = "Xavfli zona!";
                statusColor = Colors.red;
                statusIcon = Icons.warning_amber_rounded;
              } else if (totalMinutes > 120) {
                statusText = "Ogohlantirish";
                statusColor = Colors.orange;
                statusIcon = Icons.info_outline;
              } else if (totalMinutes > 0) {
                statusText = "Me'yorda";
                statusColor = Colors.green;
                statusIcon = Icons.check_circle_outline;
              } else {
                statusText = "Bugun kirilmadi";
                statusColor = Colors.grey;
                statusIcon = Icons.nights_stay;
              }
            } else {
              statusText = "Bugun kirilmadi";
              statusColor = Colors.grey;
              statusIcon = Icons.nights_stay;
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 2,
              shadowColor: Colors.black12,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: InkWell(
                onTap: () {
                  context.push('/child-monitor', extra: {'id': childId, 'name': name});
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: statusColor.withValues(alpha: 0.5), width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.grey.shade100,
                          backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                          child: photoUrl == null
                              ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : "?",
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.access_time_filled, size: 14, color: statusColor),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    totalMinutes > 0
                                        ? "${(totalMinutes/60).toStringAsFixed(1)} soat bugun"
                                        : "Faollik yo'q",
                                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700], fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      Flexible(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: statusColor.withValues(alpha: 0.3))
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(statusIcon, size: 12, color: statusColor),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      statusText,
                                      style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}