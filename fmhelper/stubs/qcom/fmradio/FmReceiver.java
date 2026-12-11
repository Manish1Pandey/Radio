package qcom.fmradio;
public class FmReceiver {
    public FmReceiver(String path, FmRxEvCallbacksAdaptor callbacks) {}
    public boolean enable(FmConfig config, android.content.Context context) { return false; }
    public boolean disable(android.content.Context context) { return false; }
    public boolean setStation(int khz) { return false; }
    public boolean searchStations(int mode, int dwell, int direction) { return false; }
    public boolean setInternalAntenna(boolean on) { return false; }
    public void EnableSlimbus(int on) {}
    public int getRssi() { return 0; }
    public int getTunedFrequency() { return 0; }
}
