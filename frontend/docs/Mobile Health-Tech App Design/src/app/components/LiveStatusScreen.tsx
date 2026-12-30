import { useState } from 'react';
import { motion } from 'motion/react';
import { Activity, TrendingUp, CheckCircle, AlertTriangle, Info, Smile, Meh, Frown, AlertCircle } from 'lucide-react';
import { LineChart, Line, ResponsiveContainer } from 'recharts';

interface LiveStatusScreenProps {
  onBack?: () => void;
  onRequestSupport?: () => void;
}

type RiskLevel = 'low' | 'moderate' | 'elevated';
type MoodState = 'calm' | 'neutral' | 'uncomfortable' | 'stressed' | 'need-support';

export function LiveStatusScreen({ onBack, onRequestSupport }: LiveStatusScreenProps) {
  const [selectedMood, setSelectedMood] = useState<MoodState | null>(null);
  const [currentRisk, setCurrentRisk] = useState<RiskLevel>('low');

  // Simulated trend data for last 10 minutes
  const trendData = [
    { time: 0, value: 45 },
    { time: 1, value: 48 },
    { time: 2, value: 42 },
    { time: 3, value: 46 },
    { time: 4, value: 52 },
    { time: 5, value: 58 },
    { time: 6, value: 55 },
    { time: 7, value: 51 },
    { time: 8, value: 48 },
    { time: 9, value: 46 },
  ];

  const riskConfig = {
    low: {
      icon: <CheckCircle className="w-6 h-6" />,
      label: 'Low Risk',
      description: 'All indicators stable',
      color: 'text-[var(--success)]',
      bg: 'bg-[var(--success)]/10',
      border: 'border-[var(--success)]/20',
    },
    moderate: {
      icon: <Info className="w-6 h-6" />,
      label: 'Moderate Risk',
      description: 'Some patterns detected',
      color: 'text-[var(--warning)]',
      bg: 'bg-[var(--warning)]/10',
      border: 'border-[var(--warning)]/20',
    },
    elevated: {
      icon: <AlertTriangle className="w-6 h-6" />,
      label: 'Elevated Risk',
      description: 'Support recommended',
      color: 'text-[var(--destructive)]',
      bg: 'bg-[var(--destructive)]/10',
      border: 'border-[var(--destructive)]/20',
    },
  };

  const moodOptions = [
    { id: 'calm' as const, label: 'Calm', icon: <Smile className="w-6 h-6" />, color: 'from-[#6bb6a0] to-[#7fa3bc]' },
    { id: 'neutral' as const, label: 'Neutral', icon: <Meh className="w-6 h-6" />, color: 'from-[#9b89c9] to-[#a8c5da]' },
    { id: 'uncomfortable' as const, label: 'Uncomfortable', icon: <Frown className="w-6 h-6" />, color: 'from-[#f2a154] to-[#f2a154]' },
    { id: 'stressed' as const, label: 'Stressed', icon: <AlertCircle className="w-6 h-6" />, color: 'from-[#e74c3c] to-[#d4183d]' },
    { id: 'need-support' as const, label: 'Need Support', icon: <AlertTriangle className="w-6 h-6" />, color: 'from-[#4a7c9e] to-[#6bb6a0]' },
  ];

  const risk = riskConfig[currentRisk];

  const handleMoodSelect = (mood: MoodState) => {
    setSelectedMood(mood);
    // Simulate saving mood report
    setTimeout(() => {
      // Could show confirmation here
    }, 500);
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
          <h1 className="text-2xl text-foreground">Live Status</h1>
          <p className="text-sm text-muted-foreground">Real-time monitoring</p>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-4">
        {/* Current Regulation State */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1, duration: 0.4 }}
          className={`rounded-2xl p-6 border ${risk.bg} ${risk.border}`}
        >
          <div className="flex items-center justify-between mb-4">
            <div className={`${risk.color} flex items-center gap-3`}>
              {risk.icon}
              <div>
                <h2 className="text-xl">{risk.label}</h2>
                <p className="text-sm opacity-80">{risk.description}</p>
              </div>
            </div>
            <motion.div
              animate={{ scale: [1, 1.1, 1] }}
              transition={{ duration: 2, repeat: Infinity }}
            >
              <Activity className={`w-8 h-8 ${risk.color}`} />
            </motion.div>
          </div>

          {/* Current metrics summary */}
          <div className="grid grid-cols-3 gap-3 mt-4 pt-4 border-t border-border">
            <div className="text-center">
              <p className="text-xs text-muted-foreground mb-1">Heart Rate</p>
              <p className="text-lg text-foreground">78 bpm</p>
            </div>
            <div className="text-center">
              <p className="text-xs text-muted-foreground mb-1">EMG Level</p>
              <p className="text-lg text-foreground">42 µV</p>
            </div>
            <div className="text-center">
              <p className="text-xs text-muted-foreground mb-1">Motion</p>
              <p className="text-lg text-foreground">0.3 g</p>
            </div>
          </div>
        </motion.div>

        {/* Trend Visualization */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border"
        >
          <div className="flex items-center justify-between mb-4">
            <h3 className="text-card-foreground">10-Minute Trend</h3>
            <TrendingUp className="w-4 h-4 text-muted-foreground" />
          </div>

          <div className="h-32">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={trendData} margin={{ top: 5, right: 5, left: 5, bottom: 5 }}>
                <Line
                  key="trend-line"
                  type="monotone"
                  dataKey="value"
                  stroke="var(--chart-1)"
                  strokeWidth={3}
                  dot={false}
                />
              </LineChart>
            </ResponsiveContainer>
          </div>

          <div className="flex items-center justify-between mt-3 text-xs text-muted-foreground">
            <span>10 min ago</span>
            <span>Now</span>
          </div>
        </motion.div>

        {/* Intervention Status */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3, duration: 0.4 }}
          className="bg-[var(--info)]/5 rounded-2xl p-5 border border-[var(--info)]/20"
        >
          <div className="flex items-start gap-3">
            <div className="w-10 h-10 rounded-xl bg-[var(--info)]/20 flex items-center justify-center flex-shrink-0">
              <Info className="w-5 h-5 text-[var(--info)]" />
            </div>
            <div className="flex-1">
              <h4 className="text-foreground mb-1">System Status</h4>
              <p className="text-sm text-muted-foreground">
                No intervention needed. Monitoring continues automatically.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Self-Report Section */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div>
            <h3 className="text-card-foreground mb-1">How are you feeling?</h3>
            <p className="text-sm text-muted-foreground">
              Your input helps us understand you better
            </p>
          </div>

          <div className="space-y-2">
            {moodOptions.map((mood) => (
              <motion.button
                key={mood.id}
                whileTap={{ scale: 0.98 }}
                onClick={() => handleMoodSelect(mood.id)}
                className={`w-full p-4 rounded-xl border transition-all ${
                  selectedMood === mood.id
                    ? `bg-gradient-to-r ${mood.color} text-white border-transparent shadow-md`
                    : 'bg-secondary border-border text-secondary-foreground hover:bg-accent'
                }`}
              >
                <div className="flex items-center gap-3">
                  <div className={selectedMood === mood.id ? '' : 'opacity-60'}>
                    {mood.icon}
                  </div>
                  <span className="font-medium">{mood.label}</span>
                  {selectedMood === mood.id && (
                    <motion.div
                      initial={{ scale: 0 }}
                      animate={{ scale: 1 }}
                      className="ml-auto"
                    >
                      <CheckCircle className="w-5 h-5" />
                    </motion.div>
                  )}
                </div>
              </motion.button>
            ))}
          </div>

          {selectedMood && (
            <motion.div
              initial={{ opacity: 0, height: 0 }}
              animate={{ opacity: 1, height: 'auto' }}
              className="pt-3 border-t border-border"
            >
              <p className="text-sm text-[var(--success)] flex items-center gap-2">
                <CheckCircle className="w-4 h-4" />
                Thank you for sharing. Your response has been recorded.
              </p>
            </motion.div>
          )}
        </motion.div>

        {/* Additional Support */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5, duration: 0.4 }}
          className="bg-gradient-to-br from-[#4a7c9e]/10 to-[#6bb6a0]/10 rounded-2xl p-5 border border-[var(--chart-1)]/20 text-center"
        >
          <p className="text-sm text-muted-foreground mb-3">
            Need immediate support?
          </p>
          <motion.button
            whileTap={{ scale: 0.98 }}
            onClick={onRequestSupport}
            className="w-full py-3 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-xl shadow-md"
          >
            Request Support
          </motion.button>
        </motion.div>
      </div>
    </div>
  );
}
