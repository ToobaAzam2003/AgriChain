import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';

class ConsumerFeedbackSection extends StatefulWidget {
  final String productId;
  final bool canSubmit;

  const ConsumerFeedbackSection({
    super.key,
    required this.productId,
    required this.canSubmit,
  });

  @override
  State<ConsumerFeedbackSection> createState() =>
      _ConsumerFeedbackSectionState();
}

class _ConsumerFeedbackSectionState extends State<ConsumerFeedbackSection> {
  final _comment = TextEditingController();

  late Future<List<Map<String, dynamic>>> _feedback;
  PlatformFile? _receipt;
  String? _submissionId;
  String? _message;
  bool _sending = false;
  bool _picking = false;

  Uri get _endpoint => Uri.parse(
        '${ApiConstants.product}/${Uri.encodeComponent(widget.productId)}/feedback',
      );

  @override
  void initState() {
    super.initState();
    _feedback = _loadFeedback();
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _loadFeedback() async {
    final response = await http.get(_endpoint).timeout(
          const Duration(seconds: 15),
        );

    if (response.statusCode != 200) {
      throw Exception('Unable to load feedback.');
    }

    final payload = jsonDecode(utf8.decode(response.bodyBytes))
        as Map<String, dynamic>;

    return (payload['data'] as List).cast<Map<String, dynamic>>();
  }

  Future<void> _pickReceipt() async {
    setState(() => _picking = true);

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
        withData: true,
      );

      if (!mounted || result == null) return;

      final receipt = result.files.single;

      if (receipt.bytes == null ||
          receipt.size == 0 ||
          receipt.size > 5 * 1024 * 1024) {
        setState(() => _message = 'Choose a non-empty receipt up to 5 MB.');
        return;
      }

      setState(() {
        _receipt = receipt;
        _message = null;
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Could not open the receipt.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  String _newSubmissionId() {
    final random = Random.secure();

    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<void> _submit() async {
    if (_sending || _picking) return;

    final comment = _comment.text.trim();
    final receipt = _receipt;
    final bytes = receipt?.bytes;

    if (comment.isEmpty || comment.length > 1000 || receipt == null || bytes == null) {
      setState(() => _message = 'Write a comment and attach a receipt.');
      return;
    }

    setState(() {
      _sending = true;
      _message = null;
      _submissionId ??= _newSubmissionId();
    });

    try {
      final request = http.MultipartRequest('POST', _endpoint)
        ..fields['comment'] = comment
        ..fields['submissionID'] = _submissionId!
        ..files.add(http.MultipartFile.fromBytes(
          'receipt',
          bytes,
          filename: receipt.name,
        ));

      final response = await (() async {
        return http.Response.fromStream(await request.send());
      })().timeout(const Duration(seconds: 45));

      if (!mounted) return;

      final body = jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        _comment.clear();

        setState(() {
          _receipt = null;
          _submissionId = null;
          _message = 'Feedback submitted.';
          _feedback = _loadFeedback();
        });
      } else {
        setState(() {
          _message = body['message']?.toString() ?? 'Could not submit feedback.';

          // These responses reject the input before saving the feedback.
          if ([400, 404, 413].contains(response.statusCode)) {
            _submissionId = null;
          }
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() => _message = 'Confirmation timed out. Tap Retry.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'Could not confirm submission. Tap Retry.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final awaitingConfirmation = _submissionId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 36),
        Text('Consumer Feedback', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _feedback,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return TextButton(
                onPressed: () => setState(() => _feedback = _loadFeedback()),
                child: const Text('Could not load feedback. Try again'),
              );
            }

            final entries = snapshot.data ?? [];

            if (entries.isEmpty) return const Text('No feedback yet.');

            return Column(
              children: [
                for (final entry in entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(entry['comment'] as String),
                    subtitle: Text(
                      DateTime.tryParse(entry['createdAt']?.toString() ?? '') ==
                              null
                          ? ''
                          : MaterialLocalizations.of(context).formatMediumDate(
                              DateTime.parse(entry['createdAt'] as String)
                                  .toLocal(),
                            ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (widget.canSubmit) ...[
          const SizedBox(height: 20),
          TextField(
            controller: _comment,
            enabled: !_sending && !awaitingConfirmation,
            maxLength: 1000,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Your feedback',
              border: OutlineInputBorder(),
            ),
          ),
          OutlinedButton.icon(
            onPressed: _sending || _picking || awaitingConfirmation
                ? null
                : _pickReceipt,
            icon: const Icon(Icons.attach_file),
            label: Text(_receipt?.name ?? 'Attach receipt'),
          ),
          FilledButton(
            onPressed: _sending || _picking ? null : _submit,
            child: Text(
              _sending
                  ? 'Submitting…'
                  : awaitingConfirmation
                      ? 'Retry'
                      : 'Submit Feedback',
            ),
          ),
          if (_message != null) Text(_message!),
        ],
      ],
    );
  }
}