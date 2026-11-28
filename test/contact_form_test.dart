import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/models/models.dart';
import 'package:portfolio/sections/contact_form.dart';
import 'package:portfolio/theme/theme.dart';

import 'fake_repo.dart';

Widget host(FakeRepo repo) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(
    body: SingleChildScrollView(child: ContactForm(repository: repo)),
  ),
);

Future<void> fill(
  WidgetTester tester,
  String name,
  String email,
  String msg,
) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(1), email);
  await tester.enterText(fields.at(2), msg);
}

void main() {
  setUpAll(() => AppTypography.useGoogleFonts = false);

  testWidgets('empty submit shows all errors and sends nothing', (
    tester,
  ) async {
    final repo = FakeRepo();
    await tester.pumpWidget(host(repo));
    await tester.tap(find.text('Send message'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please write a message'), findsOneWidget);
    expect(repo.sent, isEmpty);
  });

  testWidgets('bad email and short message are rejected', (tester) async {
    final repo = FakeRepo();
    await tester.pumpWidget(host(repo));
    await fill(tester, 'Dara', 'not-an-email', 'hi');
    await tester.tap(find.text('Send message'));
    await tester.pump();
    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(find.text('A little more detail, please'), findsOneWidget);
    expect(repo.sent, isEmpty);
  });

  testWidgets('valid message is sent trimmed, then thank-you, then reset', (
    tester,
  ) async {
    final repo = FakeRepo();
    await tester.pumpWidget(host(repo));
    await fill(
      tester,
      '  Dara Sok ',
      ' dara@example.com ',
      ' Hello, I would like to talk about a project. ',
    );
    await tester.tap(find.text('Send message'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250)); // send done
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800)); // thank-you
    await tester.pump(const Duration(milliseconds: 600));

    expect(repo.sent, hasLength(1));
    final m = repo.sent.single;
    expect(m.name, 'Dara Sok');
    expect(m.email, 'dara@example.com');
    expect(m.message, 'Hello, I would like to talk about a project.');
    expect(m.toMap().keys.toSet(), {'name', 'email', 'message', 'createdAt'});
    expect(find.text('Thank you, Dara!'), findsOneWidget);

    await tester.tap(find.text('Send another message'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Send message'), findsOneWidget);
    final name = tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    expect(name.controller!.text, isEmpty);
  });

  testWidgets('failed send keeps the text and shows an error', (tester) async {
    final repo = FakeRepo(sendFails: true);
    await tester.pumpWidget(host(repo));
    await fill(tester, 'Dara', 'dara@example.com', 'This should fail to send.');
    await tester.tap(find.text('Send message'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining("Couldn't send your message"), findsOneWidget);
    expect(find.text('Send message'), findsOneWidget);
    expect(find.text('This should fail to send.'), findsOneWidget);
  });

  testWidgets('double tap sends only once', (tester) async {
    final repo = FakeRepo();
    await tester.pumpWidget(host(repo));
    await fill(tester, 'Dara', 'dara@example.com', 'Only one copy please.');
    await tester.tap(find.text('Send message'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 2));
    expect(repo.sent, hasLength(1));
  });

  testWidgets('errors clear as soon as a field is fixed', (tester) async {
    await tester.pumpWidget(host(FakeRepo()));
    await tester.tap(find.text('Send message'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Dara');
    await tester.pump();
    expect(find.text('Please enter your name'), findsNothing);
    expect(find.text('Please enter your email'), findsOneWidget);
  });

  test('limits match the Step 8 rule (size() < 100 / 200 / 2000)', () {
    expect(ContactMessage.validateName('a' * 99), isNull);
    expect(ContactMessage.validateName('a' * 100), isNotNull);
    expect(ContactMessage.validateEmail('${'a' * 187}@example.com'), isNull);
    expect(ContactMessage.validateEmail('${'a' * 188}@example.com'), isNotNull);
    expect(ContactMessage.validateMessage('a' * 1999), isNull);
    expect(ContactMessage.validateMessage('a' * 2000), isNotNull);
  });
}
