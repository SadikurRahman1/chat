import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:minimal_messenger/DI/service_locator.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.userId, this.editable = true});

  final String? userId;
  final bool editable;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth auth = locator.get();
  final FirebaseFirestore database = locator.get();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController imageUrlController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool _didLoad = false;

  @override
  void dispose() {
    nameController.dispose();
    imageUrlController.dispose();
    bioController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  String _formatLastActive(Timestamp? lastActiveAt) {
    if (lastActiveAt == null) return 'Last active unknown';
    final DateTime lastActive = lastActiveAt.toDate();
    final Duration diff = DateTime.now().difference(lastActive);
    if (diff.inDays >= 1) {
      final String day = lastActive.day.toString().padLeft(2, '0');
      final String month = lastActive.month.toString().padLeft(2, '0');
      return 'Last active $day/$month/${lastActive.year}';
    }
    final int hour = lastActive.hour;
    final int minute = lastActive.minute;
    final String period = hour >= 12 ? 'PM' : 'AM';
    final int displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return 'Last active ${displayHour.toString()}:${minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> saveProfile() async {
    final currentUser = auth.currentUser;
    if (currentUser == null) return;

    await database.collection('Users').doc(currentUser.uid).set(
      {
        'uid': currentUser.uid,
        'email': currentUser.email ?? '',
        'name': nameController.text.trim(),
        'photoUrl': imageUrlController.text.trim(),
        'bio': bioController.text.trim(),
        'phone': phoneController.text.trim(),
      },
      SetOptions(merge: true),
    );

    await currentUser.updateDisplayName(nameController.text.trim());
    await currentUser.updatePhotoURL(
      imageUrlController.text.trim().isEmpty ? null : imageUrlController.text.trim(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = auth.currentUser;
    final String targetUserId = widget.userId ?? currentUser?.uid ?? '';
    final bool isSelfProfile = widget.editable && targetUserId == currentUser?.uid;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: Text(isSelfProfile ? 'Profile' : 'User profile'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: targetUserId.isEmpty
          ? const Center(child: Text('No user found'))
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: database.collection('Users').doc(targetUserId).snapshots(),
              builder: (context, snapshot) {
                final data = snapshot.data?.data();
                if (data != null && !_didLoad && isSelfProfile) {
                  nameController.text = data['name']?.toString() ?? currentUser?.displayName ?? '';
                  imageUrlController.text = data['photoUrl']?.toString() ?? '';
                  bioController.text = data['bio']?.toString() ?? '';
                  phoneController.text = data['phone']?.toString() ?? '';
                  _didLoad = true;
                }

                final String name = data?['name']?.toString().trim().isNotEmpty == true
                    ? data!['name'].toString()
                    : (data?['email']?.toString() ?? currentUser?.email ?? 'User');
                final String imageUrl = data?['photoUrl']?.toString() ?? '';
                final String bio = data?['bio']?.toString() ?? 'No bio added yet.';
                final String phone = data?['phone']?.toString() ?? 'No phone number';
                final bool isActive = data?['active'] == true;
                final Timestamp? lastActiveAt = data?['lastActiveAt'] as Timestamp?;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.primary.withValues(alpha: 0.72),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 52,
                              backgroundColor: Colors.white.withValues(alpha: 0.18),
                              backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                              child: imageUrl.isEmpty
                                  ? Icon(
                                      Icons.person,
                                      size: 46,
                                      color: Colors.white.withValues(alpha: 0.92),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isActive ? 'Active now' : _formatLastActive(lastActiveAt),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (isSelfProfile) ...[
                        TextField(
                          controller: nameController,
                          decoration: const InputDecoration(labelText: 'Name'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: imageUrlController,
                          decoration: const InputDecoration(labelText: 'Profile image URL'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: bioController,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Bio'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(labelText: 'Phone number'),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: saveProfile,
                            child: const Text('Save profile'),
                          ),
                        ),
                      ] else ...[
                        _ProfileInfoCard(
                          icon: Icons.info_outline,
                          title: 'About',
                          value: bio,
                        ),
                        const SizedBox(height: 12),
                        _ProfileInfoCard(
                          icon: Icons.phone_outlined,
                          title: 'Phone',
                          value: phone,
                        ),
                        const SizedBox(height: 12),
                        _ProfileInfoCard(
                          icon: Icons.email_outlined,
                          title: 'Email',
                          value: data?['email']?.toString() ?? currentUser?.email ?? '',
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _ProfileInfoCard extends StatelessWidget {
  const _ProfileInfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}