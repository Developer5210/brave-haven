# Keep Vosk classes
-keep class org.vosk.** { *; }
-keep class com.alphacephei.** { *; }
-dontwarn org.vosk.**

# Keep JNA classes (required by Vosk)
-keep class com.sun.jna.** { *; }
-keep class * implements com.sun.jna.** { *; }
-dontwarn com.sun.jna.**

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}