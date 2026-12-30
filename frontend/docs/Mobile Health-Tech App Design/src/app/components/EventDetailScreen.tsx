import { useState } from 'react';
import { motion } from 'motion/react';
import {
  Clock,
  TrendingUp,
  AlertCircle,
  Waves,
  Heart,
  Activity,
  CheckCircle,
  MessageSquare,
  Info,
  Zap,
  BarChart2
} from 'lucide-react';
import { LineChart, Line, ResponsiveContainer, XAxis, YAxis, ReferenceLine, Tooltip } from 'recharts';

interface EventDetailScreenProps {
  onBack?: () => void;
}

export function EventDetailScreen({ onBack }: EventDetailScreenProps) {
  const [userFeedback, setUserFeedback] = useState('');
  const [feedbackSubmitted, setFeedbackSubmitted] = useState(false);

  // Event data
  const event = {
    id: 'EVT-2026-04-11-1430',
    timestamp: new Date('2026-04-11T14:30:00'),
    duration: 15, // minutes from detection to baseline
    severity: 'moderate' as const,
    detectedPattern: 'Elevated muscle tension with irregular motion',
    interventionType: 'Deep Pressure',
    interventionDuration: 5,
    interventionIntensity: 'Medium',
    result: 'effective' as const,
    recoveryTime: 8,
  };

  // Pre-event signal data (5 minutes before event)
  const preEventData = Array.from({ length: 30 }, (_, i) => ({
    time: i - 30,
    emg: 35 + (i / 30) * 20 + Math.random() * 3,
    hr: 75 + (i / 30) * 8 + Math.random() * 2,
    motion: 0.3 + (i / 30) * 0.8 + Math.random() * 0.1,
  }));

  // Post-intervention data
  const postEventData = Array.from({ length: 20 }, (_, i) => ({
    time: i,
    emg: 55 - (i / 20) * 18 + Math.random() * 2,
    hr: 83 - (i / 20) * 8 + Math.random() * 2,
    motion: 1.1 - (i / 20) * 0.8 + Math.random() * 0.1,
  }));

  const formatTime = (date: Date) => {
    return date.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });
  };

  const formatDate = (date: Date) => {
    return date.toLocaleDateString('en-US', { month: 'long', day: 'numeric', year: 'numeric' });
  };

  const handleFeedbackSubmit = () => {
    if (userFeedback.trim()) {
      setFeedbackSubmitted(true);
      // Simulate saving feedback
      setTimeout(() => {
        setUserFeedback('');
      }, 2000);
    }
  };

  const severityConfig = {
    low: { color: 'text-[var(--success)]', bg: 'bg-[var(--success)]/10', label: 'Low Severity' },
    moderate: { color: 'text-[var(--warning)]', bg: 'bg-[var(--warning)]/10', label: 'Moderate Severity' },
    high: { color: 'text-[var(--destructive)]', bg: 'bg-[var(--destructive)]/10', label: 'High Severity' },
  };

  const severity = severityConfig[event.severity];

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.4 }}
        >
          <h1 className="text-2xl text-foreground">Event Details</h1>
          <p className="text-sm text-muted-foreground">Dysregulation event analysis</p>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-4">
        {/* Event Header Card */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-start justify-between">
            <div>
              <div className="flex items-center gap-2 mb-2">
                <Clock className="w-4 h-4 text-muted-foreground" />
                <span className="text-sm text-muted-foreground">{formatDate(event.timestamp)}</span>
              </div>
              <h2 className="text-xl text-foreground">{formatTime(event.timestamp)}</h2>
              <p className="text-sm text-muted-foreground mt-1">Event ID: {event.id}</p>
            </div>
            <div className={`px-3 py-1.5 rounded-full ${severity.bg} ${severity.color} text-xs flex items-center gap-1.5`}>
              <AlertCircle className="w-3 h-3" />
              {severity.label}
            </div>
          </div>

          <div className="grid grid-cols-2 gap-3 pt-3 border-t border-border">
            <div>
              <p className="text-xs text-muted-foreground mb-1">Duration</p>
              <p className="text-lg text-foreground">{event.duration} min</p>
            </div>
            <div>
              <p className="text-xs text-muted-foreground mb-1">Recovery</p>
              <p className="text-lg text-foreground">{event.recoveryTime} min</p>
            </div>
          </div>
        </motion.div>

        {/* Pre-Event Signals */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-center gap-2">
            <TrendingUp className="w-5 h-5 text-[var(--chart-1)]" />
            <h3 className="text-card-foreground">Signal Changes Before Event</h3>
          </div>

          <div className="space-y-3">
            {/* EMG Chart */}
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2">
                  <Waves className="w-4 h-4 text-[var(--chart-1)]" />
                  <span className="text-sm text-muted-foreground">EMG Activity</span>
                </div>
                <span className="text-sm text-foreground">35 → 55 µV</span>
              </div>
              <div className="h-20">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={preEventData} margin={{ top: 5, right: 5, left: -25, bottom: 5 }}>
                    <XAxis dataKey="time" hide />
                    <YAxis domain={[20, 60]} tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }} />
                    <ReferenceLine y={50} stroke="var(--destructive)" strokeDasharray="3 3" opacity={0.5} />
                    <Line
                      key="emg-pre-event"
                      type="monotone"
                      dataKey="emg"
                      stroke="var(--chart-1)"
                      strokeWidth={2}
                      dot={false}
                    />
                  </LineChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* Heart Rate Chart */}
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2">
                  <Heart className="w-4 h-4 text-[var(--chart-2)]" />
                  <span className="text-sm text-muted-foreground">Heart Rate</span>
                </div>
                <span className="text-sm text-foreground">75 → 83 bpm</span>
              </div>
              <div className="h-20">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={preEventData} margin={{ top: 5, right: 5, left: -25, bottom: 5 }}>
                    <XAxis dataKey="time" hide />
                    <YAxis domain={[65, 90]} tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }} />
                    <ReferenceLine y={85} stroke="var(--destructive)" strokeDasharray="3 3" opacity={0.5} />
                    <Line
                      key="hr-pre-event"
                      type="monotone"
                      dataKey="hr"
                      stroke="var(--chart-2)"
                      strokeWidth={2}
                      dot={false}
                    />
                  </LineChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* Motion Chart */}
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2">
                  <Activity className="w-4 h-4 text-[var(--chart-3)]" />
                  <span className="text-sm text-muted-foreground">Motion Intensity</span>
                </div>
                <span className="text-sm text-foreground">0.3 → 1.1 g</span>
              </div>
              <div className="h-20">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={preEventData} margin={{ top: 5, right: 5, left: -25, bottom: 5 }}>
                    <XAxis dataKey="time" hide />
                    <YAxis domain={[0, 2]} tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }} />
                    <ReferenceLine y={1.0} stroke="var(--destructive)" strokeDasharray="3 3" opacity={0.5} />
                    <Line
                      key="motion-pre-event"
                      type="monotone"
                      dataKey="motion"
                      stroke="var(--chart-3)"
                      strokeWidth={2}
                      dot={false}
                    />
                  </LineChart>
                </ResponsiveContainer>
              </div>
            </div>
          </div>

          <p className="text-xs text-muted-foreground pt-2 border-t border-border">
            Red dashed lines indicate threshold values for detection
          </p>
        </motion.div>

        {/* Detected Pattern */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3, duration: 0.4 }}
          className="bg-[var(--warning)]/5 rounded-2xl p-5 border border-[var(--warning)]/20 space-y-3"
        >
          <div className="flex items-start gap-3">
            <div className="w-10 h-10 rounded-xl bg-[var(--warning)]/20 flex items-center justify-center flex-shrink-0">
              <BarChart2 className="w-5 h-5 text-[var(--warning)]" />
            </div>
            <div className="flex-1">
              <h3 className="text-foreground mb-2">Pattern Detected</h3>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {event.detectedPattern}
              </p>
            </div>
          </div>

          <div className="bg-card/50 rounded-xl p-3 space-y-2">
            <h4 className="text-sm text-foreground">Detection Criteria Met</h4>
            <ul className="space-y-1.5 text-xs text-muted-foreground">
              <li className="flex items-center gap-2">
                <CheckCircle className="w-3 h-3 text-[var(--warning)]" />
                <span>EMG exceeded baseline by 45% for 2+ minutes</span>
              </li>
              <li className="flex items-center gap-2">
                <CheckCircle className="w-3 h-3 text-[var(--warning)]" />
                <span>Heart rate variability decreased significantly</span>
              </li>
              <li className="flex items-center gap-2">
                <CheckCircle className="w-3 h-3 text-[var(--warning)]" />
                <span>Repetitive movement pattern detected</span>
              </li>
            </ul>
          </div>
        </motion.div>

        {/* Intervention Details */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-center gap-2">
            <Zap className="w-5 h-5 text-[var(--chart-1)]" />
            <h3 className="text-card-foreground">Automatic Intervention</h3>
          </div>

          <div className="grid grid-cols-3 gap-3">
            <div className="text-center p-3 bg-secondary rounded-xl">
              <p className="text-xs text-muted-foreground mb-1">Type</p>
              <p className="text-sm text-foreground font-medium">{event.interventionType}</p>
            </div>
            <div className="text-center p-3 bg-secondary rounded-xl">
              <p className="text-xs text-muted-foreground mb-1">Duration</p>
              <p className="text-sm text-foreground font-medium">{event.interventionDuration} min</p>
            </div>
            <div className="text-center p-3 bg-secondary rounded-xl">
              <p className="text-xs text-muted-foreground mb-1">Intensity</p>
              <p className="text-sm text-foreground font-medium">{event.interventionIntensity}</p>
            </div>
          </div>

          <div className="bg-[var(--info)]/5 rounded-xl p-3 border border-[var(--info)]/20">
            <div className="flex items-start gap-2">
              <Info className="w-4 h-4 text-[var(--info)] mt-0.5 flex-shrink-0" />
              <p className="text-xs text-muted-foreground">
                Deep pressure support was automatically activated at 14:30:15, providing graduated compression to help reduce muscle tension and promote regulation.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Post-Intervention Results */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-center gap-2">
            <TrendingUp className="w-5 h-5 text-[var(--success)]" />
            <h3 className="text-card-foreground">Recovery Results</h3>
          </div>

          {/* Recovery Timeline */}
          <div className="space-y-2">
            <div className="flex items-center justify-between text-sm">
              <span className="text-muted-foreground">Intervention Start</span>
              <span className="text-foreground">14:30</span>
            </div>
            <div className="flex items-center justify-between text-sm">
              <span className="text-muted-foreground">Intervention End</span>
              <span className="text-foreground">14:35</span>
            </div>
            <div className="flex items-center justify-between text-sm">
              <span className="text-muted-foreground">Return to Baseline</span>
              <span className="text-foreground">14:38</span>
            </div>
          </div>

          {/* Post-Event Chart */}
          <div className="space-y-2">
            <p className="text-sm text-muted-foreground">Signal Recovery Pattern</p>
            <div className="h-24">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={postEventData} margin={{ top: 5, right: 5, left: -25, bottom: 5 }}>
                  <XAxis
                    dataKey="time"
                    tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }}
                    label={{ value: 'Minutes', position: 'insideBottom', offset: -5, fontSize: 10 }}
                  />
                  <YAxis domain={[30, 60]} tick={{ fill: 'var(--muted-foreground)', fontSize: 10 }} />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: 'var(--card)',
                      border: '1px solid var(--border)',
                      borderRadius: '0.75rem',
                      padding: '6px 10px',
                    }}
                  />
                  <ReferenceLine y={37} stroke="var(--success)" strokeDasharray="3 3" label={{ value: 'Baseline', fontSize: 10 }} />
                  <Line
                    key="emg-recovery"
                    type="monotone"
                    dataKey="emg"
                    stroke="var(--chart-1)"
                    strokeWidth={2}
                    dot={false}
                    name="EMG"
                  />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>

          <div className="bg-[var(--success)]/5 rounded-xl p-3 border border-[var(--success)]/20">
            <div className="flex items-center gap-2">
              <CheckCircle className="w-4 h-4 text-[var(--success)]" />
              <p className="text-sm text-[var(--success)]">Intervention Effective - Returned to baseline in {event.recoveryTime} minutes</p>
            </div>
          </div>
        </motion.div>

        {/* User Feedback */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.6, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-center gap-2">
            <MessageSquare className="w-5 h-5 text-muted-foreground" />
            <h3 className="text-card-foreground">Your Feedback</h3>
          </div>

          {!feedbackSubmitted ? (
            <>
              <textarea
                value={userFeedback}
                onChange={(e) => setUserFeedback(e.target.value)}
                placeholder="How did you feel during this event? Your feedback helps us improve..."
                className="w-full h-24 px-4 py-3 bg-secondary border border-border rounded-xl text-foreground placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition-all resize-none"
              />
              <button
                onClick={handleFeedbackSubmit}
                disabled={!userFeedback.trim()}
                className="w-full py-3 px-6 bg-primary text-primary-foreground rounded-xl disabled:opacity-50 disabled:cursor-not-allowed transition-all"
              >
                Submit Feedback
              </button>
            </>
          ) : (
            <div className="bg-[var(--success)]/5 rounded-xl p-4 border border-[var(--success)]/20 text-center">
              <CheckCircle className="w-8 h-8 text-[var(--success)] mx-auto mb-2" />
              <p className="text-sm text-[var(--success)]">Thank you for your feedback!</p>
            </div>
          )}
        </motion.div>
      </div>
    </div>
  );
}
