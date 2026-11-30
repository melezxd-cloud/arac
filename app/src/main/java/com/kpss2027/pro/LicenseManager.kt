package com.kpss2027.pro

import android.content.Context
import android.provider.Settings
import java.security.MessageDigest

data class LicenseResult(
    val isValid: Boolean,
    val message: String
)

class LicenseManager(private val context: Context) {

    private val prefs = context.getSharedPreferences("kpss_2027_license_prefs", Context.MODE_PRIVATE)

    private fun norm(k: String) = k.trim().replace('ı','i').replace('İ','I').uppercase(java.util.Locale.ROOT)

    private val allowedKeys = setOf(
        "KPSS2027-LİSANS-PRO",
        "KPSS2027-ONLISANS-PRO",
        "KPSS2027-VIP-AKTIF"
    ).map { norm(it) }.toSet()

    fun getDeviceFingerprint(): String {
        val androidId = Settings.Secure.getString(context.contentResolver, Settings.Secure.ANDROID_ID) ?: "unknown"
        val digest = MessageDigest.getInstance("SHA-256").digest((androidId + "|KPSS2027_SALT").toByteArray())
        return digest.joinToString("") { "%02x".format(it) }.take(16).uppercase()
    }

    fun verifyAndSaveLicense(rawCode: String): LicenseResult {
        val normalized = norm(rawCode)
        if (normalized.isEmpty()) {
            return LicenseResult(false, "Lütfen lisans anahtarını girin.")
        }
        if (normalized !in allowedKeys) {
            return LicenseResult(false, "Geçersiz lisans anahtarı. Lütfen kontrol edin.")
        }

        prefs.edit()
            .putBoolean("is_licensed", true)
            .putString("license_key", normalized)
            .putString("device_fp", getDeviceFingerprint())
            .apply()

        return LicenseResult(true, "Lisans başarıyla etkinleştirildi.")
    }

    fun isLicenseActive(): Boolean {
        val licensed = prefs.getBoolean("is_licensed", false)
        val savedKey = prefs.getString("license_key", "") ?: ""
        val savedFp = prefs.getString("device_fp", "") ?: ""
        return licensed && savedKey in allowedKeys && savedFp == getDeviceFingerprint()
    }

    fun getMaskedKey(): String {
        val key = prefs.getString("license_key", "") ?: ""
        if (key.length <= 4) return "****"
        return "****-" + key.takeLast(4)
    }

    fun clearLicense() {
        prefs.edit().clear().apply()
    }
}
