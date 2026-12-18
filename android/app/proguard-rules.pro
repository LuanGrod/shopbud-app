# JNA e os bindings Vosk usam nomes de classes e de membros para a ponte nativa.
-keep class com.sun.jna.** { *; }
-keep class org.vosk.LibVosk { *; }
-keepclassmembers class * extends com.sun.jna.* { public *; }
-dontwarn java.awt.**
