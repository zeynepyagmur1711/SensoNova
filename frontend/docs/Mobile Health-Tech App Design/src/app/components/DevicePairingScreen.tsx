import { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import {
  Bluetooth,
  BluetoothSearching,
  Battery,
  BatteryCharging,
  Wifi,
  WifiOff,
  CheckCircle,
  XCircle,
  AlertCircle,
  Waves,
  Activity,
  Heart,
  RotateCw
} from 'lucide-react';

interface DevicePairingScreenProps {
  onBack?: () => void;
}

type ConnectionState = 'disconnected' | 'searching' | 'found' | 'connected' | 'error';

export function DevicePairingScreen({ onBack }: DevicePairingScreenProps) {
  const [connectionState, setConnectionState] = useState<ConnectionState>('disconnected');
  const [batteryLevel, setBatteryLevel] = useState(78);
  const [isCharging, setIsCharging] = useState(false);

  // Simulated device
  const connectedDevice = {
    name: 'Sensory Wristband',
    id: 'SW-4A7C9E',
    firmwareVersion: 'v2.3.1',
  };

  // Sensor status
  const sensorStatus = [
    { id: 'emg', name: 'EMG Sensor', icon: <Waves className="w-4 h-4" />, status: 'active' as const },
    { id: 'gyro', name: 'Gyroscope', icon: <RotateCw className="w-4 h-4" />, status: 'active' as const },
    { id: 'hr', name: 'Heart Rate', icon: <Heart className="w-4 h-4" />, status: 'active' as const },
  ];

  const handleConnect = () => {
    setConnectionState('searching');
    setTimeout(() => {
      setConnectionState('found');
      setTimeout(() => {
        setConnectionState('connected');
      }, 1500);
    }, 2000);
  };

  const handleDisconnect = () => {
    setConnectionState('disconnected');
  };

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.4 }}
        >
          <div className="flex items-center gap-3 mb-2">
            <div className="w-10 h-10 rounded-xl bg-primary/10 text-primary flex items-center justify-center">
              <Bluetooth className="w-5 h-5" />
            </div>
            <div>
              <h1 className="text-2xl text-foreground">Device Pairing</h1>
            </div>
          </div>
          <p className="text-sm text-muted-foreground">
            {connectionState === 'connected'
              ? 'Your wristband is connected'
              : 'Connect your sensory wristband'}
          </p>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-4">
        <AnimatePresence mode="wait">
          {/* Disconnected State */}
          {connectionState === 'disconnected' && (
            <motion.div
              key="disconnected"
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -10 }}
              transition={{ duration: 0.3 }}
              className="space-y-4"
            >
              {/* Status Card */}
              <div className="bg-card rounded-2xl p-8 border border-border text-center space-y-4">
                <div className="flex justify-center">
                  <div className="w-20 h-20 rounded-full bg-muted flex items-center justify-center">
                    <WifiOff className="w-10 h-10 text-muted-foreground" />
                  </div>
                </div>
                <div>
                  <h3 className="text-card-foreground mb-1">No Device Connected</h3>
                  <p className="text-sm text-muted-foreground">
                    Make sure your wristband is nearby and turned on
                  </p>
                </div>
              </div>

              {/* Instructions */}
              <div className="bg-[var(--info)]/5 rounded-2xl p-5 border border-[var(--info)]/20 space-y-3">
                <h4 className="text-foreground">Before You Connect</h4>
                <ul className="space-y-2 text-sm text-muted-foreground">
                  <li className="flex items-start gap-2">
                    <div className="w-1.5 h-1.5 rounded-full bg-[var(--info)] mt-1.5 flex-shrink-0" />
                    <span>Ensure Bluetooth is enabled on your device</span>
                  </li>
                  <li className="flex items-start gap-2">
                    <div className="w-1.5 h-1.5 rounded-full bg-[var(--info)] mt-1.5 flex-shrink-0" />
                    <span>Place the wristband within 3 feet (1 meter)</span>
                  </li>
                  <li className="flex items-start gap-2">
                    <div className="w-1.5 h-1.5 rounded-full bg-[var(--info)] mt-1.5 flex-shrink-0" />
                    <span>Check that the wristband is charged</span>
                  </li>
                </ul>
              </div>

              {/* Connect Button */}
              <motion.button
                whileTap={{ scale: 0.98 }}
                onClick={handleConnect}
                className="w-full py-4 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-xl shadow-lg flex items-center justify-center gap-2"
              >
                <BluetoothSearching className="w-5 h-5" />
                Search for Device
              </motion.button>
            </motion.div>
          )}

          {/* Searching State */}
          {connectionState === 'searching' && (
            <motion.div
              key="searching"
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -10 }}
              transition={{ duration: 0.3 }}
              className="space-y-4"
            >
              <div className="bg-card rounded-2xl p-8 border border-border text-center space-y-4">
                <div className="flex justify-center">
                  <motion.div
                    animate={{ rotate: 360 }}
                    transition={{ duration: 2, repeat: Infinity, ease: 'linear' }}
                    className="w-20 h-20 rounded-full bg-primary/10 flex items-center justify-center"
                  >
                    <BluetoothSearching className="w-10 h-10 text-primary" />
                  </motion.div>
                </div>
                <div>
                  <h3 className="text-card-foreground mb-1">Searching for Devices...</h3>
                  <p className="text-sm text-muted-foreground">
                    Make sure your wristband is turned on
                  </p>
                </div>
              </div>

              <motion.button
                whileTap={{ scale: 0.98 }}
                onClick={() => setConnectionState('disconnected')}
                className="w-full py-3 px-6 bg-secondary text-secondary-foreground rounded-xl"
              >
                Cancel
              </motion.button>
            </motion.div>
          )}

          {/* Found State */}
          {connectionState === 'found' && (
            <motion.div
              key="found"
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -10 }}
              transition={{ duration: 0.3 }}
              className="space-y-4"
            >
              <h3 className="text-foreground">Available Devices</h3>

              <motion.div
                initial={{ scale: 0.95 }}
                animate={{ scale: 1 }}
                className="bg-card rounded-2xl p-5 border border-primary shadow-md"
              >
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <div className="w-12 h-12 rounded-xl bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center">
                      <Waves className="w-6 h-6 text-white" />
                    </div>
                    <div>
                      <h4 className="text-card-foreground">{connectedDevice.name}</h4>
                      <p className="text-sm text-muted-foreground">{connectedDevice.id}</p>
                    </div>
                  </div>
                  <motion.div
                    animate={{ scale: [1, 1.2, 1] }}
                    transition={{ duration: 1.5, repeat: Infinity }}
                  >
                    <div className="w-3 h-3 rounded-full bg-primary" />
                  </motion.div>
                </div>
                <div className="mt-4 text-center">
                  <p className="text-sm text-muted-foreground">Connecting...</p>
                </div>
              </motion.div>
            </motion.div>
          )}

          {/* Connected State */}
          {connectionState === 'connected' && (
            <motion.div
              key="connected"
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -10 }}
              transition={{ duration: 0.3 }}
              className="space-y-4"
            >
              {/* Success Banner */}
              <motion.div
                initial={{ scale: 0.95, opacity: 0 }}
                animate={{ scale: 1, opacity: 1 }}
                transition={{ delay: 0.2 }}
                className="bg-[var(--success)]/10 rounded-2xl p-4 border border-[var(--success)]/20 flex items-center gap-3"
              >
                <CheckCircle className="w-5 h-5 text-[var(--success)]" />
                <div>
                  <h4 className="text-foreground">Connection Successful</h4>
                  <p className="text-sm text-muted-foreground">All sensors are online</p>
                </div>
              </motion.div>

              {/* Device Card */}
              <div className="bg-card rounded-2xl p-5 border border-border space-y-4">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <div className="w-14 h-14 rounded-xl bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center">
                      <Waves className="w-7 h-7 text-white" />
                    </div>
                    <div>
                      <h3 className="text-card-foreground">{connectedDevice.name}</h3>
                      <p className="text-sm text-muted-foreground">{connectedDevice.id}</p>
                    </div>
                  </div>
                  <div className="flex items-center gap-1.5 text-[var(--success)]">
                    <div className="w-2 h-2 rounded-full bg-[var(--success)]" />
                    <span className="text-sm">Connected</span>
                  </div>
                </div>

                {/* Battery Level */}
                <div className="space-y-2">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-2 text-muted-foreground">
                      {isCharging ? (
                        <BatteryCharging className="w-4 h-4" />
                      ) : (
                        <Battery className="w-4 h-4" />
                      )}
                      <span className="text-sm">Battery</span>
                    </div>
                    <span className="text-sm text-foreground">{batteryLevel}%</span>
                  </div>
                  <div className="h-2 bg-secondary rounded-full overflow-hidden">
                    <div
                      className={`h-full rounded-full ${
                        batteryLevel > 50 ? 'bg-[var(--success)]' :
                        batteryLevel > 20 ? 'bg-[var(--warning)]' :
                        'bg-[var(--destructive)]'
                      }`}
                      style={{ width: `${batteryLevel}%` }}
                    />
                  </div>
                </div>

                {/* Firmware Version */}
                <div className="pt-2 border-t border-border">
                  <div className="flex items-center justify-between text-sm">
                    <span className="text-muted-foreground">Firmware</span>
                    <span className="text-foreground">{connectedDevice.firmwareVersion}</span>
                  </div>
                </div>
              </div>

              {/* Sensor Status */}
              <div className="bg-card rounded-2xl p-5 border border-border space-y-4">
                <h3 className="text-card-foreground">Sensor Status</h3>
                <div className="space-y-3">
                  {sensorStatus.map((sensor) => (
                    <div key={sensor.id} className="flex items-center justify-between">
                      <div className="flex items-center gap-3">
                        <div className={`w-10 h-10 rounded-xl flex items-center justify-center ${
                          sensor.status === 'active' ? 'bg-[var(--success)]/10 text-[var(--success)]' :
                          sensor.status === 'inactive' ? 'bg-muted text-muted-foreground' :
                          'bg-[var(--destructive)]/10 text-[var(--destructive)]'
                        }`}>
                          {sensor.icon}
                        </div>
                        <span className="text-sm text-foreground">{sensor.name}</span>
                      </div>
                      <div className="flex items-center gap-2">
                        {sensor.status === 'active' && (
                          <>
                            <div className="w-2 h-2 rounded-full bg-[var(--success)]" />
                            <span className="text-sm text-[var(--success)]">Active</span>
                          </>
                        )}
                        {sensor.status === 'inactive' && (
                          <>
                            <div className="w-2 h-2 rounded-full bg-muted-foreground" />
                            <span className="text-sm text-muted-foreground">Inactive</span>
                          </>
                        )}
                        {sensor.status === 'error' && (
                          <>
                            <XCircle className="w-4 h-4 text-[var(--destructive)]" />
                            <span className="text-sm text-[var(--destructive)]">Error</span>
                          </>
                        )}
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              {/* Disconnect Button */}
              <motion.button
                whileTap={{ scale: 0.98 }}
                onClick={handleDisconnect}
                className="w-full py-3 px-6 bg-destructive/10 text-destructive rounded-xl border border-destructive/20"
              >
                Disconnect Device
              </motion.button>
            </motion.div>
          )}

          {/* Error State */}
          {connectionState === 'error' && (
            <motion.div
              key="error"
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -10 }}
              transition={{ duration: 0.3 }}
              className="space-y-4"
            >
              <div className="bg-[var(--destructive)]/10 rounded-2xl p-6 border border-[var(--destructive)]/20 text-center space-y-4">
                <div className="flex justify-center">
                  <div className="w-16 h-16 rounded-full bg-[var(--destructive)]/20 flex items-center justify-center">
                    <AlertCircle className="w-8 h-8 text-[var(--destructive)]" />
                  </div>
                </div>
                <div>
                  <h3 className="text-foreground mb-2">Connection Failed</h3>
                  <p className="text-sm text-muted-foreground">
                    Unable to connect to the wristband. Please try again.
                  </p>
                </div>
              </div>

              <motion.button
                whileTap={{ scale: 0.98 }}
                onClick={handleConnect}
                className="w-full py-4 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-xl shadow-lg"
              >
                Try Again
              </motion.button>
            </motion.div>
          )}
        </AnimatePresence>
      </div>
    </div>
  );
}
