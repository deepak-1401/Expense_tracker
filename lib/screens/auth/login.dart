import 'package:budget_manager/blocs/log_in_bloc/log_in_bloc.dart';
import 'package:budget_manager/screens/auth/forget_password.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLoginError(String code) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    setState(() {
      _isLoading = false;
      _emailError = null;
      _passwordError = null;
    });

    String? snackMessage;
    switch (code) {
      case 'user-not-found':
        setState(() => _emailError = 'No account found with this email');
        break;
      case 'invalid-email':
        setState(() => _emailError = 'Enter a valid email address');
        break;
      case 'wrong-password':
      case 'invalid-credential':
        setState(() => _passwordError = 'Incorrect email or password');
        break;
      case 'user-disabled':
        snackMessage = 'This account has been disabled.';
        break;
      case 'too-many-requests':
        snackMessage = 'Too many attempts. Please try again later.';
        break;
      case 'network-request-failed':
        snackMessage = 'Network error. Please check your connection.';
        break;
      default:
        snackMessage = code.isNotEmpty
            ? code
            : 'Sign in failed. Please try again.';
    }

    if (snackMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(snackMessage),
          backgroundColor: extraColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocListener<LogInBloc, LogInState>(
      listener: (context, state) {
        if (state is LogInProcess) {
          setState(() => _isLoading = true);
        } else if (state is LogInSuccess) {
          setState(() => _isLoading = false);
        } else if (state is LogInFailure) {
          _handleLoginError(state.error);
        }
      },
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailController,
                enabled: !_isLoading,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(color: extraColors.textPrimary),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    CupertinoIcons.mail_solid,
                    color: extraColors.fadeIconColor,
                  ),
                  labelText: 'Email',
                  filled: true,
                  fillColor: extraColors.filledColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  errorText: _emailError,
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,}$')
                      .hasMatch(text)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                enabled: !_isLoading,
                obscureText: _obscurePassword,
                keyboardType: TextInputType.visiblePassword,
                style: TextStyle(color: extraColors.textPrimary),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    CupertinoIcons.padlock_solid,
                    color: extraColors.fadeIconColor,
                  ),
                  labelText: 'Password',
                  filled: true,
                  fillColor: extraColors.filledColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? CupertinoIcons.eye_fill
                          : CupertinoIcons.eye_slash_fill,
                      color: extraColors.fadeIconColor,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ForgetPasswordScreen(),
                            ),
                          );
                        },
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.brandGradient(context),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () {
                            setState(() {
                              _emailError = null;
                              _passwordError = null;
                            });
                            if (_formKey.currentState!.validate()) {
                              context.read<LogInBloc>().add(
                                    LogInRequired(
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text,
                                    ),
                                  );
                            }
                          },
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Login',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(),
              ),
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: extraColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _isLoading
                      ? null
                      : () {
                          context
                              .read<LogInBloc>()
                              .add(LogInWithGoogleRequired());
                        },
                  icon: Image.asset(
                    'assets/logos/google_logo.png',
                    height: 24,
                  ),
                  label: Text(
                    'Continue with Google',
                    style: TextStyle(
                      color: extraColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
