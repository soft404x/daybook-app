# The notifications plugin persists schedules with Gson and restores them after reboot.
-keepattributes Signature,InnerClasses,EnclosingMethod
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }
-keep class * extends com.google.gson.reflect.TypeToken { *; }
