import '../lib/core/router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('signed out users are kept on entry routes', () {
    expect(decideRedirect(location: '/login', signedIn: false, locked: false), isNull);
    expect(decideRedirect(location: '/verify', signedIn: false, locked: false), isNull);
    expect(decideRedirect(location: '/home', signedIn: false, locked: false), '/welcome');
    expect(decideRedirect(location: '/new-password', signedIn: false, locked: false), '/welcome');
  });

  test('signed in users skip entry routes', () {
    expect(decideRedirect(location: '/welcome', signedIn: true, locked: false), '/home');
    expect(decideRedirect(location: '/login', signedIn: true, locked: false), '/home');
  });

  test('verify / new-password / biometric offer are not bounced mid-flow', () {
    for (final r in ['/verify', '/new-password', '/biometric-offer']) {
      expect(decideRedirect(location: r, signedIn: true, locked: false), isNull);
    }
  });

  test('returning users land on login, suspended users on /suspended', () {
    expect(decideRedirect(location: '/home', signedIn: false, locked: false, returning: true), '/login');
    expect(decideRedirect(location: '/login', signedIn: false, locked: false, suspended: true), '/suspended');
    expect(decideRedirect(location: '/suspended', signedIn: false, locked: false, suspended: true), isNull);
  });

  test('complete-profile is reachable only when signed in', () {
    expect(decideRedirect(location: '/complete-profile', signedIn: true, locked: false), isNull);
    expect(decideRedirect(location: '/complete-profile', signedIn: false, locked: false), '/welcome');
  });

  test('locked sessions always go to /lock, and unlocked leave it', () {
    expect(decideRedirect(location: '/home', signedIn: true, locked: true), '/lock');
    expect(decideRedirect(location: '/lock', signedIn: true, locked: true), isNull);
    expect(decideRedirect(location: '/lock', signedIn: true, locked: false), '/home');
  });
}
