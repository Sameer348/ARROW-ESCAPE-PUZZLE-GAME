# Keep the activity that hosts the audio MethodChannel.
-keep class com.yourstudio.arrowpuzzle.MainActivity { *; }
# Raw sound resources are referenced from code via R.raw, so resource
# shrinking keeps them automatically.
