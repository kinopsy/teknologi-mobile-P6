import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/camera.dart';
import '../services/location.dart';
import '../services/database.dart';
import 'history.dart';

const _ink = Color.fromARGB(255, 26, 26, 46);
const _rust = Color.fromARGB(255, 212, 95, 60);
const _stone = Color.fromARGB(255, 240, 236, 230);
const _slate = Color.fromARGB(255, 107, 114, 128);
const _green = Color.fromARGB(255, 45, 106, 79);
const _white = Colors.white;

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  File? _imageFile;
  Position? _position;
  bool _loadingGPS = false;
  bool _submitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontSize: 13)),
        backgroundColor: isError ? Colors.redAccent : _green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: _white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: _ink),
              title: const Text('Ambil Foto',
                  style: TextStyle(fontSize: 14, color: _ink)),
              onTap: () async {
                Navigator.pop(context);
                try {
                  final file = await CameraService.takePicture();
                  if (file != null) setState(() => _imageFile = file);
                } catch (e) {
                  _showSnack(e.toString(), isError: true);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: _ink),
              title: const Text('Pilih dari Galeri',
                  style: TextStyle(fontSize: 14, color: _ink)),
              onTap: () async {
                Navigator.pop(context);
                try {
                  final file = await CameraService.pickFromGallery();
                  if (file != null) setState(() => _imageFile = file);
                } catch (e) {
                  _showSnack(e.toString(), isError: true);
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _getLocation() async {
    setState(() => _loadingGPS = true);
    try {
      final pos = await LocationService.getCurrentLocation();
      setState(() => _position = pos);
      _showSnack('Koordinat berhasil diambil');
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      setState(() => _loadingGPS = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_position == null) {
      _showSnack('Ambil koordinat GPS terlebih dahulu', isError: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      final report = Report(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        latitude: _position!.latitude,
        longitude: _position!.longitude,
        imagePath: _imageFile?.path,
        createdAt: DateTime.now(),
      );
      await DatabaseHelper.insertReport(report);
      _showSnack('Laporan berhasil disimpan');
      _reset();
    } catch (e) {
      _showSnack('Gagal menyimpan: $e', isError: true);
    } finally {
      setState(() => _submitting = false);
    }
  }

  void _reset() {
    _formKey.currentState?.reset();
    _titleCtrl.clear();
    _descCtrl.clear();
    setState(() {
      _imageFile = null;
      _position = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _stone,
      appBar: AppBar(
        backgroundColor: _ink,
        foregroundColor: _white,
        elevation: 0,
        title: const Text(
          'Pelaporan Lapangan',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryPage()),
            ),
            icon: const Icon(Icons.list_alt_outlined, color: _white, size: 18),
            label: const Text('Riwayat',
                style: TextStyle(color: _white, fontSize: 13)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('DETAIL LAPORAN'),
              const SizedBox(height: 10),
              _textField(
                controller: _titleCtrl,
                label: 'Judul Laporan',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              _textField(
                controller: _descCtrl,
                label: 'Deskripsi Kejadian',
                maxLines: 4,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Deskripsi wajib diisi' : null,
              ),
              const SizedBox(height: 28),
              _label('BUKTI & LOKASI'),
              const SizedBox(height: 10),
              _PhotoCard(imageFile: _imageFile, onTap: _pickPhoto),
              const SizedBox(height: 12),
              _GpsCard(
                  position: _position,
                  loading: _loadingGPS,
                  onTap: _getLocation),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: _white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    textStyle: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: _white),
                        )
                      : const Text('Kirim Laporan'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _reset,
                  child: const Text('Reset Form',
                      style: TextStyle(color: _slate, fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
          color: _slate,
        ),
      );

  Widget _textField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _slate, fontSize: 13),
        filled: true,
        fillColor: _white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _rust, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  final File? imageFile;
  final VoidCallback onTap;
  const _PhotoCard({required this.imageFile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        clipBehavior: Clip.antiAlias,
        child: imageFile != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(imageFile!, fit: BoxFit.cover),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_outlined, color: _white, size: 12),
                          SizedBox(width: 4),
                          Text('Ganti Foto',
                              style: TextStyle(color: _white, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt_outlined,
                      size: 32, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text('Tambah Foto Bukti',
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('Kamera atau galeri',
                      style: TextStyle(
                          color: Colors.grey.shade400, fontSize: 11)),
                ],
              ),
      ),
    );
  }
}

class _GpsCard extends StatelessWidget {
  final Position? position;
  final bool loading;
  final VoidCallback onTap;
  const _GpsCard(
      {required this.position, required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasPos = position != null;
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: hasPos ? _green.withOpacity(0.06) : _white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasPos ? _green.withOpacity(0.35) : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: hasPos ? _green.withOpacity(0.12) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: loading
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: _green),
                    )
                  : Icon(
                      hasPos ? Icons.location_on : Icons.location_searching,
                      color: hasPos ? _green : Colors.grey.shade400,
                      size: 20,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: hasPos
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Koordinat diambil',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _green)),
                        const SizedBox(height: 2),
                        Text(
                          '${position!.latitude.toStringAsFixed(5)}, ${position!.longitude.toStringAsFixed(5)}',
                          style: const TextStyle(
                              fontSize: 11.5, color: _slate),
                        ),
                      ],
                    )
                  : const Text('Ambil Koordinat GPS',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _ink)),
            ),
            Icon(
              hasPos ? Icons.check_circle_outline : Icons.chevron_right,
              color: hasPos ? _green : Colors.grey.shade400,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}