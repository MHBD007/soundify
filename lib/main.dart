import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Turns the app's single AudioPlayer into a foreground service with a
  // media notification (cover, title, artist, play/pause/next/previous).
  await JustAudioBackground.init(
    androidNotificationChannelId: 'ir.soundify.soundify.audio',
    androidNotificationChannelName: 'Soundify',
    androidNotificationOngoing: true,
  );

  runApp(const ProviderScope(child: SoundifyApp()));
}
