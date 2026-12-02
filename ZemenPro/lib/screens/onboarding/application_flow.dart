import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../widgets/pro_ui.dart';
import '../../main.dart';

class ApplicationFlowScreen extends StatefulWidget {
  const ApplicationFlowScreen({super.key, required this.role});
  final PartnerRole role;

  @override
  State<ApplicationFlowScreen> createState() => _ApplicationFlowScreenState();
}

class _ApplicationFlowScreenState extends State<ApplicationFlowScreen> {
  late PartnerApplication _app;
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _area;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    final store = ProStore.instance;
    final existing = store.application;
    _app = existing != null && existing.role == widget.role
        ? existing
        : store.startApplication(widget.role);
    _name = TextEditingController(text: _app.name);
    _phone = TextEditingController(text: _app.phone);
    _area = TextEditingController(text: _app.area);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _area.dispose();
    super.dispose();
  }

  void _sync() {
    _app
      ..name = _name.text.trim()
      ..phone = _phone.text.trim()
      ..area = _area.text.trim();
  }

  bool get _detailsValid =>
      _name.text.trim().length > 2 &&
      _phone.text.trim().length >= 9 &&
      _area.text.trim().isNotEmpty;

  bool get _documentsValid =>
      _app.documents.every((d) => d.state == DocumentState.valid);

  void _next() {
    _sync();
    if (_step == 0 && !_detailsValid) {
      proSnack(context, 'Add your name, phone number and area.', error: true);
      return;
    }
    if (_step == 1 && !_documentsValid) {
      proSnack(context, 'Upload every required document to continue.',
          error: true);
      return;
    }
    ProStore.instance.updateApplication(_app);
    if (_step < 2) {
      setState(() => _step++);
    }
  }

  Future<void> _submit() async {
    _sync();
    if (!_app.canSubmit) {
      proSnack(context, 'Complete your details and upload every document.',
          error: true);
      return;
    }
    await ProStore.instance.updateApplication(_app);
    await ProStore.instance.submitApplication();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const ApplicationStatusScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Your details', 'Required documents', 'Review & submit'];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            _sync();
            ProStore.instance.updateApplication(_app);
            Navigator.pop(context);
          },
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(
          '${widget.role.label} application',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_step + 1) / 3,
            minHeight: 4,
            backgroundColor: ProColors.primarySoft,
            color: ProColors.primary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text(
            'STEP ${_step + 1} OF 3',
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w800,
              color: ProColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            titles[_step],
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _step == 0
                ? 'Tell us who you are and where you operate.'
                : _step == 1
                    ? 'Upload clear photos or PDFs. This demo simulates the upload.'
                    : 'Check everything before sending it to the ZemenGo team.',
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: ProColors.muted,
            ),
          ),
          const SizedBox(height: 22),
          if (_step == 0) _detailsStep(),
          if (_step == 1) _documentsStep(),
          if (_step == 2) _reviewStep(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              if (_step > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _step--),
                    child: const Text('Back'),
                  ),
                ),
              if (_step > 0) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _step == 2 ? _submit : _next,
                  child: Text(_step == 2 ? 'Submit application' : 'Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailsStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProDemoNotice(
            text: 'Demo application · Tap Fill demo to prefill sample details.',
            trailing: TextButton(
              onPressed: () {
                setState(() {
                  if (widget.role == PartnerRole.driver) {
                    _name.text = 'Dawit Bekele';
                    _phone.text = '0911456789';
                    _area.text = 'Bole, Addis Ababa';
                  } else {
                    _name.text = 'Abyssinia Kitchen';
                    _phone.text = '0911887766';
                    _area.text = 'Kazanchis, Addis Ababa';
                  }
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: ProColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 34),
              ),
              child: const Text(
                'Fill demo',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: widget.role == PartnerRole.driver
                  ? 'Full name'
                  : 'Restaurant name',
              hintText: 'As shown on your ID',
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Phone number',
              hintText: '09… or 07…',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _area,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: widget.role == PartnerRole.driver
                  ? 'Operating area'
                  : 'Restaurant address',
              hintText: 'e.g. Bole, Addis Ababa',
              prefixIcon: const Icon(Icons.place_outlined),
            ),
          ),
          if (widget.role == PartnerRole.driver) ...[
            const SizedBox(height: 20),
            const Text(
              'Vehicle type',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...VehicleKind.values.map(
              (kind) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => setState(() => _app.vehicle = kind),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _app.vehicle == kind
                          ? ProColors.primarySoft
                          : ProColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _app.vehicle == kind
                            ? ProColors.primary
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: ProPhoto(
                            kind.asset,
                            width: 56,
                            height: 42,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                kind.label,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                kind.hint,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: ProColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_app.vehicle == kind)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: ProColors.primary,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );

  Widget _documentsStep() => Column(
        children: [
          ProDemoNotice(
            text:
                '${_app.documents.where((d) => d.state == DocumentState.valid).length}'
                ' of ${_app.documents.length} uploaded · Simulated PDF/image upload.',
            trailing: TextButton(
              onPressed: () {
                setState(() {
                  for (final doc in _app.documents) {
                    doc.state = DocumentState.valid;
                    doc.expires = '12 months';
                  }
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: ProColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 34),
              ),
              child: const Text(
                'Upload all',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ..._app.documents.map(
            (doc) {
              final uploaded = doc.state == DocumentState.valid;
              final sampleFile =
                  '${doc.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}.pdf';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ProCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: uploaded
                              ? ProColors.emeraldSoft
                              : ProColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          uploaded
                              ? Icons.check_circle_rounded
                              : Icons.description_outlined,
                          size: 20,
                          color:
                              uploaded ? ProColors.emerald : ProColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              uploaded
                                  ? '$sampleFile · valid 12 months'
                                  : 'Required · PDF or photo',
                              style: TextStyle(
                                fontSize: 11,
                                color: uploaded
                                    ? ProColors.emerald
                                    : ProColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      uploaded
                          ? OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  doc.state = DocumentState.valid;
                                  doc.expires = '12 months';
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                side: const BorderSide(
                                  color: ProColors.emerald,
                                ),
                                foregroundColor: ProColors.emerald,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 15),
                              label: const Text('Replace'),
                            )
                          : FilledButton.icon(
                              onPressed: () {
                                setState(() {
                                  doc.state = DocumentState.valid;
                                  doc.expires = '12 months';
                                });
                              },
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              icon: const Icon(
                                Icons.cloud_upload_outlined,
                                size: 15,
                              ),
                              label: const Text('Upload'),
                            ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );

  Widget _reviewStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProCard(
            child: Column(
              children: [
                _reviewRow('Applying as', widget.role.label),
                _reviewRow('Name', _app.name),
                _reviewRow('Phone', _app.phone),
                _reviewRow(
                  widget.role == PartnerRole.driver ? 'Area' : 'Address',
                  _app.area,
                ),
                if (widget.role == PartnerRole.driver)
                  _reviewRow('Vehicle', _app.vehicle.label),
                _reviewRow(
                  'Documents',
                  '${_app.documents.length} uploaded',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ProCard(
            color: ProColors.emeraldSoft,
            border: false,
            child: Row(
              children: [
                const Icon(Icons.verified_user_outlined,
                    color: ProColors.emerald, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'The ZemenGo team reviews new partners within 1–2 working days. '
                    'You will see every status change on this screen.',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: ProColors.emerald.withValues(alpha: .9),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'By submitting you confirm the documents are genuine and that you '
            'will follow ZemenGo service and safety rules.',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.5,
              color: ProColors.muted,
            ),
          ),
        ],
      );

  Widget _reviewRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 92,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: ProColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value.isEmpty ? '—' : value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
}

class ApplicationStatusScreen extends StatelessWidget {
  const ApplicationStatusScreen({super.key, this.application});
  final PartnerApplication? application;

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final app = application ?? store.application;
    if (app == null) {
      return const Scaffold(body: Center(child: Text('No application found')));
    }
    final submitted = app.submittedAt;
    final isDraft = app.status == PartnerStatus.draft;
    final canEdit = isDraft || app.status == PartnerStatus.corrections;
    final steps = [
      ('Submitted', 'Documents received', submitted != null),
      ('Second review', 'Compliance checks', app.status.index >=
          PartnerStatus.secondReview.index),
      ('Decision', 'Approved or corrections', app.status ==
          PartnerStatus.approved),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${app.role.label} application',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          ProCard(
            color: app.status == PartnerStatus.approved
                ? ProColors.emeraldSoft
                : ProColors.primarySoft,
            border: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: app.status == PartnerStatus.approved
                            ? ProColors.emerald
                            : ProColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        app.status == PartnerStatus.approved
                            ? Icons.verified_rounded
                            : Icons.hourglass_top_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.status == PartnerStatus.approved
                                ? 'You are approved'
                                : 'Application ${app.status.label.toLowerCase()}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            submitted == null
                                ? 'Draft'
                                : 'Submitted ${proDate(submitted)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: ProColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  switch (app.status) {
                    PartnerStatus.draft =>
                      'Finish your details and upload every document, then '
                          'submit your application.',
                    PartnerStatus.corrections =>
                      'Our team needs a correction. Review your documents and '
                          'submit again.',
                    PartnerStatus.rejected =>
                      'This application was not approved. Contact ZemenGo '
                          'support for the next step.',
                    PartnerStatus.approved =>
                      'Your partner account is active. You can keep using this '
                          'demo workspace.',
                    _ =>
                      'Our team is checking your details. You can keep using '
                          'the demo workspace while you wait.',
                  },
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: ProColors.muted,
                  ),
                ),
                if (app.note.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 15,
                          color: ProColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            app.note,
                            style: const TextStyle(
                              fontSize: 10.5,
                              height: 1.4,
                              color: ProColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          const ProSectionTitle('Review progress'),
          ProCard(
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: steps[i].$3
                                  ? ProColors.emerald
                                  : ProColors.canvas,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              steps[i].$3
                                  ? Icons.check_rounded
                                  : Icons.circle_outlined,
                              size: 13,
                              color: steps[i].$3
                                  ? Colors.white
                                  : ProColors.muted,
                            ),
                          ),
                          if (i < steps.length - 1)
                            Container(
                              width: 2,
                              height: 34,
                              color: steps[i].$3
                                  ? ProColors.emeraldSoft
                                  : ProColors.canvas,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                steps[i].$1,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                steps[i].$2,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: ProColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const ProSectionTitle('Documents'),
          ProCard(
            child: Column(
              children: app.documents
                  .map((d) => DocumentRow(d))
                  .toList(),
            ),
          ),
          const SizedBox(height: 18),
          const ProSectionTitle('Submitted details'),
          ProCard(
            child: Column(
              children: [
                _detail('Name', app.name),
                _detail('Phone', app.phone),
                _detail('Area', app.area),
                if (app.role == PartnerRole.driver)
                  _detail('Vehicle', app.vehicle.label),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (canEdit)
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ApplicationFlowScreen(role: app.role),
                ),
              ),
              icon: const Icon(Icons.edit_outlined, size: 17),
              label: Text(
                isDraft ? 'Continue application' : 'Update and resubmit',
              ),
            )
          else if (app.status == PartnerStatus.submitted ||
              app.status == PartnerStatus.secondReview) ...[
            if (app.status == PartnerStatus.submitted)
              OutlinedButton.icon(
                onPressed: () async {
                  await store.decideApplication(PartnerStatus.secondReview);
                  if (!context.mounted) return;
                  proSnack(context, 'Demo: moved to second review');
                },
                icon: const Icon(Icons.science_outlined, size: 17),
                label: const Text('Demo: move to second review'),
              )
            else ...[
              ElevatedButton.icon(
                onPressed: () async {
                  await store.decideApplication(PartnerStatus.approved);
                  if (!context.mounted) return;
                  proSnack(context, 'Demo: application approved');
                },
                icon: const Icon(Icons.verified_outlined, size: 17),
                label: const Text('Demo: approve application'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await store.decideApplication(PartnerStatus.corrections);
                  if (!context.mounted) return;
                  proSnack(context, 'Demo: corrections requested');
                },
                icon: const Icon(Icons.edit_note_rounded, size: 17),
                label: const Text('Demo: request corrections'),
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: () async {
                  await store.decideApplication(PartnerStatus.rejected);
                  if (!context.mounted) return;
                  proSnack(context, 'Demo: application rejected');
                },
                style: TextButton.styleFrom(
                  foregroundColor: ProColors.danger,
                ),
                icon: const Icon(Icons.block_rounded, size: 16),
                label: const Text('Demo: reject application'),
              ),
            ],
          ],
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text('Back to workspaces'),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(
                label,
                style: const TextStyle(fontSize: 11, color: ProColors.muted),
              ),
            ),
            Expanded(
              child: Text(
                value.isEmpty ? '—' : value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}
