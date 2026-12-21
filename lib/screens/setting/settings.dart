import 'package:budget_manager/blocs/change_password_bloc/change_password_bloc.dart';
import 'package:budget_manager/blocs/currency_bloc/currency_bloc.dart';
import 'package:budget_manager/blocs/theme_bloc/theme_bloc.dart';
import 'package:budget_manager/core/widget/user_avatar.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/about_app_screen.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/change_password_screen.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/currency_page.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/help_support_screen.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/logout_dialog.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/privacy_policy_screen.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/profile_page.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/terms_conditions_screen.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/theme_page.dart';
import 'package:budget_manager/screens/setting/widgets/section_title.dart';
import 'package:budget_manager/screens/setting/widgets/settings_profile_header.dart';
import 'package:budget_manager/screens/setting/widgets/settings_tile.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final themeState = context.watch<ThemeBloc>().state;
    final currencyState = context.watch<CurrencyBloc>().state;

    final themeSubtitle = themeState is LightThemeState ? 'Light' : 'Dark';
    final currencySubtitle = '${currencyState.name} (${currencyState.code})';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Settings',
                        style: TextStyle(
                          color: extraColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  sectionTitle('PROFILE', context),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const Profile()),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: extraColors.container,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: extraColors.border),
                        ),
                        child: Row(
                          children: [
                            const UserAvatar(radius: 28),
                            const SizedBox(width: 14),
                            const Expanded(child: SettingsProfileHeader()),
                            Icon(
                              Icons.arrow_forward_ios_outlined,
                              color: extraColors.fadeIconColor,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  sectionTitle('GENERAL', context),
                  const SizedBox(height: 10),
                  SettingsTile(
                    title: 'Theme',
                    subtitle: themeSubtitle,
                    icon: CupertinoIcons.sun_max_fill,
                    iconColor: const Color(0xFF7C3AED),
                    onTap: () async {
                      await showDialog(
                        context: context,
                        builder: (_) => const ThemePage(),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SettingsTile(
                    title: 'Currency',
                    subtitle: currencySubtitle,
                    icon: Icons.currency_rupee_rounded,
                    iconColor: const Color(0xFF10B981),
                    onTap: () async {
                      await showDialog(
                        context: context,
                        builder: (_) => const CurrencyPage(),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SettingsTile(
                    title: 'Notifications',
                    subtitle: 'Manage your notification preferences',
                    icon: Icons.notifications_none_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    onTap: () {
                      setState(() => _notificationsEnabled = !_notificationsEnabled);
                    },
                    trailing: Switch(
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() => _notificationsEnabled = value);
                      },
                    ),
                  ),
                  sectionTitle('ACCOUNT', context),
                  const SizedBox(height: 10),
                  SettingsTile(
                    title: 'Change Password',
                    subtitle: 'Update your account password',
                    icon: Icons.lock_outline,
                    iconColor: const Color(0xFF2563EB),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (ctx) => ChangePasswordBloc(
                              userRepository: ctx.read<UserRepository>(),
                            ),
                            child: const ChangePasswordScreen(),
                          ),
                        ),
                      );
                    },
                  ),
                  sectionTitle('ABOUT', context),
                  const SizedBox(height: 10),
                  SettingsTile(
                    title: 'Terms & Conditions',
                    subtitle: 'Review our terms and conditions',
                    icon: CupertinoIcons.doc_fill,
                    iconColor: const Color(0xFF7C3AED),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TermsConditionsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SettingsTile(
                    title: 'Help & Support',
                    subtitle: 'Get help and support',
                    icon: CupertinoIcons.question_circle,
                    iconColor: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HelpSupportScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SettingsTile(
                    title: 'Privacy Policy',
                    subtitle: 'View our privacy policy',
                    icon: Icons.privacy_tip_outlined,
                    iconColor: const Color(0xFF2563EB),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SettingsTile(
                    title: 'About App',
                    subtitle: 'Learn more about the app',
                    icon: Icons.info_outline,
                    iconColor: const Color(0xFFF59E0B),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AboutAppScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  SettingsTile(
                    title: 'Logout',
                    subtitle: 'Sign out of your account',
                    icon: CupertinoIcons.power,
                    iconColor: extraColors.error,
                    onTap: () => showLogoutDialog(context),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Personal Expense Tracker • v1.0.0',
                    style: TextStyle(
                      color: extraColors.fadeText,
                      fontSize: 12,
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
