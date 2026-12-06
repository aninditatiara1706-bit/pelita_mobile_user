import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../services/auth_service.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _oldPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _showOld = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _saving = false;

  static const purple = Color(0xFF9449B8);

  bool get hasMinLength => _newPassword.text.length >= 8;
  bool get hasLetter =>
      RegExp(r'[a-zA-Z]').hasMatch(_newPassword.text);
  bool get hasNumber =>
      RegExp(r'[0-9]').hasMatch(_newPassword.text);

  @override
  void initState() {
    super.initState();
    _newPassword.addListener(_refresh);
  }

  void _refresh() {
    setState(() {});
  }

  @override
  void dispose() {
    _newPassword.removeListener(_refresh);
    _oldPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  InputDecoration _decoration(
    String hint,
    bool visible,
    VoidCallback toggle,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: purple, width: 1.5),
      ),
      suffixIcon: IconButton(
        icon: Icon(
          visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: Colors.grey.shade600,
        ),
        onPressed: toggle,
      ),
    );
  }

  Widget _passwordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool visible,
    required VoidCallback toggle,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: !visible,
          autocorrect: false,
          enableSuggestions: false,
          decoration: _decoration(hint, visible, toggle),
          validator: validator,
        ),
      ],
    );
  }

  Widget _requirement(String text, bool valid) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            valid ? Icons.check_circle : Icons.circle_outlined,
            color: valid ? Colors.green : Colors.grey,
            size: 18,
          ),
          const SizedBox(width: 9),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: valid ? Colors.green.shade700 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  Future<void> _savePassword() async {
    if (!_formKey.currentState!.validate() || _saving) return;

    setState(() => _saving = true);

    try {
      // Sesuaikan path endpoint & nama field JSON dengan route backend kamu.
      final response = await AuthService.client
          .put(
            Uri.parse('${AuthService.baseUrl}/auth/change-password'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'currentPassword': _oldPassword.text,
              'newPassword': _newPassword.text,
              'confirmPassword': _confirmPassword.text,
            }),
          )
          .timeout(const Duration(seconds: 15));

      Map<String, dynamic> responseData = {};
      if (response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          responseData = decoded;
        }
      }

      final isSuccess = response.statusCode >= 200 &&
          response.statusCode < 300 &&
          (responseData['success'] == null || responseData['success'] == true);

      if (!isSuccess) {
        final pesanServer = (responseData['message'] ??
                responseData['error'] ??
                'Gagal mengubah kata sandi (${response.statusCode})')
            .toString();
        throw Exception(pesanServer);
      }

      if (!mounted) return;
      setState(() => _saving = false);

      final pesanBerhasil = (responseData['message'] ??
              'Kata sandi berhasil diperbarui.')
          .toString();

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 10),
              Text('Berhasil'),
            ],
          ),
          content: Text(pesanBerhasil),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context, true);
              },
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _saving = false);
      _showErrorSnackBar('Permintaan habis waktu. Silakan coba lagi.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final pesan = e.toString().replaceFirst('Exception: ', '');
      _showErrorSnackBar(pesan);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: AppBar(
        title: const Text(
          'Ubah Kata Sandi',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: purple,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Kartu Form
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _passwordField(
                          label: 'Kata Sandi Saat Ini',
                          hint: 'Masukkan kata sandi saat ini',
                          controller: _oldPassword,
                          visible: _showOld,
                          toggle: () => setState(
                            () => _showOld = !_showOld,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Kata sandi saat ini wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 22),
                        _passwordField(
                          label: 'Kata Sandi Baru',
                          hint: 'Masukkan kata sandi baru',
                          controller: _newPassword,
                          visible: _showNew,
                          toggle: () => setState(
                            () => _showNew = !_showNew,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Kata sandi baru wajib diisi';
                            }
                            if (!hasMinLength || !hasLetter || !hasNumber) {
                              return 'Kata sandi belum memenuhi persyaratan';
                            }
                            if (value == _oldPassword.text) {
                              return 'Harus berbeda dari kata sandi lama';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 22),
                        _passwordField(
                          label: 'Konfirmasi Kata Sandi Baru',
                          hint: 'Ulangi kata sandi baru',
                          controller: _confirmPassword,
                          visible: _showConfirm,
                          toggle: () => setState(
                            () => _showConfirm = !_showConfirm,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Konfirmasi wajib diisi';
                            }
                            if (value != _newPassword.text) {
                              return 'Konfirmasi kata sandi tidak cocok';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Indikator Keamanan
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EAF9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.shield_outlined, color: purple),
                            SizedBox(width: 8),
                            Text(
                              'Persyaratan Kata Sandi',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _requirement(
                          'Minimal 8 karakter',
                          hasMinLength,
                        ),
                        _requirement(
                          'Mengandung huruf',
                          hasLetter,
                        ),
                        _requirement(
                          'Mengandung angka',
                          hasNumber,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFF9148D8),
                          Color(0xFFE0468F),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _saving ? null : _savePassword,
                        child: Center(
                          child: Text(
                            _saving ? 'Memproses...' : 'Simpan Kata Sandi',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Gunakan kata sandi yang kuat dan jangan membagikannya kepada siapa pun.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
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