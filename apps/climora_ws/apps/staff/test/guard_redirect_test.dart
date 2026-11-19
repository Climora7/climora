import 'package:data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/app/router.dart';

Membership m(AppRole r, {String? clinic}) => Membership(
      id: '${r.wire}-$clinic',
      userId: 'u',
      orgId: 'o',
      clinicId: clinic,
      role: r,
      isActive: true,
    );

void main() {
  const ok = AsyncData<Object?>(<Membership>[]);

  test('Ø¨Ø¯ÙˆÙ† Ù…Ø³ØªØ®Ø¯Ù… => /login', () {
    expect(
      guardRedirect(location: '/doctor/today', userId: null, membershipsState: ok, ctx: null),
      '/login',
    );
    expect(
      guardRedirect(location: '/login', userId: null, membershipsState: ok, ctx: null),
      isNull,
    );
  });

  test('ØªØ­Ù…ÙŠÙ„ Ø§Ù„Ø¹Ø¶ÙˆÙŠØ§Øª => /loadingØŒ ÙˆØ®Ø·Ø£ => /session-error', () {
    expect(
      guardRedirect(location: '/login', userId: 'u', membershipsState: const AsyncLoading<Object?>(), ctx: null),
      '/loading',
    );
    expect(
      guardRedirect(location: '/login', userId: 'u', membershipsState: const AsyncError<Object?>('x', StackTrace.empty), ctx: null),
      '/session-error',
    );
  });

  test('Ø¨Ù„Ø§ Ø¹Ø¶ÙˆÙŠØ© ÙØ¹Ù‘Ø§Ù„Ø© => /no-access', () {
    expect(
      guardRedirect(location: '/loading', userId: 'u', membershipsState: ok, ctx: null),
      '/no-access',
    );
  });

  test('Ø§Ù„Ø·Ø¨ÙŠØ¨ Ù„Ø§ ÙŠØ¯Ø®Ù„ Ù…Ø³Ø§Ø±Ø§Øª Ø§Ù„Ø³ÙƒØ±ØªØ§Ø±ÙŠØ© Ø£Ùˆ Ø§Ù„Ø¥Ø¯Ø§Ø±Ø©', () {
    final ctx = ActiveContext(
      memberships: [m(AppRole.doctor, clinic: 'c1'), m(AppRole.orgAdmin)],
      role: AppRole.doctor,
      clinicId: 'c1',
    );
    expect(
      guardRedirect(location: '/secretary/payments', userId: 'u', membershipsState: ok, ctx: ctx),
      '/doctor/today',
    );
    expect(
      guardRedirect(location: '/admin/audit', userId: 'u', membershipsState: ok, ctx: ctx),
      '/doctor/today',
    );
    expect(
      guardRedirect(location: '/doctor/patients', userId: 'u', membershipsState: ok, ctx: ctx),
      isNull,
    );
  });
}

