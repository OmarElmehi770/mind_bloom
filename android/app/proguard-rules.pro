# Suppress missing optional references in jitsi_meet_flutter_sdk transitive dependencies
-dontwarn kotlinx.parcelize.Parcelize
-dontwarn org.webrtc.**
-dontwarn com.giphy.sdk.**

# Keep Jitsi Meet SDK, Flutter plugin wrapper, and WebRTC JNI classes
-keep class org.jitsi.meet.sdk.** { *; }
-keep class org.jitsi.jitsi_meet_flutter_sdk.** { *; }
-keep class org.webrtc.** { *; }
