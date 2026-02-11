import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:telecom_app/core/constants/app_colors.dart';
import 'package:telecom_app/core/constants/app_dimensions.dart';

class TcAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final double size;
  final bool isPremium;
  final VoidCallback? onTap;

  const TcAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = AppDimensions.avatarMD,
    this.isPremium = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        backgroundImage: imageUrl != null
            ? CachedNetworkImageProvider(imageUrl!)
            : null,
        child: imageUrl == null
            ? Text(
                _initials,
                style: TextStyle(
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              )
            : null,
      ),
    );

    if (!isPremium) return avatar;

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppColors.secondary, AppColors.premiumGlow],
            ),
          ),
          child: avatar,
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.star,
              size: size * 0.25,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  String get _initials {
    if (name == null || name!.isEmpty) return '?';
    final parts = name!.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts.last[0]}'.toUpperCase();
  }
}
