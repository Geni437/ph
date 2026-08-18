import 'package:flutter/material.dart';

/// A best-effort icon for a fund based on its name — funds are
/// admin-created free text with no dedicated icon/category field, so
/// this is a keyword heuristic rather than a stored value. Falls back
/// to a generic giving icon for anything that doesn't match.
IconData fundIcon(String fundName) {
  final String name = fundName.toLowerCase();
  if (name.contains('tithe')) return Icons.card_giftcard;
  if (name.contains('build') || name.contains('facilit')) {
    return Icons.home_outlined;
  }
  if (name.contains('mission') || name.contains('outreach')) {
    return Icons.location_on_outlined;
  }
  if (name.contains('famil') || name.contains('care')) {
    return Icons.favorite_outline;
  }
  return Icons.volunteer_activism_outlined;
}
