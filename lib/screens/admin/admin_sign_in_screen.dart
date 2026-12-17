import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:soche_fam/components/app_snack_bar.dart';
import 'package:hive/hive.dart';
import 'package:soche_fam/theme/app_theme.dart';
import '../../providers/admins_provider.dart';
import '../../providers/push_notify_provider.dart';
import 'admin_panel_screen.dart';

String getHumanReadableAuthError(String rawError) {
  final lowercaseError = rawError.toLowerCase();

  if (lowercaseError.contains('invalid-credential') ||
      lowercaseError.contains('wrong-password') ||
      lowercaseError.contains('user-not-found')) {
    return 'Incorrect password or email. Please check your credentials and try again.';
  } else if (lowercaseError.contains('invalid-email')) {
    return 'Please enter a valid email address structure.';
  } else if (lowercaseError.contains('user-disabled')) {
    return 'This administrator account has been disabled by the Super-Admin.';
  } else if (lowercaseError.contains('network-request-failed')) {
    return 'Network connection error. Please check your internet connection and try again.';
  } else if (lowercaseError.contains('too-many-requests')) {
    return 'Too many failed login attempts. This account has been temporarily locked.';
  }

  return rawError;
}

class AdminSignInScreen extends StatefulWidget {
  const AdminSignInScreen({super.key});

  @override
  State<AdminSignInScreen> createState() => _AdminSignInScreenState();
}

class _AdminSignInScreenState extends State<AdminSignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  bool loading = false;
  bool showPassword = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AdminsProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 650;

    return Scaffold(
      backgroundColor: isDesktop
          ? const Color(0xFFF0F4F3)
          : Theme.of(context).scaffoldBackgroundColor,
      appBar: kIsWeb
          ? null
          : AppBar(
              automaticallyImplyLeading: true,
              leading: IconButton(
                icon: const Icon(CupertinoIcons.chevron_left),
                onPressed: () => Navigator.of(context).pop(),
              ),
              scrolledUnderElevation: 0,
              elevation: 0,
            ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: EdgeInsets.all(isDesktop ? 36 : 20),
              decoration: isDesktop
                  ? BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.15),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    )
                  : null,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00674F).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings_rounded,
                        size: 56,
                        color: Color(0xFF00674F),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "SOCHE FAM",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                        color: Color(0xFF00674F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Admin Control Portal",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Sign in to manage songs, members, and choir finances",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 28),

                    /// EMAIL FIELD
                    _inputField(
                      controller: emailCtrl,
                      label: "Email Address",
                      prefixIcon: Icons.email_outlined,
                      validatorMsg: "Enter your email",
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 18),

                    /// PASSWORD FIELD
                    _inputField(
                      controller: passwordCtrl,
                      label: "Password",
                      prefixIcon: Icons.lock_outline,
                      validatorMsg: "Enter your password",
                      obscureText: !showPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          showPassword
                              ? CupertinoIcons.eye_slash
                              : CupertinoIcons.eye,
                        ),
                        onPressed: () {
                          setState(() => showPassword = !showPassword);
                        },
                      ),
                    ),

                    /// FORGOT PASSWORD TRIGGER LINK
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: TextButton(
                          onPressed: () async {
                            if (emailCtrl.text.trim().isEmpty) {
                              AppSnackBar.showError(
                                context,
                                "Please input your email address above to receive a recovery link.",
                              );
                              return;
                            }
                            setState(() => loading = true);
                            final resetError = await provider
                                .sendForgotPasswordEmail(emailCtrl.text.trim());
                            setState(() => loading = false);

                            if (!mounted) return;
                            if (resetError != null) {
                              AppSnackBar.showError(
                                context,
                                getHumanReadableAuthError(resetError),
                              );
                            } else {
                              AppSnackBar.showSuccess(
                                context,
                                "Password recovery link sent! Check your inbox.",
                              );
                            }
                          },
                          child: const Text(
                            "Forgot Password?",
                            style: TextStyle(
                              color: Color(0xFF00674F),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    /// SIGN IN BUTTON
                    loading
                        ? const CircularProgressIndicator(
                            color: Color(0xFF00674F),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              onPressed: () async {
                                if (!_formKey.currentState!.validate()) return;

                                setState(() => loading = true);

                                final error = await provider.signIn(
                                  emailCtrl.text.trim(),
                                  passwordCtrl.text.trim(),
                                );
                                setState(() => loading = false);

                                if (!mounted) return;
                                if (error != null) {
                                  AppSnackBar.showError(
                                    context,
                                    getHumanReadableAuthError(error),
                                  );
                                  return;
                                }
                                final box = Hive.box("AppPrefs");
                                await box.put("admin_logged_in", true);
                                if (!mounted) return;
                                context
                                    .read<PushNotificationProvider>()
                                    .subscribeAdminToPaymentAlerts();

                                AppSnackBar.showSuccess(
                                  context,
                                  "Logged in successfully!",
                                );
                                Future.delayed(
                                  const Duration(milliseconds: 400),
                                  () {
                                    if (!mounted) return;
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const AdminPanelScreen(),
                                      ),
                                    );
                                  },
                                );
                              },
                              child: const Text(
                                "Sign In to Dashboard",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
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

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData prefixIcon,
    required String validatorMsg,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: (v) => v == null || v.trim().isEmpty ? validatorMsg : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
