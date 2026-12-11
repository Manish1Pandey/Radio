package in.radio;

import android.content.Context;
import android.media.AudioDeviceInfo;
import android.media.AudioManager;
import android.os.Looper;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import qcom.fmradio.FmConfig;
import qcom.fmradio.FmReceiver;
import qcom.fmradio.FmRxEvCallbacksAdaptor;

/**
 * Root process that drives the Qualcomm FM chip. One command per line on stdin, one reply per
 * line on stdout. Closing stdin powers the radio off.
 */
public final class FmHelper {
    private static final int EARPHONES = 0x4;
    private static final int SPEAKER = 0x2;
    private static final int FM_ROUTE = 0x100000;

    private static FmReceiver radio;
    private static Context context;
    private static int output = EARPHONES;
    private static volatile boolean playing;
    private static float volume = -1;

    private static synchronized void say(String line) {
        System.out.println(line);
        System.out.flush();
    }

    private static void audio(String keyValue) throws Exception {
        Class.forName("android.media.AudioSystem")
                .getMethod("setParameters", String.class)
                .invoke(null, keyValue);
    }

    /** The FM path has its own gain, so mirror the media volume that the hardware keys change. */
    private static synchronized void followVolume() throws Exception {
        if (!playing) return;
        AudioManager manager = (AudioManager) context.getSystemService(Context.AUDIO_SERVICE);
        int index = manager.getStreamVolume(AudioManager.STREAM_MUSIC);
        int device = output == SPEAKER
                ? AudioDeviceInfo.TYPE_BUILTIN_SPEAKER : AudioDeviceInfo.TYPE_WIRED_HEADPHONES;
        float next = index == 0 ? 0 : (float) Math.pow(10,
                manager.getStreamVolumeDb(AudioManager.STREAM_MUSIC, index, device) / 20);
        if (next != volume) {
            volume = next;
            audio("fm_volume=" + next);
        }
    }

    private static final FmRxEvCallbacksAdaptor EVENTS = new FmRxEvCallbacksAdaptor() {
        @Override public void FmRxEvEnableReceiver() { say("event enabled"); }
        @Override public void FmRxEvDisableReceiver() { say("event disabled"); }
        @Override public void FmRxEvRadioTuneStatus(int khz) { say("event tuned " + khz); }
        @Override public void FmRxEvSearchComplete(int khz) { say("event found " + khz); }
        @Override public void FmRxEvEnableSlimbus(int status) { say("event slimbus " + status); }
    };

    private static void on() throws Exception {
        FmConfig config = new FmConfig();
        config.setRadioBand(0);
        config.setEmphasis(1);      // 50 us, used in India
        config.setChSpacing(1);     // 100 kHz
        config.setRdsStd(1);        // RDS
        config.setLowerLimit(87500);
        config.setUpperLimit(108000);
        radio = new FmReceiver("/dev/radio0", EVENTS);
        say("ok on " + radio.enable(config, context));
    }

    private static void play() throws Exception {
        if (playing) {
            // handle_fm only starts the audio path; a running one is moved with fm_routing.
            // The chip's audio link must be dropped around the move, or sound returns late.
            radio.EnableSlimbus(0);
            Thread.sleep(10);
            audio("fm_routing=" + (FM_ROUTE | output));
            radio.EnableSlimbus(1);
        } else {
            radio.EnableSlimbus(1);
            Thread.sleep(300);
            audio("handle_fm=" + (FM_ROUTE | output));
        }
        playing = true;
        volume = -1;
        followVolume();
        say("ok play");
    }

    private static void stop() throws Exception {
        playing = false;
        audio("handle_fm=" + output);
        if (radio != null) radio.EnableSlimbus(0);
        say("ok stop");
    }

    private static void off() throws Exception {
        if (radio == null) return;
        stop();
        say("ok off " + radio.disable(context));
        radio = null;
    }

    private static boolean run(String line) throws Exception {
        String[] part = line.trim().split("\\s+");
        switch (part[0]) {
            case "on": on(); break;
            case "tune": say("ok tune " + radio.setStation(Integer.parseInt(part[1]))); break;
            case "seek":
                // If the chip cannot start a search, report where it already is so the app never waits.
                if (!radio.searchStations(0, 1, part[1].equals("up") ? 1 : 0)) {
                    say("event found " + radio.getTunedFrequency());
                }
                break;
            case "signal": say("signal " + radio.getTunedFrequency() + " " + radio.getRssi()); break;
            case "output": output = part[1].equals("speaker") ? SPEAKER : EARPHONES; play(); break;
            case "play": play(); break;
            case "stop": stop(); break;
            case "off": off(); break;
            case "sleep": Thread.sleep(Long.parseLong(part[1])); break;
            case "quit": return false;
            default: say("error unknown " + part[0]);
        }
        return true;
    }

    public static void main(String[] args) throws Exception {
        // qcom.fmradio is on the boot class path (see run.sh), so the driver library must be
        // loaded on behalf of a boot class to use the system linker namespace.
        java.lang.reflect.Method load =
                Runtime.class.getDeclaredMethod("load0", Class.class, String.class);
        load.setAccessible(true);
        load.invoke(Runtime.getRuntime(),
                Class.forName("qcom.fmradio.FmReceiverJNI", false, null),
                "/system_ext/lib64/libqcomfm_jni.so");
        Looper.prepareMainLooper();
        Class<?> thread = Class.forName("android.app.ActivityThread");
        thread.getMethod("initializeMainlineModules").invoke(null);   // telephony services
        Object system = thread.getMethod("systemMain").invoke(null);
        context = (Context) thread.getMethod("getSystemContext").invoke(system);
        new Thread(() -> {
            Looper.prepare();       // FmReceiver creates listeners on the calling thread
            try (BufferedReader in = new BufferedReader(new InputStreamReader(System.in))) {
                String line;
                while ((line = in.readLine()) != null) {
                    try {
                        if (!run(line)) break;
                    } catch (Throwable error) {
                        say("error " + error);
                        error.printStackTrace();
                    }
                }
                off();
            } catch (Exception error) {
                say("error " + error);
            }
            System.exit(0);
        }).start();
        Thread keys = new Thread(() -> {
            while (true) {
                try {
                    followVolume();
                    Thread.sleep(250);
                } catch (Exception error) {
                    // A failed volume read must not end the watcher or reach the app as a reply.
                    try { Thread.sleep(1000); } catch (InterruptedException stop) { return; }
                }
            }
        });
        keys.setDaemon(true);
        keys.start();
        Looper.loop();
    }
}
