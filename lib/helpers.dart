import 'package:flutter/material.dart';

void showHelpDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Help & Support'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📧 Email: support@myzsconstruction.com'),
          SizedBox(height: 8),
          Text('🌐 Website: https://myzsconstruction.com'),
          SizedBox(height: 8),
          Text('📞 Call Us: 080 6940 9586'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        )
      ],
    ),
  );
}
