import 'package:flutter/material.dart';

class UpdateCard extends StatelessWidget {
  final String title;
  final String description;
  final String? imageUrl;
  final DateTime? date;
  final Widget? action;

  const UpdateCard({
    super.key,
    required this.title,
    required this.description,
    this.imageUrl,
    this.date,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[300],
                      height: 180,
                      child: const Icon(Icons.broken_image, size: 40)),
                  loadingBuilder: (context, child, loadingProgress) =>
                      loadingProgress == null
                          ? child
                          : const SizedBox(
                              height: 180,
                              child:
                                  Center(child: CircularProgressIndicator())),
                ),
              ),
            const SizedBox(height: 14),
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(description, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 6),
            if (date != null)
              Text(
                  "${date!.day.toString().padLeft(2, '0')}/${date!.month.toString().padLeft(2, '0')}/${date!.year} ${date!.hour.toString().padLeft(2, '0')}:${date!.minute.toString().padLeft(2, '0')}",
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
            if (action != null) ...[
              const Divider(),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
