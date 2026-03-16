import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';

void main() {
  group('AppColors', () {
    test('primary is warm orange 0xFFE8722A', () =>
        expect(AppColors.primary, const Color(0xFFE8722A)));
    test('primaryBlue alias matches primary', () =>
        expect(AppColors.primaryBlue, AppColors.primary));
    test('secondary is periwinkle 0xFF6B5CE7', () =>
        expect(AppColors.secondary, const Color(0xFF6B5CE7)));
    test('tertiary is soft pink 0xFFD68FCA', () =>
        expect(AppColors.tertiary, const Color(0xFFD68FCA)));
    test('success is 0xFF34D399', () =>
        expect(AppColors.success, const Color(0xFF34D399)));
    test('warning is 0xFFF59E0B', () =>
        expect(AppColors.warning, const Color(0xFFF59E0B)));
    test('error is 0xFFEF4444', () =>
        expect(AppColors.error, const Color(0xFFEF4444)));
    test('background is lavender 0xFFF3F0F8', () =>
        expect(AppColors.background, const Color(0xFFF3F0F8)));
    test('textPrimary is dark navy 0xFF0D0D1F', () =>
        expect(AppColors.textPrimary, const Color(0xFF0D0D1F)));
    test('textSecondary is 0xFF64618B', () =>
        expect(AppColors.textSecondary, const Color(0xFF64618B)));
    test('darkBg is 0xFF0D0D1F', () =>
        expect(AppColors.darkBg, const Color(0xFF0D0D1F)));
    test('darkSurface is 0xFF1A1A2E', () =>
        expect(AppColors.darkSurface, const Color(0xFF1A1A2E)));
  });
}
