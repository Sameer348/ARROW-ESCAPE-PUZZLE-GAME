package com.yourstudio.arrowpuzzle

import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the Flutter UI and a tiny offline audio bridge:
 * SoundPool for short effects, MediaPlayer for the looping music.
 * All sounds are bundled in res/raw; nothing is streamed or downloaded.
 */
class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val soundIds = mutableMapOf<String, Int>()
    private var music: MediaPlayer? = null
    private var musicRequested = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initSounds()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "arrowpuzzle/audio")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "play" -> {
                        playSfx(call.arguments as? String)
                        result.success(null)
                    }
                    "musicStart" -> {
                        musicRequested = true
                        startMusic()
                        result.success(null)
                    }
                    "musicPause" -> {
                        musicRequested = false
                        music?.let { if (it.isPlaying) it.pause() }
                        result.success(null)
                    }
                    "release" -> {
                        releaseAudio()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun initSounds() {
        if (soundPool != null) return
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val pool = SoundPool.Builder().setMaxStreams(6).setAudioAttributes(attrs).build()
        val raw = mapOf(
            "click" to R.raw.sfx_click,
            "exit" to R.raw.sfx_exit,
            "blocked" to R.raw.sfx_blocked,
            "hint" to R.raw.sfx_hint,
            "complete" to R.raw.sfx_complete,
            "gameOver" to R.raw.sfx_game_over,
            "star" to R.raw.sfx_star,
            "undo" to R.raw.sfx_undo,
        )
        for ((name, res) in raw) soundIds[name] = pool.load(this, res, 1)
        soundPool = pool
    }

    private fun playSfx(name: String?) {
        val id = soundIds[name] ?: return
        soundPool?.play(id, 1f, 1f, 1, 0, 1f)
    }

    private fun startMusic() {
        val player = music ?: MediaPlayer.create(this, R.raw.music_loop)?.also {
            it.isLooping = true
            it.setVolume(0.35f, 0.35f)
            music = it
        } ?: return
        if (!player.isPlaying) player.start()
    }

    private fun releaseAudio() {
        music?.release()
        music = null
        soundPool?.release()
        soundPool = null
        soundIds.clear()
    }

    override fun onPause() {
        super.onPause()
        music?.let { if (it.isPlaying) it.pause() }
    }

    override fun onResume() {
        super.onResume()
        if (musicRequested) startMusic()
    }

    override fun onDestroy() {
        releaseAudio()
        super.onDestroy()
    }
}
