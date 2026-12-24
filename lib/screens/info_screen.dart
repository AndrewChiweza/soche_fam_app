import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:soche_fam/theme/app_theme.dart';
import 'package:soche_fam/theme/theme_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  void shareApp() {
    Share.share(
      '🎶 *SOCHE FAM Songs App* 🎶\n\n'
      'Tap the link download the latest Android app directly:\n'
      'https://github.com/AndrewChiweza/soche_fam_app/releases/latest/download/Soche_Fam.apk\n\n'
      'Be blessed!',
      subject: 'SOCHE FAM App',
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          /// 🔰 SLIVER APP BAR
          SliverAppBar(
            scrolledUnderElevation: 0.0,
            pinned: true,
            expandedHeight: 100,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                final top = constraints.biggest.height;
                final collapseFactor =
                    ((top - kToolbarHeight) / (100 - kToolbarHeight)).clamp(
                      0.0,
                      1.0,
                    );

                return Stack(
                  children: [
                    FlexibleSpaceBar(
                      titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                      title: Text("About"),
                      centerTitle: false,
                    ),
                    Positioned(
                      left: 20,
                      bottom: 10,
                      child: Opacity(
                        opacity: collapseFactor,
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.moss,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusPill,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          /// 📜 CONTENT
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.space16,
              vertical: AppTheme.space16,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Framed App Brand Header Card
                Column(
                  children: [
                    Image.asset('images/ic_launcher.png', fit: BoxFit.contain),
                    const SizedBox(height: AppTheme.space16),
                    Text(
                      'SOCHE FAM SONGS APP',
                      style: textTheme.titleMedium?.copyWith(
                        letterSpacing: 0.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppTheme.space8),
                    //VERSIONING
                    FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snapshot) {
                        final versionText = snapshot.hasData
                            ? "Version ${snapshot.data!.version}"
                            : "Version v1.0.0-beta.1";

                        return Text(
                          versionText,
                          style: textTheme.bodySmall?.copyWith(
                            color: isDark ? AppTheme.mint : AppTheme.mossDark,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: AppTheme.space24),

                // Section Label
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppTheme.space8,
                    bottom: AppTheme.space8,
                  ),
                  child: Text(
                    "Get More Info",
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),

                // Actions & Settings Card
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.07)
                          : AppTheme.ink.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Column(
                    children: [
                      _infoTile(
                        context: context,
                        icon: const FaIcon(FontAwesomeIcons.github),
                        title: "View source code",
                        onTap: () =>
                            _launch("https://github.com/AndrewChiweza"),
                      ),
                      _divider(context),
                      _infoTile(
                        context: context,
                        icon: FaIcon(FontAwesomeIcons.facebook),
                        iconColor: const Color(0xFF1877F2),
                        title: "Soche Future Adventist Men Page",
                        onTap: () => _launch(
                          "https://www.facebook.com/p/Soche-Future-Adventist-Men-61560005043805/",
                        ),
                      ),
                      _divider(context),
                      _infoTile(
                        context: context,
                        icon: FaIcon(FontAwesomeIcons.shareNodes),
                        title: "Share this app",
                        onTap: shareApp,
                      ),
                      _divider(context),
                      _infoTile(
                        context: context,
                        icon: FaIcon(FontAwesomeIcons.envelope),
                        iconColor: isDark ? AppTheme.mint : AppTheme.mossDark,
                        title: "Help or Feedback",
                        onTap: () async {
                          final email = Uri.encodeComponent(
                            "andrewchiwz@gmail.com",
                          );
                          final subject = Uri.encodeComponent(
                            "SOCHE FAM songs App feedback",
                          );
                          final body = Uri.encodeComponent(
                            "Hi Andrew, I have this feedback on Soche Fam Songs app:... ",
                          );
                          final Uri mail = Uri.parse(
                            "mailto:$email?subject=$subject&body=$body",
                          );

                          if (await canLaunchUrl(mail)) {
                            await launchUrl(
                              mail,
                              mode: LaunchMode.externalApplication,
                            );
                          } else {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Could not open email app'),
                              ),
                            );
                          }
                        },
                      ),
                      _divider(context),
                      Consumer<ThemeProvider>(
                        builder: (context, themeProvider, child) {
                          return SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.space16,
                              vertical: AppTheme.space4,
                            ),
                            secondary: Icon(
                              themeProvider.isDark
                                  ? CupertinoIcons.moon_circle
                                  : CupertinoIcons.sun_max,
                              size: 20,
                              color: isDark ? AppTheme.mint : AppTheme.mossDark,
                            ),
                            title: Text(
                              "Dark Mode",
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              themeProvider.isDark
                                  ? "Dark theme enabled"
                                  : "Light theme enabled",
                              style: textTheme.bodySmall,
                            ),
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppTheme.moss,
                            value: themeProvider.isDark,
                            onChanged: (value) =>
                                themeProvider.toggleTheme(value),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.space24),
                // Dedication Card
                Column(
                  children: [
                    Icon(
                      CupertinoIcons.heart_fill,
                      color: const Color.fromARGB(255, 216, 13, 13),
                      size: 22,
                    ),
                    const SizedBox(height: AppTheme.space12),
                    Text(
                      "This app was made with love by Andrew Chiweza, a member of Soche Future Adventist Men, with gratitude.\n\n"
                      "May God bless you as you are ministering through singing.\n\n"
                      "Please consider leaving a review in the Help or feedback, it helps more than you can imagine.",
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        height: 1.5,
                        color: isDark ? AppTheme.darkTextPrimary : AppTheme.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 50),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- CUSTOM WIDGETS ---------------- //
  Widget _divider(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: 62,
    color: Theme.of(context).dividerColor,
  );
  Widget _infoTile({
    required BuildContext context,
    required Widget icon,
    required String title,
    String? subtitle,
    Color? iconColor,
    Color? iconBg,
    required VoidCallback onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space16,
        vertical: AppTheme.space4,
      ),
      leading: IconTheme(
        data: IconThemeData(
          size: 20,
          color: iconColor ?? (isDark ? AppTheme.mint : AppTheme.mossDark),
        ),
        child: icon,
      ),
      title: Text(
        title,
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: textTheme.bodySmall)
          : null,
      trailing: Icon(
        CupertinoIcons.chevron_forward,
        size: 16,
        color: textTheme.bodySmall?.color,
      ),
      onTap: onTap,
    );
  }
}
