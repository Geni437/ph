import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/fund.dart';
import '../utils/fund_icon.dart';

/// A fund's circular avatar — its admin-set cover image if there is
/// one, [fundIcon]'s keyword-guessed icon as the fallback (and the
/// error state) otherwise. One shared widget since this exact circle
/// appears on the causes list, the featured campaign card, and the
/// fund detail screen.
class FundAvatar extends StatelessWidget {
  const FundAvatar({required this.fund, this.size = 44, super.key});

  final Fund fund;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? imageUrl = fund.imageUrl;

    final Widget fallbackIcon = Icon(
      fundIcon(fund.name),
      size: size * 0.45,
      color: scheme.onSecondaryContainer,
    );

    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: scheme.secondaryContainer,
        alignment: Alignment.center,
        child: imageUrl == null
            ? fallbackIcon
            : CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorWidget: (context, url, error) => fallbackIcon,
              ),
      ),
    );
  }
}
