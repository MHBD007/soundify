package ir.soundify.soundify

import com.ryanheise.audioservice.AudioServiceFragmentActivity

// AudioServiceFragmentActivity = required by just_audio_background (audio_service)
// AND extends FlutterFragmentActivity, which local_auth (biometrics) requires.
class MainActivity : AudioServiceFragmentActivity()
