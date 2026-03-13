import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';

void main() {
  group('AppColors', () {
    test('primaryBlue is 0xFF0052CC', () => expect(AppColors.primaryBlue, const Color(0xFF0052CC)));
    test('primaryDark is 0xFF003380', () => expect(AppColors.primaryDark, const Color(0xFF003380)));
    test('accentOrange is 0xFFFF6B35', () => expect(AppColors.accentOrange, const Color(0xFFFF6B35)));
    test('accentGold is 0xFFF5A623', () => expect(AppColors.accentGold, const Color(0xFFF5A623)));
    test('successGreen is 0xFF00875A', () => expect(AppColors.successGreen, const Color(0xFF00875A)));
    test('warningAmber is 0xFFFF991F', () => expect(AppColors.warningAmber, const Color(0xFFFF991F)));
    test('errorRed is 0xFFDE350B', () => expect(AppColors.errorRed, const Color(0xFFDE350B)));
    test('surfaceLight is 0xFFF4F5F9', () => expect(AppColors.surfaceLight, const Color(0xFFF4F5F9)));
    test('textPrimary is 0xFF0A0A1A', () => expect(AppColors.textPrimary, const Color(0xFF0A0A1A)));
    test('textSecondary is 0xFF5A5A72', () => expect(AppColors.textSecondary, const Color(0xFF5A5A72)));
    test('darkBg is 0xFF0A0A1A', () => expect(AppColors.darkBg, const Color(0xFF0A0A1A)));
    test('darkSurface is 0xFF1A1A2E', () => expect(AppColors.darkSurface, const Color(0xFF1A1A2E)));
  });
}
