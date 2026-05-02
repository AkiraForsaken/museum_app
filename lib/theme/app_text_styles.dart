import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppText {
  static final TextStyle pageTitle = GoogleFonts.manrope(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.ink,
  );

  static final TextStyle sectionHeader = GoogleFonts.manrope(
    fontSize: 24,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AppColors.ink,
  );

  static final TextStyle subheader = GoogleFonts.manrope(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.ink,
  );

  static final TextStyle body = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w300,
    height: 1.6,
    color: AppColors.ink,
  );

  static final TextStyle secondary = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w300,
    height: 1.5,
    color: AppColors.inkSoft,
  );

  static final TextStyle button = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static final TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w300,
    height: 1.4,
    color: AppColors.inkSoft,
  );

  static final TextStyle eyebrow = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: AppColors.brand,
  );
}
