import 'package:budget_manager/blocs/sign_up_bloc/sign_up_bloc.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _signUpRequired = false;

  bool _containsUpperCase = false;
  bool _containsLowerCase = false;
  bool _containsNumber = false;
  bool _containsSpecialChar = false;
  bool _contains8Length = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _updatePasswordChecks(String val) {
    setState(() {
      _containsUpperCase = val.contains(RegExp(r'[A-Z]'));
      _containsLowerCase = val.contains(RegExp(r'[a-z]'));
      _containsNumber = val.contains(RegExp(r'[0-9]'));
      _containsSpecialChar = val.contains(
        RegExp(r'[!@#$&*~`)%\-(_+=;:,.<>/?"[{\]}\|^]'),
      );
      _contains8Length = val.length >= 8;
    });
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;

    return BlocListener<SignUpBloc, SignUpState>(
      listener: (context, state) {
        if (state is SignUpSuccess) {
          setState(() => _signUpRequired = false);
        } else if (state is SignUpProcess) {
          setState(() => _signUpRequired = true);
        } else if (state is SignUpFailure) {
          setState(() => _signUpRequired = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: extraColors.error,
            ),
          );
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
                controller: _nameController,
                enabled: !_signUpRequired,
                style: TextStyle(color: extraColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  filled: true,
                  fillColor: extraColors.filledColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  prefixIcon: Icon(
                    CupertinoIcons.person_fill,
                    color: extraColors.fadeIconColor,
                  ),
                ),
                validator: (val) {
                  final text = val?.trim() ?? '';
                  if (text.isEmpty) return 'Please enter your name';
                  if (text.length > 50) return 'Name is too long';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                enabled: !_signUpRequired,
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
                ),
                validator: (val) {
                  final text = val?.trim() ?? '';
                  if (text.isEmpty) return 'Please enter your email';
                  if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,}$')
                      .hasMatch(text)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                enabled: !_signUpRequired,
                obscureText: _obscurePassword,
                onChanged: _updatePasswordChecks,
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
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    icon: Icon(
                      _obscurePassword
                          ? CupertinoIcons.eye_fill
                          : CupertinoIcons.eye_slash_fill,
                      color: extraColors.fadeIconColor,
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (!(_containsUpperCase &&
                      _containsLowerCase &&
                      _containsNumber &&
                      _containsSpecialChar &&
                      _contains8Length)) {
                    return 'Password does not meet all requirements';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  _RequirementText('1 uppercase', _containsUpperCase, extraColors),
                  _RequirementText('1 lowercase', _containsLowerCase, extraColors),
                  _RequirementText('1 number', _containsNumber, extraColors),
                  _RequirementText(
                    '1 special char',
                    _containsSpecialChar,
                    extraColors,
                  ),
                  _RequirementText('8+ chars', _contains8Length, extraColors),
                ],
              ),
              const SizedBox(height: 18),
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
                    onPressed: _signUpRequired
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              final myUser = MyUser.empty.copyWith(
                                email: _emailController.text.trim(),
                                name: _nameController.text.trim(),
                              );
                              context.read<SignUpBloc>().add(
                                    SignUpRequired(
                                      user: myUser,
                                      password: _passwordController.text,
                                    ),
                                  );
                            }
                          },
                    child: _signUpRequired
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppTheme.onBrandGradient(context),
                            ),
                          )
                        : Text(
                            'Create Account',
                            style: TextStyle(
                              color: AppTheme.onBrandGradient(context),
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
      ),
    );
  }
}

class _RequirementText extends StatelessWidget {
  final String label;
  final bool met;
  final AppExtraColors extraColors;

  const _RequirementText(this.label, this.met, this.extraColors);

  @override
  Widget build(BuildContext context) {
    return Text(
      '${met ? "✓" : "•"} $label',
      style: TextStyle(
        fontSize: 12,
        color: met ? extraColors.success : extraColors.fadeText,
        fontWeight: met ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
