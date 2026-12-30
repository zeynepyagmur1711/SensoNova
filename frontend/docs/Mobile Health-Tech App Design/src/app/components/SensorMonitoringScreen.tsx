import { useState } from 'react';
import { motion } from 'motion/react';
import { Waves, RotateCw, Heart, Info, TrendingUp, AlertCircle, CheckCircle } from 'lucide-react';
import { LineChart, Line, AreaChart, Area, ResponsiveContainer, XAxis, YAxis, Tooltip } from 'recharts';

interface SensorMonitoringScreenProps {
  onBack?: () => void;
}

type InterpretationStatus = 'normal' | 'attention' | 'alert';

export function SensorMonitoringScreen({ onBack }: SensorMonitoringScreenProps) {
  // EMG data - last 30 seconds
  const emgData = Array.from({ length: 30 }, (_, i) => ({
    time: i,
    value: 35 + Math.sin(i / 3) * 10 + Math.random() * 5,
  }));

  // Gyroscope data - movement intensity over time
  const gyroData = Array.from({ length: 30 }, (_, i) => ({
    time: i,
    x: Math.sin(i / 4) * 0.5 + Math.random() * 0.2,
    y: Math.cos(i / 5) * 0.4 + Math.random() * 0.2,
    z: Math.sin(i / 6) * 0.3 + Math.random() * 0.15,
  }));

  // Heart rate data - last 5 minutes
  const heartRateData = Array.from({ length: 20 }, (_, i) => ({
    time: i,
    value: 75 + Math.sin(i / 2) * 5 + Math.random() * 3,
  }));

  const interpretationConfig = {
    normal: {
      icon: <CheckCircle className="w-4 h-4" />,
      color: 'text-[var(--success)]',
      bg: 'bg-[var(--success)]/10',
    },
    attention: {
      icon: <Info className="w-4 h-4" />,
      color: 'text-[var(--warning)]',
      bg: 'bg-[var(--warning)]/10',
    },
    alert: {
      icon: <AlertCircle className="w-4 h-4" />,
      color: 'text-[var(--destructive)]',
      bg: 'bg-[var(--destructive)]/10',
    },
  };

  const InterpretationBadge = ({ status, label }: { status: InterpretationStatus; label: string }) => {
    const config = interpretationConfig[status];
    return (
      <div className={`flex items-center gap-1.5 px-3 py-1.5 rounded-full ${config.bg} ${config.color} text-xs`}>
        {config.icon}
        <span>{label}</span>
      </div>
    );
  };

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.4 }}
        >
          <h1 className="text-2xl text-foreground">Sensor Monitoring</h1>
          <p className="text-sm text-muted-foreground">Real-time sensor analysis</p>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-4">
        {/* EMG Activity */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-start justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-xl bg-[var(--chart-1)]/10 text-[var(--chart-1)] flex items-center justify-center">
                <Waves className="w-5 h-5" />
              </div>
              <div>
                <h3 className="text-card-foreground">EMG Activity</h3>
                <p className="text-xs text-muted-foreground">Muscle tension monitoring</p>
              </div>
            </div>
            <InterpretationBadge status="normal" label="Normal range" />
          </div>

          {/* Current Value */}
          <div className="flex items-baseline gap-2">
            <span className="text-3xl text-foreground">42.3</span>
            <span className="text-sm text-muted-foreground">µV</span>
            <div className="ml-auto text-right">
              <p className="text-xs text-muted-foreground">Baseline</p>
              <p className="text-sm text-foreground">35-50 µV</p>
            </div>
          </div>

          {/* Chart */}
          <div className="h-32">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={emgData} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
                <defs>
                  <linearGradient id="emgGradient" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="var(--chart-1)" stopOpacity={0.3} />
                    <stop offset="95%" stopColor="var(--chart-1)" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <XAxis
                  key="emg-x-axis"
                  dataKey="time"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                  ticks={[0, 15, 30]}
                />
                <YAxis
                  key="emg-y-axis"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                  domain={[20, 60]}
                />
                <Tooltip
                  key="emg-tooltip"
                  contentStyle={{
                    backgroundColor: 'var(--card)',
                    border: '1px solid var(--border)',
                    borderRadius: '0.75rem',
                    padding: '6px 10px',
                  }}
                  labelStyle={{ fontSize: 10 }}
                  itemStyle={{ fontSize: 10 }}
                />
                <Area
                  key="emg-area"
                  type="monotone"
                  dataKey="value"
                  stroke="var(--chart-1)"
                  strokeWidth={2}
                  fill="url(#emgGradient)"
                />
              </AreaChart>
            </ResponsiveContainer>
          </div>

          <div className="flex items-center justify-between text-xs text-muted-foreground pt-2 border-t border-border">
            <span>30s ago</span>
            <span>Now</span>
          </div>

          {/* AI Interpretation */}
          <div className="bg-[var(--success)]/5 rounded-xl p-3 border border-[var(--success)]/20">
            <div className="flex items-start gap-2">
              <TrendingUp className="w-4 h-4 text-[var(--success)] mt-0.5 flex-shrink-0" />
              <p className="text-sm text-muted-foreground">
                Muscle activity is within your normal baseline range. No signs of tension or dysregulation detected.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Gyroscope - Movement Patterns */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-start justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-xl bg-[var(--chart-3)]/10 text-[var(--chart-3)] flex items-center justify-center">
                <RotateCw className="w-5 h-5" />
              </div>
              <div>
                <h3 className="text-card-foreground">Movement Patterns</h3>
                <p className="text-xs text-muted-foreground">Gyroscope analysis</p>
              </div>
            </div>
            <InterpretationBadge status="attention" label="Slight repetition" />
          </div>

          {/* Current Value */}
          <div className="grid grid-cols-3 gap-3">
            <div className="text-center">
              <p className="text-xs text-muted-foreground mb-1">X-Axis</p>
              <p className="text-lg text-foreground">0.42 g</p>
            </div>
            <div className="text-center">
              <p className="text-xs text-muted-foreground mb-1">Y-Axis</p>
              <p className="text-lg text-foreground">0.38 g</p>
            </div>
            <div className="text-center">
              <p className="text-xs text-muted-foreground mb-1">Z-Axis</p>
              <p className="text-lg text-foreground">0.26 g</p>
            </div>
          </div>

          {/* Chart */}
          <div className="h-32">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={gyroData} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
                <XAxis
                  key="gyro-x-axis"
                  dataKey="time"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                  ticks={[0, 15, 30]}
                />
                <YAxis
                  key="gyro-y-axis"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                  domain={[-1, 1]}
                />
                <Tooltip
                  key="gyro-tooltip"
                  contentStyle={{
                    backgroundColor: 'var(--card)',
                    border: '1px solid var(--border)',
                    borderRadius: '0.75rem',
                    padding: '6px 10px',
                  }}
                  labelStyle={{ fontSize: 10 }}
                  itemStyle={{ fontSize: 10 }}
                />
                <Line
                  key="gyro-x-line"
                  type="monotone"
                  dataKey="x"
                  stroke="var(--chart-1)"
                  strokeWidth={2}
                  dot={false}
                  name="X"
                />
                <Line
                  key="gyro-y-line"
                  type="monotone"
                  dataKey="y"
                  stroke="var(--chart-2)"
                  strokeWidth={2}
                  dot={false}
                  name="Y"
                />
                <Line
                  key="gyro-z-line"
                  type="monotone"
                  dataKey="z"
                  stroke="var(--chart-3)"
                  strokeWidth={2}
                  dot={false}
                  name="Z"
                />
              </LineChart>
            </ResponsiveContainer>
          </div>

          <div className="flex items-center justify-between text-xs text-muted-foreground pt-2 border-t border-border">
            <span>30s ago</span>
            <span>Now</span>
          </div>

          {/* AI Interpretation */}
          <div className="bg-[var(--warning)]/5 rounded-xl p-3 border border-[var(--warning)]/20">
            <div className="flex items-start gap-2">
              <Info className="w-4 h-4 text-[var(--warning)] mt-0.5 flex-shrink-0" />
              <p className="text-sm text-muted-foreground">
                Detected slight repetitive movement pattern in the X-axis. This may indicate self-soothing behavior or fidgeting.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Heart Rate Monitoring */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-start justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-xl bg-[var(--chart-2)]/10 text-[var(--chart-2)] flex items-center justify-center">
                <Heart className="w-5 h-5" />
              </div>
              <div>
                <h3 className="text-card-foreground">Heart Rate</h3>
                <p className="text-xs text-muted-foreground">Cardiovascular monitoring</p>
              </div>
            </div>
            <InterpretationBadge status="normal" label="Stable rhythm" />
          </div>

          {/* Current Value */}
          <div className="flex items-baseline gap-2">
            <span className="text-3xl text-foreground">78</span>
            <span className="text-sm text-muted-foreground">bpm</span>
            <div className="ml-auto text-right">
              <p className="text-xs text-muted-foreground">Resting HR</p>
              <p className="text-sm text-foreground">72-82 bpm</p>
            </div>
          </div>

          {/* Chart */}
          <div className="h-32">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={heartRateData} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
                <defs>
                  <linearGradient id="hrGradient" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="var(--chart-2)" stopOpacity={0.3} />
                    <stop offset="95%" stopColor="var(--chart-2)" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <XAxis
                  key="hr-x-axis"
                  dataKey="time"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                  ticks={[0, 10, 20]}
                />
                <YAxis
                  key="hr-y-axis"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                  domain={[60, 90]}
                />
                <Tooltip
                  key="hr-tooltip"
                  contentStyle={{
                    backgroundColor: 'var(--card)',
                    border: '1px solid var(--border)',
                    borderRadius: '0.75rem',
                    padding: '6px 10px',
                  }}
                  labelStyle={{ fontSize: 10 }}
                  itemStyle={{ fontSize: 10 }}
                />
                <Area
                  key="hr-area"
                  type="monotone"
                  dataKey="value"
                  stroke="var(--chart-2)"
                  strokeWidth={2}
                  fill="url(#hrGradient)"
                />
              </AreaChart>
            </ResponsiveContainer>
          </div>

          <div className="flex items-center justify-between text-xs text-muted-foreground pt-2 border-t border-border">
            <span>5 min ago</span>
            <span>Now</span>
          </div>

          {/* AI Interpretation */}
          <div className="bg-[var(--success)]/5 rounded-xl p-3 border border-[var(--success)]/20">
            <div className="flex items-start gap-2">
              <CheckCircle className="w-4 h-4 text-[var(--success)] mt-0.5 flex-shrink-0" />
              <p className="text-sm text-muted-foreground">
                Heart rate is stable and within normal resting range. No irregularities or signs of stress detected.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Summary Insight */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4, duration: 0.4 }}
          className="bg-gradient-to-br from-[#4a7c9e]/10 to-[#6bb6a0]/10 rounded-2xl p-5 border border-[var(--chart-1)]/20"
        >
          <h4 className="text-foreground mb-2 flex items-center gap-2">
            <TrendingUp className="w-4 h-4" />
            Overall Assessment
          </h4>
          <p className="text-sm text-muted-foreground leading-relaxed">
            Your physiological indicators are mostly stable. We've noted a slight repetitive movement pattern, which is common and not a concern. Continue your normal activities.
          </p>
        </motion.div>
      </div>
    </div>
  );
}
