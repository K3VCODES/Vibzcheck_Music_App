import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/firestore_service.dart';

class JoinPlaylistScreen extends StatefulWidget {
  const JoinPlaylistScreen({super.key});

  static const routeName = '/join-playlist';

  @override
  State<JoinPlaylistScreen> createState() => _JoinPlaylistScreenState();
}

class _JoinPlaylistScreenState extends State<JoinPlaylistScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final service = context.read<FirestoreService>();
    setState(() => _loading = true);
    try {
      final success = await service.joinPlaylistByCode(
        code: _codeController.text.trim(),
        user: user,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? 'Joined playlist!' : 'No playlist found with that code',
            ),
          ),
        );
        if (success) Navigator.of(context).pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to join: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join Playlist')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: 'Playlist code'),
                textCapitalization: TextCapitalization.characters,
                validator: (value) => value == null || value.length < 4
                    ? 'Enter a valid code'
                    : null,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _join,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Join'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
