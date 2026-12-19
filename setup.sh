#!/bin/bash
set -e
D=android; W=$D/app/src/main/assets/www
mkdir -p $D/app/src/main/java/com/perfume/shop $W/images $D/app/src/main/res/mipmap-xxxhdpi
cp index.html products.json $W/; cp p*.jpg $W/images/; cp icon.png $D/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png
cat > $D/settings.gradle <<'EOF_X'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
rootProject.name = "PerfumeShop"
include ':app'
EOF_X
cat > $D/build.gradle <<'EOF_X'
plugins { id 'com.android.application' version '8.5.2' apply false }
EOF_X
cat > $D/gradle.properties <<'EOF_X'
android.useAndroidX=true
EOF_X
cat > $D/app/build.gradle <<'EOF_X'
plugins { id 'com.android.application' }
android {
    namespace 'com.perfume.shop'
    compileSdk 34
    defaultConfig { applicationId 'com.perfume.shop'; minSdk 21; targetSdk 34; versionCode 1; versionName '1.0' }
    compileOptions { sourceCompatibility JavaVersion.VERSION_17; targetCompatibility JavaVersion.VERSION_17 }
}
dependencies { implementation 'androidx.webkit:webkit:1.11.0' }
EOF_X
cat > $D/app/src/main/AndroidManifest.xml <<'EOF_X'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <uses-permission android:name="android.permission.INTERNET"/>
  <application android:label="متجر العطور" android:icon="@mipmap/ic_launcher" android:theme="@android:style/Theme.DeviceDefault.NoActionBar">
    <activity android:name=".MainActivity" android:exported="true" android:configChanges="orientation|screenSize|keyboardHidden">
      <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
    </activity>
  </application>
</manifest>
EOF_X
cat > $D/app/src/main/java/com/perfume/shop/MainActivity.java <<'EOF_X'
package com.perfume.shop;
import android.app.Activity; import android.content.Intent; import android.net.Uri; import android.os.Bundle;
import android.webkit.*; import androidx.webkit.WebViewAssetLoader;
public class MainActivity extends Activity {
  WebView w;
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    getWindow().setStatusBarColor(0xFF2A2118);
    w = new WebView(this); setContentView(w);
    WebSettings s = w.getSettings(); s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true);
    final WebViewAssetLoader l = new WebViewAssetLoader.Builder()
      .addPathHandler("/", new WebViewAssetLoader.AssetsPathHandler(this)).build();
    w.setWebViewClient(new WebViewClient() {
      @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) { return l.shouldInterceptRequest(r.getUrl()); }
      @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
        Uri u = r.getUrl();
        if ("appassets.androidplatform.net".equals(u.getHost())) return false;
        try { startActivity(new Intent(Intent.ACTION_VIEW, u)); } catch (Exception e) {}
        return true;
      }
    });
    w.loadUrl("https://appassets.androidplatform.net/www/index.html");
  }
  @Override public void onBackPressed() { if (w.canGoBack()) w.goBack(); else super.onBackPressed(); }
}
EOF_X
