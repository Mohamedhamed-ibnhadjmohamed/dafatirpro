import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/data/models/user.dart';

void main() {
  group('User model', () {
    test('fromMap creates User correctly', () {
      final map = {
        'id': 1,
        'name': 'Test User',
        'phone': '+21612345678',
        'email': 'test@example.com',
        'password': 'hashed_pwd',
        'created_at': '2026-01-01T00:00:00',
        'role': 'user',
        'is_pro': 0,
      };
      final user = User.fromMap(map);
      expect(user.id, 1);
      expect(user.name, 'Test User');
      expect(user.phone, '+21612345678');
      expect(user.email, 'test@example.com');
      expect(user.password, 'hashed_pwd');
      expect(user.createdAt, DateTime(2026, 1, 1));
      expect(user.role, UserRole.user);
      expect(user.isAdmin, false);
      expect(user.isPro, false);
    });

    test('fromMap detects admin role', () {
      final map = {
        'id': 2,
        'name': 'Admin',
        'phone': '+21600000000',
        'email': 'admin@test.com',
        'password': 'hash',
        'created_at': '2026-01-01',
        'role': 'admin',
        'is_pro': 1,
      };
      final user = User.fromMap(map);
      expect(user.isAdmin, true);
      expect(user.isPro, true);
    });

    test('fromMap defaults role to user and is_pro to 0', () {
      final map = {
        'id': 3,
        'name': 'Default',
        'phone': '+21611111111',
        'email': 'default@test.com',
        'password': 'hash',
        'created_at': '2026-01-01',
      };
      final user = User.fromMap(map);
      expect(user.role, UserRole.user);
      expect(user.isAdmin, false);
      expect(user.isPro, false);
    });

    test('toMap produces correct map', () {
      final user = User(
        id: 4,
        name: 'Alice',
        phone: '+21612345678',
        email: 'alice@test.com',
        password: 'hashed',
        createdAt: DateTime(2026, 2, 2),
        role: UserRole.user,
        isPro: true,
      );
      final map = user.toMap();
      expect(map['name'], 'Alice');
      expect(map['phone'], '+21612345678');
      expect(map['email'], 'alice@test.com');
      expect(map['role'], 'user');
      expect(map['is_pro'], 1);
    });

    test('toMap with isPro false produces is_pro 0', () {
      final user = User(
        id: 5,
        name: 'Bob',
        phone: '+21687654321',
        email: 'bob@test.com',
        password: 'hash',
        createdAt: DateTime(2026, 3, 3),
        role: UserRole.admin,
        isPro: false,
      );
      final map = user.toMap();
      expect(map['is_pro'], 0);
      expect(map['role'], 'admin');
    });

    test('round-trip preserves all fields', () {
      final original = User(
        id: 6,
        name: 'Charlie',
        phone: '+21655555555',
        email: 'charlie@test.com',
        password: 'pwd_hash',
        createdAt: DateTime(2026, 4, 4),
        role: UserRole.user,
        isPro: true,
      );
      final map = original.toMap();
      final restored = User.fromMap(map);
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.phone, original.phone);
      expect(restored.email, original.email);
      expect(restored.password, original.password);
      expect(restored.createdAt, original.createdAt);
      expect(restored.role, original.role);
      expect(restored.isPro, original.isPro);
    });

    test('copyWith creates modified copy', () {
      final original = User(
        id: 1,
        name: 'Original',
        phone: '+21611111111',
        password: 'hash',
        createdAt: DateTime(2026, 1, 1),
      );
      final modified = original.copyWith(name: 'Modified', role: UserRole.admin);
      expect(modified.id, 1);
      expect(modified.name, 'Modified');
      expect(modified.role, UserRole.admin);
      expect(modified.phone, '+21611111111');
    });
  });
}
