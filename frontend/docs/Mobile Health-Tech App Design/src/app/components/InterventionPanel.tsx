import { useState } from 'react';
import { motion } from 'motion/react';
import { Waves, Vibrate } from 'lucide-react';

interface InterventionPanelProps {
  status: 'stable' | 'alert' | 'intervention';
}

export function InterventionPanel({ status }: InterventionPanelProps) {
  const [deepPressureActive, setDeepPressureActive] = useState(false);
  const [vibrationActive, setVibrationActive] = useState(false);

  return (
    <div className="bg-card rounded-2xl p-5 border border-border space-y-4">
      <div className="flex items-center justify-between">
        <h3 className="text-card-foreground">Interventions</h3>
        {status === 'intervention' && (
          <motion.div
            animate={{ opacity: [0.5, 1, 0.5] }}
            transition={{ duration: 2, repeat: Infinity }}
            className="w-2 h-2 rounded-full bg-[var(--info)]"
          />
        )}
      </div>

      <div className="grid grid-cols-2 gap-3">
        {/* Deep Pressure */}
        <motion.button
          whileTap={{ scale: 0.95 }}
          onClick={() => setDeepPressureActive(!deepPressureActive)}
          className={`relative overflow-hidden p-4 rounded-xl border transition-all ${
            deepPressureActive
              ? 'bg-[var(--chart-1)] border-[var(--chart-1)] text-white'
              : 'bg-secondary border-border text-secondary-foreground'
          }`}
        >
          <div className="flex flex-col items-center gap-2">
            <Waves className="w-6 h-6" />
            <span className="text-sm">Deep Pressure</span>
          </div>
          {deepPressureActive && (
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: [0.3, 0.6, 0.3] }}
              transition={{ duration: 1.5, repeat: Infinity }}
              className="absolute inset-0 bg-white/20"
            />
          )}
        </motion.button>

        {/* Vibration */}
        <motion.button
          whileTap={{ scale: 0.95 }}
          onClick={() => setVibrationActive(!vibrationActive)}
          className={`relative overflow-hidden p-4 rounded-xl border transition-all ${
            vibrationActive
              ? 'bg-[var(--chart-3)] border-[var(--chart-3)] text-white'
              : 'bg-secondary border-border text-secondary-foreground'
          }`}
        >
          <div className="flex flex-col items-center gap-2">
            <Vibrate className="w-6 h-6" />
            <span className="text-sm">Vibration</span>
          </div>
          {vibrationActive && (
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: [0.3, 0.6, 0.3] }}
              transition={{ duration: 0.8, repeat: Infinity }}
              className="absolute inset-0 bg-white/20"
            />
          )}
        </motion.button>
      </div>

      {(deepPressureActive || vibrationActive) && (
        <motion.div
          initial={{ opacity: 0, height: 0 }}
          animate={{ opacity: 1, height: 'auto' }}
          className="pt-2"
        >
          <div className="flex items-center gap-2 px-3 py-2 bg-[var(--info)]/10 text-[var(--info)] rounded-xl text-sm">
            <div className="w-1.5 h-1.5 rounded-full bg-[var(--info)]" />
            Intervention in progress
          </div>
        </motion.div>
      )}
    </div>
  );
}
