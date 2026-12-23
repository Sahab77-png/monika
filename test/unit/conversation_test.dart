import 'package:flutter_test/flutter_test.dart';
import 'package:monika/core/constants/app_strings.dart';
import 'package:monika/data/models/message.dart';

void main() {
  group('Message model', () {
    test('Message.create generates valid message', () {
      final m = Message.create(sender: 'user', text: 'hello');
      expect(m.sender, 'user');
      expect(m.text, 'hello');
      expect(m.id, isNotEmpty);
      expect(m.timestamp, isA<DateTime>());
    });

    test('Message toJson/fromJson round-trip', () {
      final m = Message.create(sender: 'user', text: 'hello');
      final json = m.toJson();
      final m2 = Message.fromJson(json);
      expect(m2.id, m.id);
      expect(m2.sender, m.sender);
      expect(m2.text, m.text);
      expect(m2.timestamp, m.timestamp);
    });

    test('Message equality works', () {
      final a = Message.create(sender: 'user', text: 'hi');
      final b = a.copyWith();
      expect(a, b);
    });
  });

  group('AppStrings', () {
    test('17 points list has 17 entries', () {
      expect(AppStrings.seventeenPoints.length, 17);
    });

    test('Sender IDs are distinct', () {
      expect(AppStrings.senderUser, isNot(AppStrings.senderManik));
      expect(AppStrings.senderManik, isNot(AppStrings.senderMonika));
      expect(AppStrings.senderMonika, isNot(AppStrings.senderBoth));
    });
  });
}