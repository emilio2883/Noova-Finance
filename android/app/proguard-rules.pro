# Google ML Kit (text recognition) references optional script engines.
# Keep the ML Kit classes and silence optional-script missing-class warnings.
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.**
