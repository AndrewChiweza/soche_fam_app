import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:soche_fam/components/app_snack_bar.dart';
import '../../providers/admins_provider.dart';
import '../../models/admin_user.dart';
import 'admin_admin_form_screen.dart';

class AdminManageAdminsScreen extends StatelessWidget {
  const AdminManageAdminsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminsProvider>();
    final bool isDesktop = MediaQuery.of(context).size.width >= 850;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_left),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Manage Admin Users",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: !isDesktop,
      ),
      floatingActionButton: provider.currentAdmin?.isChair == true
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF00674F),
              foregroundColor: Colors.white,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminAdminFormScreen(),
                  ),
                );
              },
              icon: const Icon(CupertinoIcons.person_add),
              label: const Text(
                "New Admin",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: StreamBuilder<List<AdminUser>>(
            stream: provider.streamAdmins(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text("Error fetching records: ${snapshot.error}"),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting ||
                  !snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00674F)),
                );
              }

              final admins = snapshot.data!;
              final current = provider.currentAdmin;

              if (current == null) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF00674F)),
                      SizedBox(height: 12),
                      Text("Verifying authorization profile..."),
                    ],
                  ),
                );
              }

              if (admins.isEmpty) {
                return const Center(
                  child: Text(
                    "No admins yet",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                );
              }

              if (isDesktop) {
                return GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 80),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 14,
                    childAspectRatio: 3.4,
                  ),
                  itemCount: admins.length,
                  itemBuilder: (_, i) =>
                      _buildAdminCard(context, admins[i], current),
                );
              }

              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                itemCount: admins.length,
                itemBuilder: (_, i) =>
                    _buildAdminCard(context, admins[i], current),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAdminCard(
    BuildContext context,
    AdminUser admin,
    AdminUser current,
  ) {
    final canEdit = current.isChair || admin.id == current.id;
    final String initial = admin.name.isNotEmpty
        ? admin.name[0].toUpperCase()
        : 'A';
    final Color roleColor = admin.isChair
        ? Colors.amber.shade800
        : admin.isMusicDirector
        ? Colors.blue.shade700
        : Colors.teal.shade700;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: ListTile(
          enabled: canEdit,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor: roleColor.withValues(alpha: 0.14),
            child: Text(
              initial,
              style: TextStyle(color: roleColor, fontWeight: FontWeight.bold),
            ),
          ),
          title: Text(
            admin.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            admin.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: roleColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  admin.isChair
                      ? "Chair"
                      : admin.isMusicDirector
                      ? "Music"
                      : "Treasurer",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              if (current.isChair && admin.id != current.id) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: "Remove Admin",
                  icon: const Icon(
                    CupertinoIcons.trash,
                    color: Colors.redAccent,
                  ),
                  onPressed: () async {
                    final confirmDelete = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Remove Admin"),
                        content: Text(
                          "Are you sure you want to delete ${admin.name} from the administrator registry?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text(
                              "Delete",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirmDelete == true && context.mounted) {
                      final error = await context
                          .read<AdminsProvider>()
                          .deleteAdmin(admin.id);
                      if (!context.mounted) return;
                      if (error != null) {
                        AppSnackBar.showError(context, error);
                      } else {
                        AppSnackBar.showSuccess(
                          context,
                          "Admin profile removed successfully.",
                        );
                      }
                    }
                  },
                ),
              ],
            ],
          ),
          onTap: canEdit
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminAdminFormScreen(admin: admin),
                    ),
                  );
                }
              : null,
        ),
      ),
    );
  }
}
