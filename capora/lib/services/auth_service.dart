import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

enum UserRole { admin, coordinator, viewer }

class AuthUser {
  final String name;
  final String email;
  final String role;
  final UserRole userRole;
  final String phone;
  final String organization;
  final String bio;
  final Uint8List salt;
  final Uint8List passwordHash;

  const AuthUser({
    required this.name,
    required this.email,
    required this.role,
    this.userRole = UserRole.coordinator,
    this.phone = '',
    this.organization = '',
    this.bio = '',
    required this.salt,
    required this.passwordHash,
  });

  bool get canManageShelters => userRole == UserRole.admin;
  bool get canManageUsers => userRole == UserRole.admin;
  bool get canCheckInOut =>
      userRole == UserRole.admin || userRole == UserRole.coordinator;
  bool get canBroadcastAlerts =>
      userRole == UserRole.admin || userRole == UserRole.coordinator;

  AuthUser copyWith({
    String? name,
    String? role,
    UserRole? userRole,
    String? phone,
    String? organization,
    String? bio,
  }) {
    return AuthUser(
      name: name ?? this.name,
      email: email,
      role: role ?? this.role,
      userRole: userRole ?? this.userRole,
      phone: phone ?? this.phone,
      organization: organization ?? this.organization,
      bio: bio ?? this.bio,
      salt: salt,
      passwordHash: passwordHash,
    );
  }
}

class AuthResult {
  final bool success;
  final String? error;
  final AuthUser? user;

  const AuthResult._({required this.success, this.error, this.user});

  factory AuthResult.ok(AuthUser user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.fail(String error) =>
      AuthResult._(success: false, error: error);
}

class AuthService {
  AuthService._internal() {
    _seedDefaultUsers();
  }

  static final AuthService instance = AuthService._internal();

  static const int _iterations = 5000;
  static const int _maxFailedAttempts = 5;
  static const Duration _lockoutDuration = Duration(seconds: 60);

  final Map<String, AuthUser> _users = {};
  final Map<String, int> _failedAttempts = {};
  final Map<String, DateTime> _lockoutUntil = {};
  final Random _secureRandom = Random.secure();

  AuthUser? _currentUser;
  AuthUser? get currentUser => _currentUser;
  List<AuthUser> get allUsers => List.unmodifiable(_users.values);

  void _seedDefaultUsers() {
    register(
      name: 'Elena Vance',
      email: 'admin@capora.app',
      password: 'Capora@2026',
      role: 'Shelter Admin',
      userRole: UserRole.admin,
      phone: '+1 (555) 234-8910',
      organization: 'Capora Central Shelter',
      bio: 'Coordinating daily shelter intake, safety, and operations.',
      autoSignIn: false,
    );
    register(
      name: 'Marcus Lin',
      email: 'coordinator@capora.app',
      password: 'Capora@2026',
      role: 'Site Coordinator',
      userRole: UserRole.coordinator,
      phone: '+1 (555) 391-4420',
      organization: 'Harborview Family Shelter',
      bio: 'Managing family intake and resident support.',
      autoSignIn: false,
    );
  }

