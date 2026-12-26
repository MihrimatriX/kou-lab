package com.nesnefind;

import android.os.Bundle;

import com.facebook.react.ReactActivity;
import com.facebook.react.ReactActivityDelegate;
import com.facebook.react.defaults.DefaultReactActivityDelegate;

public class MainActivity extends ReactActivity {

  /**
   * Returns the name of the main component registered from JavaScript. This is used to schedule
   * rendering of the component.
   */
  @Override
  protected String getMainComponentName() {
    return "NesneFind";
  }

  /** Derlemede okunan API anahtarini App bilesenine "visionApiKey" ozelligi olarak verir. */
  @Override
  protected ReactActivityDelegate createReactActivityDelegate() {
    return new DefaultReactActivityDelegate(this, getMainComponentName()) {
      @Override
      protected Bundle getLaunchOptions() {
        Bundle secenekler = new Bundle();
        secenekler.putString("visionApiKey", BuildConfig.GOOGLE_VISION_API_KEY);
        return secenekler;
      }
    };
  }
}
