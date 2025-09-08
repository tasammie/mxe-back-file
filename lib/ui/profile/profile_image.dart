import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';

Widget buildProfileImageWidget({
  required File? file,
  required String? networkImageUrl,
  double size = 100.0,
}) {
  return Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.grey,
    ),
    clipBehavior: Clip.hardEdge, // Ensures it clips to circle
    child: file != null && file.path.isNotEmpty
        ? Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
          )
        : networkImageUrl != null && networkImageUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: networkImageUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorWidget: (context, url, error) => SvgPicture.asset(
                  'image_ph'.svg,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                ),
              )
            : SvgPicture.asset(
                'image_ph'.svg,
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
  );
}
