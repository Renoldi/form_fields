import 'package:form_fields/form_fields.dart';
import 'package:material_ui/material_ui.dart';

/// Two examples of the error space and the error visibility callback.
///
/// 1. A single-line field. Its 20 dp error space is used only while the error
///    shows, and [FormFields.onErrorVisibilityChanged] reports that state.
/// 2. An error from the server, given through [FormFields.externalErrorText].
///    The app sets the gap to the next field from the same callback.
class ErrorSpaceExamplesPage extends StatefulWidget {
  const ErrorSpaceExamplesPage({super.key});

  @override
  State<ErrorSpaceExamplesPage> createState() => _ErrorSpaceExamplesPageState();
}

class _ErrorSpaceExamplesPageState extends State<ErrorSpaceExamplesPage> {
  final _formKey = GlobalKey<FormState>();
  bool _nameErrorShown = false;
  bool _emailErrorShown = false;
  String? _serverError;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionTitle('Contoh 1: ruang galat hanya saat galat tampil'),
            const Text(
              'Saat tidak ada galat, tidak ada ruang di bawah field. Kosongkan '
              'Nama lalu tekan Validasi: tinggi field bertambah 20 dp untuk '
              'pesan galat.',
            ),
            const SizedBox(height: 12),
            FormFields<String>(
              label: 'Nama',
              labelPosition: LabelPosition.top,
              isRequired: true,
              onChanged: (_) {},
              onErrorVisibilityChanged: (visible) =>
                  setState(() => _nameErrorShown = visible),
            ),
            const SizedBox(height: 8),
            Text('Galat tampil: ${_nameErrorShown ? 'ya' : 'tidak'}'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _formKey.currentState?.validate(),
              child: const Text('Validasi'),
            ),
            _sectionTitle('Contoh 2: galat dari server dan jarak antar field'),
            const Text(
              'Galat server dikirim lewat externalErrorText. Jarak ke field di '
              'bawahnya diatur app: 12 dp saat tidak ada galat, 0 dp saat galat '
              'tampil karena ruang galat sudah dipakai.',
            ),
            const SizedBox(height: 12),
            FormFields<String>(
              label: 'Email',
              formType: FormType.email,
              labelPosition: LabelPosition.top,
              externalErrorText: _serverError,
              onChanged: (_) {},
              onErrorVisibilityChanged: (visible) =>
                  setState(() => _emailErrorShown = visible),
            ),
            SizedBox(height: _emailErrorShown ? 0 : 12),
            FormFields<String>(
              label: 'Telepon',
              formType: FormType.phone,
              labelPosition: LabelPosition.top,
              onChanged: (_) {},
            ),
            const SizedBox(height: 8),
            Text(
              'Galat server: ${_serverError ?? 'tidak ada'}\n'
              'Galat email tampil: ${_emailErrorShown ? 'ya' : 'tidak'}',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () =>
                      setState(() => _serverError = 'Email sudah terdaftar'),
                  child: const Text('Kirim galat server'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => setState(() => _serverError = null),
                  child: const Text('Hapus galat'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    ),
  );
}
