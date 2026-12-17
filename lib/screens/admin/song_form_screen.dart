import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:soche_fam/theme/app_theme.dart';
import '../../models/song.dart';
import '../../services/firestore_service.dart';

class SongFormScreen extends StatefulWidget {
  final Song? existingSong;

  const SongFormScreen({super.key, this.existingSong});

  @override
  State<SongFormScreen> createState() => _SongFormScreenState();
}

class _SongFormScreenState extends State<SongFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestore = FirestoreService();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _lyricsController = TextEditingController();

  bool isEditing = false;
  bool _isSaving = false;
  String? songId;

  @override
  void initState() {
    super.initState();
    if (widget.existingSong != null) {
      isEditing = true;
      final s = widget.existingSong!;
      songId = s.id;
      _titleController.text = s.title;
      _lyricsController.text = s.lyrics;
    }
  }

  InputDecoration _input(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF00674F)),
      alignLabelWithHint: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF00674F),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveSong() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final song = Song(
      id: songId ?? "",
      title: _titleController.text.trim(),
      lyrics: _lyricsController.text.trim(),
      createdAt: widget.existingSong?.createdAt ?? DateTime.now(),
    );

    if (isEditing) {
      await _firestore.updateSong(songId!, song);
      if (!mounted) return;
      _showSuccessSnackbar("Song updated successfully!");
    } else {
      await _firestore.addSong(song);
      if (!mounted) return;
      _showSuccessSnackbar("Song added successfully!");
    }

    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 750;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_left),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? "Edit Song Lyrics" : "Add New Song",
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: !isDesktop,
      ),
      body: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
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
                    Text(
                      isEditing
                          ? "Update hymn title or lyrics below"
                          : "Enter song details to publish to all member phones",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _titleController,
                      decoration: _input(
                        "Song Title (e.g., 21 - Amazing Grace)",
                        CupertinoIcons.music_note,
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _lyricsController,
                      maxLines: 14,
                      decoration: _input(
                        "Full Lyrics & Chorus",
                        CupertinoIcons.doc_text,
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveSong,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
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
                          isEditing ? "Update Song" : "Publish Song",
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
