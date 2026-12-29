package org.beartrando.dodgepoint

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicLong
import kotlin.concurrent.thread

/** Звук адаптивной музыки (TASK-279): стерео, 16 бит, куски играют подряд без щелей. */
class PcmOutput(rate: Int) {
    private val chunks = LinkedBlockingQueue<ByteArray>()
    private val received = AtomicLong()

    @Volatile private var paused = false
    @Volatile private var closed = false

    private val track: AudioTrack

    init {
        val format = AudioFormat.Builder()
            .setSampleRate(rate)
            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
            .setChannelMask(AudioFormat.CHANNEL_OUT_STEREO)
            .build()
        val smallest = AudioTrack.getMinBufferSize(rate, AudioFormat.CHANNEL_OUT_STEREO, AudioFormat.ENCODING_PCM_16BIT)
        track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build(),
            )
            .setAudioFormat(format)
            // Пятая часть секунды: дорожка начинает играть, только когда заполнена целиком.
            .setBufferSizeInBytes(maxOf(smallest, rate / 5 * FRAME))
            .setTransferMode(AudioTrack.MODE_STREAM)
            .build()
        track.play()
        thread(name = "adaptive-music") { run() }
    }

    fun write(chunk: ByteArray) {
        received.addAndGet((chunk.size / FRAME).toLong())
        chunks.add(chunk)
    }

    /** Сколько отсчётов ещё не прозвучало. */
    fun queued(): Int = (received.get() - (track.playbackHeadPosition.toLong() and 0xffffffffL)).toInt()

    fun pause(value: Boolean) {
        paused = value
        if (value) track.pause() else track.play()
    }

    /** Дальше этим выводом не пользуются; дорожку освобождает её поток. */
    fun close() {
        closed = true
        track.pause()
        track.flush()
    }

    private fun run() {
        try {
            while (!closed) {
                val chunk = chunks.poll(100, TimeUnit.MILLISECONDS) ?: continue
                var done = 0
                while (done < chunk.size && !closed) {
                    // На паузе запись обрывается на полуслове: остаток — после неё.
                    if (paused) { Thread.sleep(20); continue }
                    val written = track.write(chunk, done, chunk.size - done)
                    if (written < 0) return
                    done += written
                }
            }
        } finally {
            track.release()
        }
    }

    private companion object {
        const val FRAME = 4
    }
}
