package com.kpss2027.pro

import android.annotation.SuppressLint
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {

    private lateinit var webView: WebView
    private lateinit var licenseGateLayout: LinearLayout
    private lateinit var licenseCodeInput: EditText
    private lateinit var activateButton: Button
    private lateinit var licenseStatusText: TextView
    private lateinit var licenseManager: LicenseManager

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        licenseManager = LicenseManager(this)

        webView = findViewById(R.id.kpssWebView)
        licenseGateLayout = findViewById(R.id.licenseGateLayout)
        licenseCodeInput = findViewById(R.id.licenseCodeInput)
        activateButton = findViewById(R.id.activateButton)
        licenseStatusText = findViewById(R.id.licenseStatusText)

        setupWebView()

        activateButton.setOnClickListener {
            val enteredKey = licenseCodeInput.text.toString().trim()
            val result = licenseManager.verifyAndSaveLicense(enteredKey)
            if (result.isValid) {
                Toast.makeText(this, result.message, Toast.LENGTH_SHORT).show()
                showLicensedApp()
            } else {
                licenseStatusText.text = result.message
            }
        }

        if (licenseManager.isLicenseActive()) {
            showLicensedApp()
        } else {
            showLicenseGate()
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun setupWebView() {
        val settings: WebSettings = webView.settings
        settings.javaScriptEnabled = true
        settings.domStorageEnabled = true
        settings.databaseEnabled = true
        settings.allowFileAccess = true
        settings.mediaPlaybackRequiresUserGesture = false
        settings.mixedContentMode = WebSettings.MIXED_CONTENT_ALWAYS_ALLOW

        webView.webChromeClient = WebChromeClient()
        webView.webViewClient = object : WebViewClient() {
            override fun onPageFinished(view: WebView?, url: String?) {
                super.onPageFinished(view, url)
                syncLicenseStateToJs()
            }
        }

        webView.addJavascriptInterface(AndroidLicenseBridge(), "AndroidLicense")
    }

    private fun showLicenseGate() {
        licenseGateLayout.visibility = LinearLayout.VISIBLE
        webView.visibility = WebView.GONE
    }

    private fun showLicensedApp() {
        licenseGateLayout.visibility = LinearLayout.GONE
        webView.visibility = WebView.VISIBLE
        if (webView.url.isNullOrEmpty()) {
            webView.loadUrl("file:///android_asset/index.html")
        } else {
            syncLicenseStateToJs()
        }
    }

    private fun syncLicenseStateToJs() {
        val active = licenseManager.isLicenseActive()
        val masked = licenseManager.getMaskedKey()
        val script = """
            window.AndroidLicenseState = {
                isLicensed: $active,
                maskedKey: "$masked",
                platform: "android-kotlin"
            };
        """.trimIndent()
        webView.evaluateJavascript(script, null)
    }

    inner class AndroidLicenseBridge {
        @JavascriptInterface
        fun isLicensed(): Boolean = licenseManager.isLicenseActive()

        @JavascriptInterface
        fun getMaskedKey(): String = licenseManager.getMaskedKey()

        @JavascriptInterface
        fun lockLicense() {
            runOnUiThread {
                licenseManager.clearLicense()
                showLicenseGate()
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        if (webView.visibility == WebView.VISIBLE && webView.canGoBack()) {
            webView.goBack()
        } else {
            super.onBackPressed()
        }
    }
}
