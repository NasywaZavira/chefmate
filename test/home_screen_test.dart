import 'package:chefmate/screens/home_screen.dart';
import 'package:chefmate/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home profile avatar updates when the profile photo changes', (
    tester,
  ) async {
    appState.updateProfilePicture(null);
    addTearDown(() => appState.updateProfilePicture(null));

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: HomeScreen())),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final imageBytes = (await rootBundle.load('assets/images/profile.jpg'))
        .buffer
        .asUint8List();
    appState.updateProfilePicture(imageBytes);
    await tester.pump();

    final avatarImage = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const Key('home-profile-picture')),
        matching: find.byType(Image),
      ),
    );
    expect(avatarImage.image, isA<MemoryImage>());
    expect((avatarImage.image as MemoryImage).bytes, imageBytes);
  });
}
