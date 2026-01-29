package com.desmachine

import com.facebook.react.bridge.ReactApplicationContext

class DesMachineModule(reactContext: ReactApplicationContext) :
  NativeDesMachineSpec(reactContext) {

  override fun multiply(a: Double, b: Double): Double {
    return a * b
  }

  companion object {
    const val NAME = NativeDesMachineSpec.NAME
  }
}
