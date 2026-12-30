import {
  Bluetooth, Battery, Activity, Zap, Waves, Heart,
  ChevronRight, RefreshCw, Settings2, Gauge, Info
} from 'lucide-react';
import { useState } from 'react';

interface DeviceSettingsScreenProps {
  onBack: () => void;
}

export default function DeviceSettingsScreen({ onBack }: DeviceSettingsScreenProps) {
  const [autoInterventions, setAutoInterventions] = useState(true);
  const [vibrationIntensity, setVibrationIntensity] = useState(60);
  const [pressureIntensity, setPressureIntensity] = useState(50);
  const [sensitivity, setSensitivity] = useState<'low' | 'medium' | 'high'>('medium');
  const [hapticFeedback, setHapticFeedback] = useState(true);

  const batteryLevel = 78;
  const deviceName = 'Sensory Wristband';
  const deviceId = 'SRW-2847';
  const firmwareVersion = '2.4.1';
  const lastSync = '2 min ago';

  return (
    <div className="min-h-screen bg-background pb-20">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-8">
        <button onClick={onBack} className="mb-4 text-white/90 hover:text-white">
          ← Back
        </button>
        <h1 className="text-2xl font-bold mb-1">Device Settings</h1>
        <p className="text-white/80 text-sm">Configure your wristband</p>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* Device Status Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">DEVICE STATUS</h2>
          <div className="bg-card rounded-2xl border border-border p-5 space-y-4">
            {/* Connection Status */}
            <div className="flex items-center justify-between pb-4 border-b border-border">
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-full bg-success/10 flex items-center justify-center">
                  <Bluetooth className="w-5 h-5 text-success" />
                </div>
                <div>
                  <div className="font-medium text-foreground">{deviceName}</div>
                  <div className="text-sm text-muted-foreground">ID: {deviceId}</div>
                </div>
              </div>
              <div className="px-2.5 py-1 bg-success/10 text-success rounded-lg text-xs font-medium">
                Connected
              </div>
            </div>

            {/* Battery */}
            <div className="flex items-center justify-between pb-4 border-b border-border">
              <div className="flex items-center gap-3">
                <Battery className={`w-5 h-5 ${
                  batteryLevel > 50 ? 'text-success' : batteryLevel > 20 ? 'text-warning' : 'text-destructive'
                }`} />
                <div>
                  <div className="text-sm font-medium text-foreground">Battery Level</div>
                  <div className="text-xs text-muted-foreground">Last charged 5 hours ago</div>
                </div>
              </div>
              <div className="text-right">
                <div className="font-semibold text-foreground">{batteryLevel}%</div>
                <div className="text-xs text-muted-foreground">~18 hrs</div>
              </div>
            </div>

            {/* Firmware */}
            <div className="flex items-center justify-between pb-4 border-b border-border">
              <div>
                <div className="text-sm font-medium text-foreground">Firmware Version</div>
                <div className="text-xs text-muted-foreground">Up to date</div>
              </div>
              <div className="text-sm text-muted-foreground">{firmwareVersion}</div>
            </div>

            {/* Last Sync */}
            <div className="flex items-center justify-between">
              <div className="text-sm font-medium text-foreground">Last Synced</div>
              <div className="flex items-center gap-2 text-sm text-muted-foreground">
                <span>{lastSync}</span>
                <button className="p-1 hover:bg-muted rounded">
                  <RefreshCw className="w-4 h-4" />
                </button>
              </div>
            </div>
          </div>
        </div>

        {/* Automatic Interventions */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">AUTOMATIC INTERVENTION</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <div className="px-5 py-4 border-b border-border">
              <div className="flex items-center justify-between mb-3">
                <div className="flex items-center gap-3">
                  <Zap className={`w-5 h-5 ${autoInterventions ? 'text-success' : 'text-muted-foreground'}`} />
                  <div>
                    <div className="font-medium text-foreground">Auto-Interventions</div>
                    <div className="text-sm text-muted-foreground">Respond automatically to dysregulation</div>
                  </div>
                </div>
                <button
                  onClick={() => setAutoInterventions(!autoInterventions)}
                  className={`w-12 h-7 rounded-full transition-colors ${
                    autoInterventions ? 'bg-success' : 'bg-muted'
                  }`}
                >
                  <div
                    className={`w-5 h-5 rounded-full bg-white shadow-md transition-transform ${
                      autoInterventions ? 'translate-x-6' : 'translate-x-1'
                    }`}
                  />
                </button>
              </div>
              {autoInterventions && (
                <div className="bg-success/5 border border-success/20 rounded-xl p-3 flex items-start gap-2">
                  <Info className="w-4 h-4 text-success flex-shrink-0 mt-0.5" />
                  <p className="text-xs text-foreground/80">
                    Device will automatically deliver interventions when dysregulation patterns are detected
                  </p>
                </div>
              )}
            </div>

            {/* Sensitivity */}
            <div className="px-5 py-4">
              <div className="flex items-center justify-between mb-3">
                <div>
                  <div className="font-medium text-foreground">Detection Sensitivity</div>
                  <div className="text-sm text-muted-foreground">How quickly to detect patterns</div>
                </div>
                <div className="px-2.5 py-1 bg-muted rounded-lg text-sm font-medium text-foreground capitalize">
                  {sensitivity}
                </div>
              </div>
              <div className="grid grid-cols-3 gap-2">
                {(['low', 'medium', 'high'] as const).map((level) => (
                  <button
                    key={level}
                    onClick={() => setSensitivity(level)}
                    className={`py-2 px-3 rounded-lg text-sm font-medium transition-colors ${
                      sensitivity === level
                        ? 'bg-primary text-primary-foreground'
                        : 'bg-muted text-muted-foreground hover:bg-muted/80'
                    }`}
                  >
                    {level.charAt(0).toUpperCase() + level.slice(1)}
                  </button>
                ))}
              </div>
            </div>
          </div>
        </div>

        {/* Intervention Preferences */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">INTERVENTION PREFERENCES</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            {/* Vibration Intensity */}
            <div className="px-5 py-4 border-b border-border">
              <div className="flex items-center justify-between mb-3">
                <div className="flex items-center gap-3">
                  <Waves className="w-5 h-5 text-[#9b89c9]" />
                  <div>
                    <div className="font-medium text-foreground">Vibration Intensity</div>
                    <div className="text-sm text-muted-foreground">Calming vibration strength</div>
                  </div>
                </div>
                <div className="text-sm font-semibold text-foreground">{vibrationIntensity}%</div>
              </div>
              <input
                type="range"
                min="0"
                max="100"
                step="10"
                value={vibrationIntensity}
                onChange={(e) => setVibrationIntensity(Number(e.target.value))}
                className="w-full h-2 bg-muted rounded-full appearance-none cursor-pointer [&::-webkit-slider-thumb]:appearance-none [&::-webkit-slider-thumb]:w-5 [&::-webkit-slider-thumb]:h-5 [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:bg-primary [&::-webkit-slider-thumb]:cursor-pointer"
                style={{
                  background: `linear-gradient(to right, var(--primary) 0%, var(--primary) ${vibrationIntensity}%, var(--muted) ${vibrationIntensity}%, var(--muted) 100%)`
                }}
              />
              <div className="flex justify-between mt-2">
                <span className="text-xs text-muted-foreground">Light</span>
                <span className="text-xs text-muted-foreground">Strong</span>
              </div>
            </div>

            {/* Pressure Intensity */}
            <div className="px-5 py-4 border-b border-border">
              <div className="flex items-center justify-between mb-3">
                <div className="flex items-center gap-3">
                  <Activity className="w-5 h-5 text-[#6bb6a0]" />
                  <div>
                    <div className="font-medium text-foreground">Pressure Intensity</div>
                    <div className="text-sm text-muted-foreground">Deep pressure strength</div>
                  </div>
                </div>
                <div className="text-sm font-semibold text-foreground">{pressureIntensity}%</div>
              </div>
              <input
                type="range"
                min="0"
                max="100"
                step="10"
                value={pressureIntensity}
                onChange={(e) => setPressureIntensity(Number(e.target.value))}
                className="w-full h-2 bg-muted rounded-full appearance-none cursor-pointer [&::-webkit-slider-thumb]:appearance-none [&::-webkit-slider-thumb]:w-5 [&::-webkit-slider-thumb]:h-5 [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:bg-primary [&::-webkit-slider-thumb]:cursor-pointer"
                style={{
                  background: `linear-gradient(to right, var(--primary) 0%, var(--primary) ${pressureIntensity}%, var(--muted) ${pressureIntensity}%, var(--muted) 100%)`
                }}
              />
              <div className="flex justify-between mt-2">
                <span className="text-xs text-muted-foreground">Gentle</span>
                <span className="text-xs text-muted-foreground">Firm</span>
              </div>
            </div>

            {/* Haptic Feedback */}
            <div className="px-5 py-4">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <Gauge className="w-5 h-5 text-muted-foreground" />
                  <div>
                    <div className="font-medium text-foreground">Haptic Feedback</div>
                    <div className="text-sm text-muted-foreground">Vibrate on button press</div>
                  </div>
                </div>
                <button
                  onClick={() => setHapticFeedback(!hapticFeedback)}
                  className={`w-12 h-7 rounded-full transition-colors ${
                    hapticFeedback ? 'bg-success' : 'bg-muted'
                  }`}
                >
                  <div
                    className={`w-5 h-5 rounded-full bg-white shadow-md transition-transform ${
                      hapticFeedback ? 'translate-x-6' : 'translate-x-1'
                    }`}
                  />
                </button>
              </div>
            </div>
          </div>
        </div>

        {/* Sensor Calibration */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">SENSOR CALIBRATION</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Activity className="w-5 h-5 text-[#4a7c9e]" />
                <div className="text-left">
                  <div className="font-medium text-foreground">EMG Sensor</div>
                  <div className="text-sm text-muted-foreground">Last calibrated 2 days ago</div>
                </div>
              </div>
              <div className="flex items-center gap-2">
                <span className="text-xs px-2 py-1 bg-success/10 text-success rounded font-medium">Optimal</span>
                <ChevronRight className="w-5 h-5 text-muted-foreground" />
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Heart className="w-5 h-5 text-[#f2a154]" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Heart Rate Sensor</div>
                  <div className="text-sm text-muted-foreground">Last calibrated 1 week ago</div>
                </div>
              </div>
              <div className="flex items-center gap-2">
                <span className="text-xs px-2 py-1 bg-success/10 text-success rounded font-medium">Good</span>
                <ChevronRight className="w-5 h-5 text-muted-foreground" />
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="flex items-center gap-3">
                <Settings2 className="w-5 h-5 text-[#9b89c9]" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Gyroscope</div>
                  <div className="text-sm text-muted-foreground">Last calibrated 3 days ago</div>
                </div>
              </div>
              <div className="flex items-center gap-2">
                <span className="text-xs px-2 py-1 bg-success/10 text-success rounded font-medium">Optimal</span>
                <ChevronRight className="w-5 h-5 text-muted-foreground" />
              </div>
            </button>
          </div>
        </div>

        {/* Advanced Settings */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">ADVANCED</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="text-left">
                <div className="font-medium text-foreground">Intervention Duration</div>
                <div className="text-sm text-muted-foreground">Default length for auto-interventions</div>
              </div>
              <div className="flex items-center gap-2">
                <span className="text-sm text-foreground">3 min</span>
                <ChevronRight className="w-5 h-5 text-muted-foreground" />
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="text-left">
                <div className="font-medium text-foreground">Recovery Period</div>
                <div className="text-sm text-muted-foreground">Wait time between interventions</div>
              </div>
              <div className="flex items-center gap-2">
                <span className="text-sm text-foreground">10 min</span>
                <ChevronRight className="w-5 h-5 text-muted-foreground" />
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="text-left">
                <div className="font-medium text-foreground">Factory Reset</div>
                <div className="text-sm text-muted-foreground">Reset device to default settings</div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Safety Notice */}
        <div className="bg-info/5 border border-info/20 rounded-2xl p-4">
          <div className="flex items-start gap-3">
            <Info className="w-5 h-5 text-info flex-shrink-0 mt-0.5" />
            <div>
              <h4 className="font-medium text-foreground mb-1">Safety Notice</h4>
              <p className="text-sm text-muted-foreground">
                Changes to intervention settings may affect device performance. Consult with your therapist before making significant adjustments.
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
