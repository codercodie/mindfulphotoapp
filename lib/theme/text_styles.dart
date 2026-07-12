import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

extension TextStyles on TextTheme {
  // Existing names kept so older screens continue to compile.
  TextStyle get title =>
      const TextStyle(fontSize: 30, fontWeight: FontWeight.w600, height: 1.15);

  TextStyle get heading =>
      const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, height: 1.2);

  TextStyle get prompt =>
      const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, height: 1.3);

  TextStyle get body =>
      const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.4);

  TextStyle get small =>
      const TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 1.3);

  TextStyle get quicksandTitle => GoogleFonts.quicksand(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.15,
  );

  TextStyle get quicksandHeading => GoogleFonts.quicksand(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  TextStyle get quicksandBody => GoogleFonts.quicksand(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  TextStyle get quicksandSmall => GoogleFonts.quicksand(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  // Preferred shared hierarchy for new and updated screens.
  TextStyle get screenTitle => GoogleFonts.quicksand(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  TextStyle get sectionTitle => GoogleFonts.quicksand(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  TextStyle get cardTitle => GoogleFonts.quicksand(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  TextStyle get appBody => GoogleFonts.quicksand(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  TextStyle get appBodyStrong => GoogleFonts.quicksand(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  TextStyle get meta => GoogleFonts.quicksand(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  TextStyle get label => GoogleFonts.quicksand(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  TextStyle get promptText => GoogleFonts.quicksand(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );
}

extension ProfileTextStyles on TextTheme {
  TextStyle get profileName => screenTitle;
  TextStyle get profileSection => sectionTitle;
  TextStyle get profileBody => appBody;
  TextStyle get profileMeta => meta;
}
