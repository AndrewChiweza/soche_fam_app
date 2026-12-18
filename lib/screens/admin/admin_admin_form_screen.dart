import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/admin_user.dart';
import '../../providers/admins_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminAdminFormScreen extends StatefulWidget {
  final AdminUser? admin;
  const AdminAdminFormScreen({super.key, this.admin});

  @override
  State<AdminAdminFormScreen> createState() => _AdminAdminFormScreenState();
}

class _AdminAdminFormScreenState extends State<AdminAdminFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();
  // Add these state variables inside _AdminAdminFormScreenState:
  final currentPasswordCtrl = TextEditingController();
  bool _isCurrentPasswordVerified = false;
  bool _isVerifyingPassword = false;

  String assignedRole = 'music_director';
  bool isEditing = false;
  bool _isSaving = false;
  bool _obscurePassword = true;
  bool _changePasswordExpanded = false;

  // Method to verify current password against Firebase Auth:
  Future<void> _verifyCurrentPassword() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      _showSnackBar("No active authentication session found.", false);
      return;
    }
    if (currentPasswordCtrl.text.trim().isEmpty) {
      _showSnackBar("Please enter your current password first.", false);
      return;
    }

    setState(() => _isVerifyingPassword = true);
    try {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPasswordCtrl.text.trim(),
      );
      await user.reauthenticateWithCredential(cred);

      if (!mounted) return;
      setState(() {
        _isCurrentPasswordVerified = true;
        _isVerifyingPassword = false;
      });
      _showSnackBar("Verified!", true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isVerifyingPassword = false);
      final msg = (e.code == 'wrong-password' || e.code == 'invalid-credential')
          ? "Incorrect current password. Please try again."
          : (e.message ?? "Verification failed.");
      _showSnackBar(msg, false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isVerifyingPassword = false);
      _showSnackBar("Error verifying password: $e", false);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.admin != null) {
      isEditing = true;
      nameCtrl.text = widget.admin!.name;
      emailCtrl.text = widget.admin!.email;
      assignedRole = widget.admin!.role;
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: success ? const Color(0xFF00674F) : Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'chair':
        return 'Club Chair (Super-Admin)';
      case 'treasurer':
        return 'Treasurer';
      default:
        return 'Music Director';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminsProvider>();
    final current = provider.currentAdmin;
    final bool isDesktop = MediaQuery.of(context).size.width >= 750;

    if (current == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00674F)),
        ),
      );
    }

    final bool isSelf = widget.admin?.id == current.id;
    final bool canEdit = current.isChair || isSelf;
    final String initial = nameCtrl.text.trim().isNotEmpty
        ? nameCtrl.text.trim()[0].toUpperCase()
        : 'A';

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_left),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isSelf
              ? "My Profile"
              : (isEditing ? "Edit Admin Profile" : "Add New Administrator"),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: !isDesktop,
      ),
      body: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Container(
              padding: EdgeInsets.all(isDesktop ? 32 : 20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isEditing) ...[
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: const Color(
                                0xFF00674F,
                              ).withValues(alpha: 0.12),
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00674F),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF00674F,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _roleLabel(assignedRole),
                                style: const TextStyle(
                                  color: Color(0xFF00674F),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ] else ...[
                      Text(
                        "Assign New Role",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    const Text(
                      "Profile",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // NAME
                    TextFormField(
                      controller: nameCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: const Icon(
                          Icons.person_outline,
                          color: Color(0xFF00674F),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                      enabled: canEdit,
                    ),
                    const SizedBox(height: 16),

                    // EMAIL
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: "Email",
                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: Color(0xFF00674F),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                      enabled: canEdit,
                    ),
                    const SizedBox(height: 18),

                    // ROLE DROPDOWN (Editable only by Club Chair)
                    if (current.isChair) ...[
                      DropdownButtonFormField<String>(
                        initialValue: assignedRole,
                        decoration: InputDecoration(
                          labelText: "Admin Role",
                          prefixIcon: const Icon(
                            Icons.admin_panel_settings_outlined,
                            color: Color(0xFF00674F),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'chair',
                            child: Text('Club Chair'),
                          ),
                          DropdownMenuItem(
                            value: 'music_director',
                            child: Text('Music Director'),
                          ),
                          DropdownMenuItem(
                            value: 'treasurer',
                            child: Text('Treasurer'),
                          ),
                        ],
                        onChanged: (newRole) {
                          if (newRole != null) {
                            setState(() => assignedRole = newRole);
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                    // CREDENTIALS & PASSWORD SECTION
                    if (!isEditing) ...[
                      TextFormField(
                        controller: passwordCtrl,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF00674F),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? CupertinoIcons.eye
                                  : CupertinoIcons.eye_slash,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.length < 6) {
                            return "Minimum 6 characters required";
                          }
                          return null;
                        },
                      ),
                    ] else if (canEdit) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Column(
                          children: [
                            SwitchListTile(
                              title: const Text(
                                "Change Login Password",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: const Text(
                                "Update your sign-in credentials",
                                style: TextStyle(fontSize: 12),
                              ),
                              activeThumbColor: const Color(0xFF00674F),
                              value: _changePasswordExpanded,
                              onChanged: (val) {
                                setState(() {
                                  _changePasswordExpanded = val;
                                  if (!val) {
                                    passwordCtrl.clear();
                                    confirmPasswordCtrl.clear();
                                  }
                                });
                              },
                            ),
                            if (_changePasswordExpanded)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  4,
                                  16,
                                  16,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // STEP 1: Verify Current Password
                                    if (!_isCurrentPasswordVerified) ...[
                                      const Text(
                                        "Verify current password",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      TextFormField(
                                        controller: currentPasswordCtrl,
                                        obscureText: _obscurePassword,
                                        decoration: InputDecoration(
                                          labelText: "Current Password",
                                          prefixIcon: const Icon(
                                            Icons.lock_clock_outlined,
                                            color: Color(0xFF00674F),
                                          ),
                                          suffixIcon: IconButton(
                                            icon: Icon(
                                              _obscurePassword
                                                  ? CupertinoIcons.eye
                                                  : CupertinoIcons.eye_slash,
                                            ),
                                            onPressed: () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: const Color(
                                              0xFF00674F,
                                            ),
                                            side: const BorderSide(
                                              color: Color(0xFF00674F),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          onPressed: _isVerifyingPassword
                                              ? null
                                              : _verifyCurrentPassword,
                                          icon: _isVerifyingPassword
                                              ? const SizedBox(
                                                  width: 16,
                                                  height: 16,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Color(
                                                          0xFF00674F,
                                                        ),
                                                      ),
                                                )
                                              : const Icon(
                                                  CupertinoIcons
                                                      .shield_lefthalf_fill,
                                                ),
                                          label: const Text(
                                            "Verify Current Password",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ] else ...[
                                      // STEP 2: Unlocked New Password Fields
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(
                                              CupertinoIcons
                                                  .check_mark_circled_solid,
                                              color: Colors.green,
                                              size: 18,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              "Your new password",
                                              style: TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: passwordCtrl,
                                        obscureText: _obscurePassword,
                                        decoration: InputDecoration(
                                          labelText: "New Password",
                                          prefixIcon: const Icon(
                                            Icons.lock_outline,
                                            color: Color(0xFF00674F),
                                          ),
                                          suffixIcon: IconButton(
                                            icon: Icon(
                                              _obscurePassword
                                                  ? CupertinoIcons.eye
                                                  : CupertinoIcons.eye_slash,
                                            ),
                                            onPressed: () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        validator: (v) {
                                          if (_changePasswordExpanded &&
                                              _isCurrentPasswordVerified &&
                                              (v == null || v.length < 6)) {
                                            return "Minimum 6 characters required";
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: confirmPasswordCtrl,
                                        obscureText: _obscurePassword,
                                        decoration: InputDecoration(
                                          labelText: "Confirm New Password",
                                          prefixIcon: const Icon(
                                            Icons.lock_reset,
                                            color: Color(0xFF00674F),
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        validator: (v) {
                                          if (_changePasswordExpanded &&
                                              _isCurrentPasswordVerified &&
                                              v != passwordCtrl.text) {
                                            return "Passwords do not match";
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    // SUBMIT BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00674F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: (canEdit && !_isSaving)
                            ? () async {
                                if (!_formKey.currentState!.validate()) return;
                                setState(() => _isSaving = true);
                                final updatedAdmin = AdminUser(
                                  id: widget.admin?.id ?? "",
                                  name: nameCtrl.text.trim(),
                                  email: emailCtrl.text.trim(),
                                  role: assignedRole,
                                  createdAt:
                                      widget.admin?.createdAt ?? DateTime.now(),
                                );
                                final newPassword =
                                    (_changePasswordExpanded &&
                                        passwordCtrl.text.trim().isNotEmpty)
                                    ? passwordCtrl.text.trim()
                                    : (!isEditing
                                          ? passwordCtrl.text.trim()
                                          : null);
                                String? result;
                                if (isEditing) {
                                  result = await provider.updateAdmin(
                                    updatedAdmin,
                                    newPassword: newPassword,
                                  );
                                } else {
                                  result = await provider.createAdmin(
                                    updatedAdmin,
                                    passwordCtrl.text.trim(),
                                  );
                                }
                                if (!mounted) return;
                                setState(() => _isSaving = false);
                                if (result == null) {
                                  _showSnackBar(
                                    isSelf
                                        ? "Profile & credentials updated!"
                                        : (isEditing
                                              ? "Admin updated successfully"
                                              : "Admin created successfully"),
                                    true,
                                  );
                                  Navigator.pop(context);
                                } else {
                                  _showSnackBar(result, false);
                                }
                              }
                            : null,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(CupertinoIcons.checkmark_alt),
                        label: Text(
                          isSelf
                              ? "Save profile"
                              : (isEditing ? "Update Admin" : "Create Admin"),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
