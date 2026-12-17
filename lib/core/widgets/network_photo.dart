import 'dart:typed_data';

import 'package:flutter/material.dart';

class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({
    super.key,
    required this.url,
    this.bytes,
    this.fallback = '🪴',
    this.fallbackSize = 48,
  });

  final String? url;
  final Uint8List? bytes;
  final String fallback;
  final double fallbackSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(child: Text(fallback, style: TextStyle(fontSize: fallbackSize)));
    if (bytes != null) return Image.memory(bytes!, fit: BoxFit.cover);
    if (url == null) return placeholder;
    return Image.network(
      url!,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
