package com.bgcbuilding.xuanyin

import android.annotation.SuppressLint
import android.view.ViewGroup
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.viewinterop.AndroidView

/**
 * Plays a track through YouTube's official embedded player.
 *
 * The catalogue is a YouTube index, so tracks without a hosted file are played
 * the same way the website plays them: with the public embed player. This is
 * YouTube's supported embedding mechanism, not a workaround.
 */
@SuppressLint("SetJavaScriptEnabled")
@Composable
fun YouTubeEmbedView(sourceId: String, modifier: Modifier = Modifier) {
    val url = remember(sourceId) {
        "https://www.youtube.com/embed/$sourceId" +
            "?autoplay=1&playsinline=1&rel=0&modestbranding=1"
    }

    AndroidView(
        modifier = modifier.background(Color.Black),
        factory = { context ->
            WebView(context).apply {
                layoutParams = ViewGroup.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    ViewGroup.LayoutParams.MATCH_PARENT
                )
                setBackgroundColor(android.graphics.Color.BLACK)
                settings.javaScriptEnabled = true
                settings.mediaPlaybackRequiresUserGesture = false
                settings.domStorageEnabled = true
                settings.loadsImagesAutomatically = true
                webViewClient = WebViewClient()
                loadUrl(url)
            }
        },
        update = { web ->
            if (web.url != url) web.loadUrl(url)
        }
    )
}
