# R8 / ProGuard rules for Noova Finance.
# Isar uses native code and generated bindings; keep its classes.
-keep class io.isar.** { *; }
-dontwarn io.isar.**

# Keep the app entry point and Flutter embedding hooks.
-keep class com.noova.noova_finance.** { *; }
-keepattributes *Annotation*
