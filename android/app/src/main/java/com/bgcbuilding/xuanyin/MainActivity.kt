package com.bgcbuilding.xuanyin

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.ui.Modifier
import androidx.core.view.WindowCompat

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        Assets.init(this)
        MediaConfig.init(this)
        Localizer.init(this)
        Membership.init(this)
        PlayerEngine.init(this)

        enableEdgeToEdge()
        WindowCompat.setDecorFitsSystemWindows(window, false)

        // Screenshot / UI-test hook: `--es demo embed` opens the player on a
        // YouTube-indexed track so the embed can be verified.
        val demoEmbed = intent?.getStringExtra("demo") == "embed"

        setContent {
            Surface(modifier = Modifier.fillMaxSize().background(YTM.bg)) {
                RootView(demoEmbed = demoEmbed)
            }
        }
    }
}
