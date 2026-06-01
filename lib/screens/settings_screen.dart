import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _emailNotifications = true;
  bool _whatsappNotifications = true;

  void _showEditProfile(BuildContext context) {
    final state = context.read<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;

    final nameCtrl = TextEditingController(text: state.profileName);
    final emailCtrl = TextEditingController(text: state.profileEmail);
    final roleCtrl = TextEditingController(text: state.profileRole);
    bool saving = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setSt) => Dialog(
          backgroundColor: cardBg,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Edit Profile',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: textColor)),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(dialogCtx),
                      ),
                    ],
                  ),
                ),
                Divider(color: borderColor, height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _settingsField('Full Name', nameCtrl),
                        const SizedBox(height: 16),
                        _settingsField('Email', emailCtrl,
                            type: TextInputType.emailAddress),
                        const SizedBox(height: 16),
                        _settingsField('Role / Title', roleCtrl),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                ),
                                onPressed: () => Navigator.pop(dialogCtx),
                                child: Text('Cancel',
                                    style: TextStyle(color: textColor)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DecoratedBox(
                                decoration:
                                    AppTheme.gradientDecoration(radius: 12),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                  ),
                                  onPressed: saving
                                      ? null
                                      : () async {
                                          setSt(() => saving = true);
                                          await state.updateProfile(
                                            name: nameCtrl.text.trim(),
                                            email: emailCtrl.text.trim(),
                                            role: roleCtrl.text.trim(),
                                          );
                                          if (dialogCtx.mounted) {
                                            Navigator.pop(dialogCtx);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                                    const SnackBar(
                                              content:
                                                  Text('Profile updated'),
                                              behavior: SnackBarBehavior
                                                  .floating,
                                            ));
                                          }
                                        },
                                  child: saving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2))
                                      : const Text('Save',
                                          style: TextStyle(
                                              color: Colors.white)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      nameCtrl.dispose();
      emailCtrl.dispose();
      roleCtrl.dispose();
    });
  }

  Widget _settingsField(String label, TextEditingController ctrl,
      {TextInputType type = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(hintText: label),
        ),
      ],
    );
  }

  void _onSettingsTap(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title — coming soon'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final muted = AppTheme.textSecondary;
    final secBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

    final sections = [
      (
        title: 'Account',
        items: [
          (Icons.person_outline_rounded, 'Profile Settings',
              'Update your personal information'),
          (Icons.lock_outline_rounded, 'Security',
              'Password and authentication'),
          (Icons.credit_card_outlined, 'Billing',
              'Manage subscription and payments'),
        ]
      ),
      (
        title: 'Preferences',
        items: [
          (Icons.notifications_none_rounded, 'Notifications',
              'Manage your notification settings'),
          (Icons.language_rounded, 'Language', 'English (India)'),
        ]
      ),
      (
        title: 'Support',
        items: [
          (Icons.help_outline_rounded, 'Help & Support',
              'Get help and contact support'),
        ]
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Settings',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: textColor)),
              Text('Manage your account and preferences',
                  style: TextStyle(color: muted, fontSize: 14)),
              const SizedBox(height: 24),

              // Profile Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: AppTheme.gradientDecoration(radius: 36),
                      child: Center(
                        child: Text(state.profileInitials,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 24)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              state.profileName.isNotEmpty
                                  ? state.profileName
                                  : 'Your Name',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: textColor)),
                          Text(
                              state.profileEmail.isNotEmpty
                                  ? state.profileEmail
                                  : 'your@email.com',
                              style: TextStyle(color: muted, fontSize: 13)),
                          if (state.profileRole.isNotEmpty)
                            Text(state.profileRole,
                                style:
                                    TextStyle(color: muted, fontSize: 12)),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                      ),
                      onPressed: () => _showEditProfile(context),
                      child: Text('Edit',
                          style: TextStyle(color: textColor, fontSize: 13)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Dark Mode Toggle
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Appearance',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: textColor)),
                          Text('${isDark ? 'Dark' : 'Light'} mode',
                              style: TextStyle(
                                  fontSize: 12, color: muted)),
                        ],
                      ),
                    ),
                    _Toggle(
                      value: isDark,
                      onChanged: (_) => state.toggleDarkMode(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notifications Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Notifications',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: textColor)),
                    const SizedBox(height: 16),
                    _NotifRow(
                      title: 'Push Notifications',
                      subtitle: 'Receive notifications on your device',
                      value: _notifications,
                      borderColor: borderColor,
                      textColor: textColor,
                      muted: muted,
                      onChanged: (v) => setState(() => _notifications = v),
                    ),
                    _NotifRow(
                      title: 'Email Notifications',
                      subtitle: 'Get updates via email',
                      value: _emailNotifications,
                      borderColor: borderColor,
                      textColor: textColor,
                      muted: muted,
                      onChanged: (v) =>
                          setState(() => _emailNotifications = v),
                    ),
                    _NotifRow(
                      title: 'WhatsApp Notifications',
                      subtitle: 'Receive reminders on WhatsApp',
                      value: _whatsappNotifications,
                      borderColor: borderColor,
                      textColor: textColor,
                      muted: muted,
                      isLast: true,
                      onChanged: (v) =>
                          setState(() => _whatsappNotifications = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Settings Sections
              ...sections.map((section) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                          child: Text(section.title,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: textColor)),
                        ),
                        ...section.items.map((item) {
                          return ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: secBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(item.$1,
                                  size: 20, color: textColor),
                            ),
                            title: Text(item.$2,
                                style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14)),
                            subtitle: Text(item.$3,
                                style: TextStyle(
                                    color: muted, fontSize: 12)),
                            trailing: Icon(
                                Icons.chevron_right_rounded,
                                color: muted),
                            onTap: () => _onSettingsTap(context, item.$2),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }),

              // Logout
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    side: const BorderSide(
                        color: Color(0xFFFECACA), width: 1.5),
                    backgroundColor: isDark
                        ? const Color(0xFFEF4444).withValues(alpha: 0.1)
                        : const Color(0xFFFEF2F2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => state.logout(),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Logout',
                      style: TextStyle(fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(height: 24),

              // App Info
              Center(
                child: Column(
                  children: [
                    Text('CoolCare v1.0.0',
                        style: TextStyle(fontSize: 13, color: muted)),
                    const SizedBox(height: 4),
                    Text('© 2024 CoolCare. All rights reserved.',
                        style: TextStyle(fontSize: 12, color: muted)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _Toggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 26,
        decoration: BoxDecoration(
          gradient: value
              ? const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryDark],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: value ? null : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(13),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotifRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final Color borderColor;
  final Color textColor;
  final Color muted;
  final bool isLast;
  final ValueChanged<bool> onChanged;

  const _NotifRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.borderColor,
    required this.textColor,
    required this.muted,
    required this.onChanged,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: textColor)),
                    Text(subtitle,
                        style: TextStyle(fontSize: 12, color: muted)),
                  ],
                ),
              ),
              _Toggle(value: value, onChanged: onChanged),
            ],
          ),
        ),
        if (!isLast) Divider(color: borderColor, height: 0),
      ],
    );
  }
}
