import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class BemaxoAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final String? fallbackLetter;

  const BemaxoAvatar({
    super.key,
    this.imageUrl,
    this.radius = 20,
    this.fallbackLetter,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: CachedNetworkImageProvider(imageUrl!),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primary,
      child: Text(
        fallbackLetter?.toUpperCase() ?? '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}