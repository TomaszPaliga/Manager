import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/photo.dart';
import '../../l10n/app_localizations.dart';
import 'receipts_view_model.dart';

// The device feature on the details screen: show the receipt photo and let
// the user take a new one or pick it from the gallery.
class ReceiptSection extends StatefulWidget {
  const ReceiptSection({
    super.key,
    required this.transactionId,
    required this.transactionTitle,
  });

  final String transactionId;
  final String transactionTitle;

  @override
  State<ReceiptSection> createState() => _ReceiptSectionState();
}

class _ReceiptSectionState extends State<ReceiptSection> {
  @override
  void initState() {
    super.initState();
    // Loading starts here, not in build
    context.read<ReceiptsViewModel>().load(widget.transactionId);
  }

  Future<void> _attach(PhotoSource source) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final receipts = context.read<ReceiptsViewModel>();

    // The permission dialog (if any) shows up now, after the tap,
    // never when the app starts
    final outcome = await receipts.attach(widget.transactionId, source);

    final text = switch (outcome) {
      AttachOutcome.saved => l10n.receiptSaved,
      AttachOutcome.cancelled => null,
      AttachOutcome.denied => l10n.photoDenied,
      AttachOutcome.unavailable => l10n.photoUnavailable,
      AttachOutcome.uploadFailed => l10n.receiptUploadFailed,
    };
    if (text != null) {
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final receipts = context.watch<ReceiptsViewModel>();
    final id = widget.transactionId;
    final saving = receipts.isSaving(id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.receipt,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        switch (receipts.stateFor(id)) {
          ReceiptLoading() => const Center(child: CircularProgressIndicator()),
          ReceiptMissing() => Text(l10n.noReceipt),
          ReceiptError() => Row(
            children: [
              Expanded(child: Text(l10n.receiptLoadFailed)),
              TextButton(
                onPressed: () => receipts.load(id, force: true),
                child: Text(l10n.retry),
              ),
            ],
          ),
          ReceiptLoaded(:final bytes) => ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              bytes,
              height: 280,
              fit: BoxFit.contain,
              semanticLabel: l10n.receiptPhotoLabel(widget.transactionTitle),
            ),
          ),
        },
        const SizedBox(height: 12),
        if (saving)
          const LinearProgressIndicator()
        else
          // Wrap instead of Row, so the buttons go under each other at
          // large text sizes instead of overflowing
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _attach(PhotoSource.camera),
                icon: const Icon(Icons.photo_camera),
                label: Text(l10n.takePhoto),
              ),
              OutlinedButton.icon(
                onPressed: () => _attach(PhotoSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: Text(l10n.chooseFromGallery),
              ),
            ],
          ),
      ],
    );
  }
}
