import 'dart:io';
import 'package:frontend/app.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AppImagePlaceholder extends StatelessWidget {
  final IconData icon;
  final double iconSize;

  const AppImagePlaceholder({
    super.key,
    this.icon = Icons.music_note,
    this.iconSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: iconSize,
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
  }
}

class AppNetworkImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData placeholderIcon;
  final double placeholderIconSize;
  final BorderRadius? borderRadius;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.music_note,
    this.placeholderIconSize = 28,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = getFullImageUrl(url);
    final placeholder = AppImagePlaceholder(
      icon: placeholderIcon,
      iconSize: placeholderIconSize,
    );

    Widget child;
    if (imageUrl == null) {
      child = placeholder;
    } else {
      child = CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => placeholder,
        errorWidget: (context, url, error) => placeholder,
      );
    }

    child = SizedBox(
      width: width,
      height: height,
      child: child,
    );

    if (borderRadius == null) {
      return child;
    }

    return ClipRRect(
      borderRadius: borderRadius!,
      child: child,
    );
  }
}

class AppAvatar extends StatelessWidget {
  final String username;
  final String? imageUrl;
  final double radius;
  final File? imageFile;

  const AppAvatar({
    super.key,
    required this.username,
    this.imageUrl,
    this.radius = 24,
    this.imageFile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fullImageUrl = getFullImageUrl(imageUrl);
    final initial = username.trim().isNotEmpty ? username.trim()[0].toUpperCase() : '?';
    final size = radius * 2;

    Widget fallback() {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          initial,
          style: TextStyle(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
            fontSize: radius * 0.72,
          ),
        ),
      );
    }

    if (imageFile != null) {
      return ClipOval(
        child: Image.file(
          imageFile!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback(),
        ),
      );
    }

    if (fullImageUrl == null) {
      return fallback();
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: fullImageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => fallback(),
        errorWidget: (context, url, error) => fallback(),
      ),
    );
  }
}
