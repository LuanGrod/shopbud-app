# JNA e os bindings Vosk usam nomes de classes e de membros para a ponte nativa.
-keep class com.sun.jna.** { *; }
-keep class org.vosk.LibVosk { *; }
-keepclassmembers class * extends com.sun.jna.* { public *; }
-dontwarn java.awt.**

# O fluxo só solicita o reconhecedor latino. Os demais alfabetos são
# dependências opcionais do plugin e não integram este APK.
-dontwarn com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions**
-dontwarn com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions**
-dontwarn com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions**
-dontwarn com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions**
