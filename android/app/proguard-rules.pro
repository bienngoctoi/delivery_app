# Keep Mapbox and related classes
-keep class com.mapbox.** { *; }
-keep class com.ryanharter.** { *; }
-dontwarn com.mapbox.**
-dontwarn com.ryanharter.**

# Keep Vietmap classes
-keep class vn.vietmap.** { *; }
-dontwarn vn.vietmap.**

# Keep AutoValue annotations
-keep class com.google.auto.value.AutoValue { *; }
-keepclassmembers class * {
    @com.google.auto.value.AutoValue *;
}