import 'package:share_plus/share_plus.dart';

class EmailPayload {
  const EmailPayload({
    required this.recipient,
    required this.subject,
    required this.attachmentPath,
  });

  final String recipient;
  final String subject;
  final String attachmentPath;
}

class EmailService {
  const EmailService();

  Future<String> sendDocument(EmailPayload payload) async {
    final result = await Share.shareXFiles(
      [XFile(payload.attachmentPath)],
      subject: payload.subject,
      text:
          'Please find attached ${payload.subject} prepared for ${payload.recipient}.',
    );

    return switch (result.status) {
      ShareResultStatus.success =>
        'Document prepared. Choose Gmail or your email app to send it to ${payload.recipient}.',
      ShareResultStatus.dismissed => 'Sharing dismissed before sending.',
      ShareResultStatus.unavailable =>
        'No compatible sharing target was available on this device.',
    };
  }
}
