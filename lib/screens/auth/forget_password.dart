import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isEmailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final email = _emailController.text.trim();

    if (email.isEmpty ||
        !RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a valid email address'),
          backgroundColor: extraColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await context.read<UserRepository>().resetPassword(email);
      if (!mounted) return;
      setState(() => _isEmailSent = true);
      _emailController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Password reset link sent! Check your email.'),
          backgroundColor: extraColors.success,
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Could not send reset email.'),
          backgroundColor: extraColors.error,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Something went wrong. Please try again.'),
          backgroundColor: extraColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Reset Password',
          style: TextStyle(color: extraColors.textPrimary),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_reset_rounded,
                    size: 88,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: extraColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter your registered email address and we will send you a password reset link.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: extraColors.fadeText, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: extraColors.container,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isEmailSent
                            ? extraColors.success
                            : extraColors.border,
                      ),
                    ),
                    child: _isEmailSent
                        ? Column(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: extraColors.success,
                                size: 60,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Email Sent!',
                                style: TextStyle(
                                  color: extraColors.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Please check your inbox and spam folder for the reset link.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: extraColors.fadeText),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _emailController,
                                enabled: !_isLoading,
                                style: TextStyle(color: extraColors.textPrimary),
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    CupertinoIcons.mail_solid,
                                    color: extraColors.fadeIconColor,
                                  ),
                                  labelText: 'Email address',
                                  filled: true,
                                  fillColor: extraColors.filledColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              SizedBox(
                                height: 48,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.brandGradient(context),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      disabledBackgroundColor: Colors.transparent,
                                    ),
                                    onPressed: _isLoading ? null : _resetPassword,
                                    child: _isLoading
                                        ? SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: AppTheme.onBrandGradient(
                                                context,
                                              ),
                                            ),
                                          )
                                        : Text(
                                            'Send Reset Link',
                                            style: TextStyle(
                                              color: AppTheme.onBrandGradient(
                                                context,
                                              ),
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Back to Login',
                      style: TextStyle(
                        color: extraColors.purpleText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
