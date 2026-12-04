# flutter_local_notifications: keeps the classes it (de)serialises with Gson
# and its broadcast receivers (actions such as Reply / Skip).
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepattributes Signature
-keepattributes *Annotation*
