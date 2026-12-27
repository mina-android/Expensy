# Flutter rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.provider.** { *; }

# flutter_local_notifications keep rules
-keepattributes *Annotation*
-keepattributes Signature
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.** { *; }
-keep class com.google.android.gms.internal.** { *; }

# Sqflite rules
-keep class com.tekartik.sqflite.** { *; }

# Flutter Play Core / Deferred Components
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# home_widget rules
-keep class es.antonborri.home_widget.** { *; }
-dontwarn es.antonborri.home_widget.**

# Drift & sqlite3_flutter_libs native FFI rules
-keep class com.simonbinder.sqlite3_flutter_libs.** { *; }
-dontwarn com.simonbinder.sqlite3_flutter_libs.**
-keep class net.sqlcipher.** { *; }
-dontwarn net.sqlcipher.**

# ML Kit Document Scanner & Offline Text Recognition
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Tesseract4Android (offline Arabic OCR)
-keep class com.googlecode.tesseract.** { *; }
-keep class com.googlecode.leptonica.** { *; }
-dontwarn com.googlecode.tesseract.**

# Workmanager & SAF local plugins
-keep class dev.fluttercommunity.workmanager.** { *; }
-keep class com.ma.expensy.saf.** { *; }
