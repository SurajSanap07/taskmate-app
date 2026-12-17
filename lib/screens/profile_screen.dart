
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoading = true;
  String name = '';
  String email = '';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final result = await ApiService.getProfile();

      if (!mounted) return;

      if (result['user'] != null) {
        setState(() {
          name = result['user']['name'] ?? '';
          email = result['user']['email'] ?? '';
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showMessage(result['message'] ?? 'Unable to load profile');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage('Unable to connect to server');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> editProfile() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => EditProfileDialog(
        name: name,
        email: email,
      ),
    );

    if (result == null || !mounted) return;

    if (result['name']!.isEmpty || result['email']!.isEmpty) {
      showMessage('Please fill all fields');
      return;
    }

    try {
      final response = await ApiService.updateProfile(
        result['name']!,
        result['email']!,
      );

      if (!mounted) return;

      if (response['user'] != null) {
        setState(() {
          name = response['user']['name'];
          email = response['user']['email'];
        });
        showMessage('Profile updated successfully');
      } else {
        showMessage(response['message'] ?? 'Profile update failed');
      }
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to update profile');
    }
  }

  Future<void> changePassword() async {
    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => const ChangePasswordDialog(),
    );

    if (result == null || !mounted) return;

    if (result.any((value) => value.isEmpty)) {
      showMessage('Please fill all password fields');
      return;
    }

    if (result[1].length < 6) {
      showMessage('New password must be at least 6 characters');
      return;
    }

    if (result[1] != result[2]) {
      showMessage('New passwords do not match');
      return;
    }

    try {
      final response = await ApiService.changePassword(
        result[0],
        result[1],
      );

      if (!mounted) return;

      showMessage(response['message'] ?? 'Password update completed');
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to change password');
    }
  }

  Future<void> logout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadProfile,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.indigo.shade100,
                    child: const Icon(
                      Icons.person,
                      size: 55,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      email,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Edit Profile'),
                      subtitle: const Text('Update your name and email'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                      ),
                      onTap: editProfile,
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Change Password'),
                      subtitle: const Text('Update your account password'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                      ),
                      onTap: changePassword,
                    ),
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton.icon(
                    onPressed: logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// Separate dialog widget for Edit Profile
class EditProfileDialog extends StatefulWidget {
  final String name;
  final String email;

  const EditProfileDialog({
    super.key,
    required this.name,
    required this.email,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late final TextEditingController nameController;
  late final TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, {
              'name': nameController.text.trim(),
              'email': emailController.text.trim(),
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// Separate dialog widget for Change Password
class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  late final TextEditingController currentController;
  late final TextEditingController newController;
  late final TextEditingController confirmController;

  @override
  void initState() {
    super.initState();
    currentController = TextEditingController();
    newController = TextEditingController();
    confirmController = TextEditingController();
  }

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: currentController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Current Password',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: newController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'New Password',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: confirmController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirm New Password',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, [
              currentController.text,
              newController.text,
              confirmController.text,
            ]);
          },
          child: const Text('Update'),
        ),
      ],
    );
  }
}
