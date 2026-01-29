package com.desmachine

import android.util.Base64
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.ReadableMap
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.DESKeySpec
import javax.crypto.spec.IvParameterSpec

class DesMachineModule(reactContext: ReactApplicationContext) :
  NativeDesMachineSpec(reactContext) {

  private var secretKey: SecretKey? = null
  private var mode: String = MODE_ECB
  private var padding: String = PADDING_PKCS7
  private var outputFormat: String = FORMAT_BASE64
  private var ivSpec: IvParameterSpec? = null

  /**
   * Set the DES machine parameters including key, mode, padding, and output format.
   * @param params ReadableMap containing:
   *   - key: String (required, minimum 8 characters)
   *   - mode: String (optional, default: ECB) - ECB, CBC, CFB, OFB, CTR
   *   - padding: String (optional, default: PKCS7) - PKCS7, ISO10126, ZERO, NONE
   *   - outputFormat: String (optional, default: BASE64) - BASE64, HEX
   */
  override fun setMachineParams(params: ReadableMap) {
    // Extract and validate key
    val key = params.getString("key")
      ?: throw IllegalArgumentException("Key is required")
    require(key.length >= 8) { "DES key must be at least 8 characters long" }

    // Extract optional parameters with defaults
    mode = params.getString("mode") ?: MODE_ECB
    padding = params.getString("padding") ?: PADDING_PKCS7
    outputFormat = params.getString("outputFormat") ?: FORMAT_BASE64

    // Initialize secret key
    val keyBytes = key.toByteArray(Charsets.UTF_8)
    val desKeySpec = DESKeySpec(keyBytes)
    val keyFactory = SecretKeyFactory.getInstance(DES_ALGORITHM)
    secretKey = keyFactory.generateSecret(desKeySpec)

    // Initialize IV for modes that require it (CBC, CFB, OFB, CTR)
    if (mode != MODE_ECB) {
      // Use first 8 bytes of key as IV (DES block size is 8 bytes)
      val ivBytes = keyBytes.copyOf(8)
      ivSpec = IvParameterSpec(ivBytes)
    }
  }

  /**
   * Encrypt the provided plaintext using DES algorithm.
   * @param text The plaintext to encrypt
   * @return Encrypted string in the configured output format (BASE64 or HEX)
   */
  override fun encrypt(text: String): String {
    val key = secretKey
      ?: throw IllegalStateException("DES not initialized. Call setMachineParams() first.")

    val transformation = buildTransformation()
    val cipher = Cipher.getInstance(transformation)

    if (mode == MODE_ECB) {
      cipher.init(Cipher.ENCRYPT_MODE, key)
    } else {
      cipher.init(Cipher.ENCRYPT_MODE, key, ivSpec)
    }

    val inputBytes = applyPaddingIfNeeded(text.toByteArray(Charsets.UTF_8))
    val encryptedBytes = cipher.doFinal(inputBytes)

    return formatOutput(encryptedBytes)
  }

  /**
   * Decrypt the provided ciphertext using DES algorithm.
   * @param text Encrypted string in the configured format (BASE64 or HEX)
   * @return Decrypted plaintext
   */
  override fun decrypt(text: String): String {
    val key = secretKey
      ?: throw IllegalStateException("DES not initialized. Call setMachineParams() first.")

    val transformation = buildTransformation()
    val cipher = Cipher.getInstance(transformation)

    if (mode == MODE_ECB) {
      cipher.init(Cipher.DECRYPT_MODE, key)
    } else {
      cipher.init(Cipher.DECRYPT_MODE, key, ivSpec)
    }

    val encryptedBytes = parseInput(text)
    val decryptedBytes = cipher.doFinal(encryptedBytes)

    return String(removePaddingIfNeeded(decryptedBytes), Charsets.UTF_8)
  }

  /**
   * Build the cipher transformation string based on mode and padding.
   */
  private fun buildTransformation(): String {
    val javaPadding = when (padding) {
      PADDING_PKCS7 -> "PKCS5Padding" // PKCS5 is equivalent to PKCS7 for DES
      PADDING_ISO10126 -> "ISO10126Padding"
      PADDING_ZERO, PADDING_NONE -> "NoPadding"
      else -> "PKCS5Padding"
    }
    return "$DES_ALGORITHM/$mode/$javaPadding"
  }

  /**
   * Apply manual padding for ZERO padding mode.
   */
  private fun applyPaddingIfNeeded(data: ByteArray): ByteArray {
    if (padding != PADDING_ZERO && padding != PADDING_NONE) {
      return data
    }

    val blockSize = 8 // DES block size
    val paddingLength = blockSize - (data.size % blockSize)
    if (paddingLength == blockSize && padding == PADDING_NONE) {
      return data
    }

    val paddedData = ByteArray(data.size + paddingLength)
    System.arraycopy(data, 0, paddedData, 0, data.size)
    // Zero padding: remaining bytes are already 0
    return paddedData
  }

  /**
   * Remove manual padding for ZERO padding mode.
   */
  private fun removePaddingIfNeeded(data: ByteArray): ByteArray {
    if (padding != PADDING_ZERO) {
      return data
    }

    // Find last non-zero byte
    var lastIndex = data.size - 1
    while (lastIndex >= 0 && data[lastIndex] == 0.toByte()) {
      lastIndex--
    }
    return data.copyOf(lastIndex + 1)
  }

  /**
   * Format encrypted bytes to the configured output format.
   */
  private fun formatOutput(bytes: ByteArray): String {
    return when (outputFormat) {
      FORMAT_HEX -> bytes.joinToString("") { "%02x".format(it) }
      else -> Base64.encodeToString(bytes, Base64.NO_WRAP)
    }
  }

  /**
   * Parse input string from the configured format to bytes.
   */
  private fun parseInput(text: String): ByteArray {
    return when (outputFormat) {
      FORMAT_HEX -> text.chunked(2).map { it.toInt(16).toByte() }.toByteArray()
      else -> Base64.decode(text, Base64.NO_WRAP)
    }
  }

  companion object {
    const val NAME = NativeDesMachineSpec.NAME

    private const val DES_ALGORITHM = "DES"

    // Mode constants
    private const val MODE_ECB = "ECB"
    private const val MODE_CBC = "CBC"
    private const val MODE_CFB = "CFB"
    private const val MODE_OFB = "OFB"
    private const val MODE_CTR = "CTR"

    // Padding constants
    private const val PADDING_PKCS7 = "PKCS7"
    private const val PADDING_ISO10126 = "ISO10126"
    private const val PADDING_ZERO = "ZERO"
    private const val PADDING_NONE = "NONE"

    // Output format constants
    private const val FORMAT_BASE64 = "BASE64"
    private const val FORMAT_HEX = "HEX"
  }
}