  Uint8List _generateSalt([int length = 16]) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = _secureRandom.nextInt(256);
    }
    return bytes;
  }

  Uint8List _hashPassword(String password, Uint8List salt) {
    final passBytes = utf8.encode(password);
    var digest = _sha256(Uint8List.fromList([...salt, ...passBytes]));
    for (var i = 0; i < _iterations; i++) {
      digest = _sha256(Uint8List.fromList([...digest, ...salt]));
    }
    return digest;
  }

  bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static String? validatePasswordStrength(String password) {
    if (password.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Include at least one uppercase letter.';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Include at least one number.';
    }
    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(password)) {
      return 'Include at least one special character.';
    }
    return null;
  }

  AuthResult register({
    required String name,
    required String email,
    required String password,
    String role = 'Coordinator',
    UserRole userRole = UserRole.coordinator,
    String phone = '',
    String organization = '',
    String bio = '',
    bool autoSignIn = true,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      return AuthResult.fail('Full name is required.');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      return AuthResult.fail('Enter a valid email address.');
    }
    final strengthError = validatePasswordStrength(password);
    if (strengthError != null) {
      return AuthResult.fail(strengthError);
    }
    if (_users.containsKey(normalizedEmail)) {
      return AuthResult.fail('An account with this email already exists.');
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final user = AuthUser(
      name: trimmedName,
      email: normalizedEmail,
      role: role,
      userRole: userRole,
      phone: phone.trim(),
      organization: organization.trim(),
      bio: bio.trim(),
      salt: salt,
      passwordHash: hash,
    );
    _users[normalizedEmail] = user;
    if (autoSignIn) {
      _currentUser = user;
    }
    return AuthResult.ok(user);
  }

  AuthResult login({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final now = DateTime.now();

    final lockedUntil = _lockoutUntil[normalizedEmail];
    if (lockedUntil != null && now.isBefore(lockedUntil)) {
      final remaining = lockedUntil.difference(now).inSeconds + 1;
      return AuthResult.fail(
        'Too many failed attempts. Try again in ${remaining}s.',
      );
    }

    final user = _users[normalizedEmail];
    if (user == null) {
      _recordFailure(normalizedEmail, now);
      return AuthResult.fail('Invalid email or password.');
    }

    final candidateHash = _hashPassword(password, user.salt);
    if (!_constantTimeEquals(candidateHash, user.passwordHash)) {
      _recordFailure(normalizedEmail, now);
      return AuthResult.fail('Invalid email or password.');
    }

    _failedAttempts.remove(normalizedEmail);
    _lockoutUntil.remove(normalizedEmail);
    _currentUser = user;
    return AuthResult.ok(user);
  }

  void _recordFailure(String email, DateTime now) {
    final attempts = (_failedAttempts[email] ?? 0) + 1;
    _failedAttempts[email] = attempts;
    if (attempts >= _maxFailedAttempts) {
      _lockoutUntil[email] = now.add(_lockoutDuration);
      _failedAttempts[email] = 0;
    }
  }

  AuthResult updateProfile({
    required String name,
    required String role,
    required String phone,
    required String organization,
    required String bio,
  }) {
    final current = _currentUser;
    if (current == null) {
      return AuthResult.fail('No signed-in user.');
    }
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return AuthResult.fail('Full name cannot be empty.');
    }
    final updated = current.copyWith(
      name: trimmedName,
      role: role.trim().isEmpty ? current.role : role.trim(),
      phone: phone.trim(),
      organization: organization.trim(),
      bio: bio.trim(),
    );
    _users[updated.email] = updated;
    _currentUser = updated;
    return AuthResult.ok(updated);
  }

  bool updateUserRole(String email, UserRole newRole) {
    final key = email.trim().toLowerCase();
    final existing = _users[key];
    if (existing == null) return false;
    final label = switch (newRole) {
      UserRole.admin => 'Shelter Admin',
      UserRole.coordinator => 'Coordinator',
      UserRole.viewer => 'Viewer',
    };
    final updated = existing.copyWith(userRole: newRole, role: label);
    _users[key] = updated;
    if (_currentUser?.email == key) {
      _currentUser = updated;
    }
    return true;
  }

  bool deleteUser(String email) {
    final key = email.trim().toLowerCase();
    if (_currentUser?.email == key) return false;
    return _users.remove(key) != null;
  }

  void logout() {
    _currentUser = null;
  }

  static final List<int> _k = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
    0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
    0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
    0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
    0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
    0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  Uint8List _sha256(Uint8List input) {
    final bitLen = input.length * 8;
    final padLen = ((56 - (input.length + 1) % 64) + 64) % 64;
    final padded = Uint8List(input.length + 1 + padLen + 8);
    padded.setAll(0, input);
    padded[input.length] = 0x80;
    final bd = ByteData.sublistView(padded);
    bd.setUint64(padded.length - 8, bitLen, Endian.big);

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final w = List<int>.filled(64, 0);
    for (var offset = 0; offset < padded.length; offset += 64) {
      for (var i = 0; i < 16; i++) {
        w[i] = bd.getUint32(offset + i * 4, Endian.big);
      }
      for (var i = 16; i < 64; i++) {
        final s0 = _rotr(w[i - 15], 7) ^ _rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
        final s1 = _rotr(w[i - 2], 17) ^ _rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h0, b = h1, c = h2, d = h3, e = h4, f = h5, g = h6, h = h7;
      for (var i = 0; i < 64; i++) {
        final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
        final ch = (e & f) ^ ((~e) & g);
        final temp1 = (h + s1 + ch + _k[i] + w[i]) & 0xffffffff;
        final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    final out = Uint8List(32);
    final outBd = ByteData.sublistView(out);
    outBd.setUint32(0, h0, Endian.big);
    outBd.setUint32(4, h1, Endian.big);
    outBd.setUint32(8, h2, Endian.big);
    outBd.setUint32(12, h3, Endian.big);
    outBd.setUint32(16, h4, Endian.big);
    outBd.setUint32(20, h5, Endian.big);
    outBd.setUint32(24, h6, Endian.big);
    outBd.setUint32(28, h7, Endian.big);
    return out;
  }

  int _rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xffffffff;
}
