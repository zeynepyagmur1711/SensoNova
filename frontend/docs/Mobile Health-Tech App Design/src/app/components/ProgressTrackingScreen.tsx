import { useState } from 'react';
import { motion } from 'motion/react';
import { TrendingUp, TrendingDown, Minus, Clock, Activity, CheckCircle, BarChart3, Calendar } from 'lucide-react';
import { BarChart, Bar, LineChart, Line, ResponsiveContainer, XAxis, YAxis, Tooltip } from 'recharts';

interface ProgressTrackingScreenProps {
  onBack?: () => void;
}

type TimePeriod = 'week' | 'month' | 'quarter';

export function ProgressTrackingScreen({ onBack }: ProgressTrackingScreenProps) {
  const [selectedPeriod, setSelectedPeriod] = useState<TimePeriod>('week');

  // Weekly data (7 days)
  const weeklyInterventions = [
    { day: 'Mon', count: 2 },
    { day: 'Tue', count: 1 },
    { day: 'Wed', count: 3 },
    { day: 'Thu', count: 2 },
    { day: 'Fri', count: 1 },
    { day: 'Sat', count: 2 },
    { day: 'Sun', count: 1 },
  ];

  const weeklyUsage = [
    { day: 'Mon', hours: 7.2 },
    { day: 'Tue', hours: 6.5 },
    { day: 'Wed', hours: 8.1 },
    { day: 'Thu', hours: 7.8 },
    { day: 'Fri', hours: 6.9 },
    { day: 'Sat', hours: 5.5 },
    { day: 'Sun', hours: 6.8 },
  ];

  const weeklyRecovery = [
    { day: 'Mon', time: 8 },
    { day: 'Tue', time: 6 },
    { day: 'Wed', time: 9 },
    { day: 'Thu', time: 7 },
    { day: 'Fri', time: 5 },
    { day: 'Sat', time: 8 },
    { day: 'Sun', time: 6 },
  ];

  // Summary metrics
  const metrics = {
    avgDailyUsage: 7.0,
    usageTrend: 'up' as const,
    usageChange: 8,
    totalInterventions: 12,
    interventionTrend: 'down' as const,
    interventionChange: 15,
    avgRecoveryTime: 7.1,
    recoveryTrend: 'down' as const,
    recoveryChange: 12,
    regulationRate: 85,
    regulationTrend: 'up' as const,
    regulationChange: 5,
  };

  const TrendIndicator = ({ trend, change }: { trend: 'up' | 'down' | 'stable'; change: number }) => {
    const config = {
      up: { icon: <TrendingUp className="w-3 h-3" />, color: 'text-[var(--success)]', label: 'improvement' },
      down: { icon: <TrendingDown className="w-3 h-3" />, color: 'text-[var(--success)]', label: 'improvement' },
      stable: { icon: <Minus className="w-3 h-3" />, color: 'text-muted-foreground', label: 'stable' },
    };

    const current = config[trend];

    return (
      <div className={`flex items-center gap-1 ${current.color} text-xs`}>
        {current.icon}
        <span>{change}%</span>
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
          <h1 className="text-2xl text-foreground">Progress Tracking</h1>
          <p className="text-sm text-muted-foreground">Monitor your regulation journey</p>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-4">
        {/* Period Selector */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1, duration: 0.4 }}
          className="flex gap-2"
        >
          {(['week', 'month', 'quarter'] as const).map((period) => (
            <button
              key={period}
              onClick={() => setSelectedPeriod(period)}
              className={`flex-1 py-2 px-4 rounded-xl text-sm transition-all ${
                selectedPeriod === period
                  ? 'bg-primary text-primary-foreground shadow-md'
                  : 'bg-secondary text-secondary-foreground'
              }`}
            >
              {period === 'week' ? 'This Week' : period === 'month' ? 'This Month' : 'Last 3 Months'}
            </button>
          ))}
        </motion.div>

        {/* Key Metrics Grid */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2, duration: 0.4 }}
          className="grid grid-cols-2 gap-3"
        >
          {/* Regulation Rate */}
          <div className="bg-gradient-to-br from-[#6bb6a0]/20 to-[#6bb6a0]/5 rounded-2xl p-4 border border-[var(--success)]/20">
            <div className="flex items-center justify-between mb-2">
              <CheckCircle className="w-5 h-5 text-[var(--success)]" />
              <TrendIndicator trend={metrics.regulationTrend} change={metrics.regulationChange} />
            </div>
            <p className="text-2xl text-foreground mb-1">{metrics.regulationRate}%</p>
            <p className="text-xs text-muted-foreground">Regulation Success</p>
          </div>

          {/* Daily Usage */}
          <div className="bg-gradient-to-br from-[#4a7c9e]/20 to-[#4a7c9e]/5 rounded-2xl p-4 border border-[var(--chart-1)]/20">
            <div className="flex items-center justify-between mb-2">
              <Clock className="w-5 h-5 text-[var(--chart-1)]" />
              <TrendIndicator trend={metrics.usageTrend} change={metrics.usageChange} />
            </div>
            <p className="text-2xl text-foreground mb-1">{metrics.avgDailyUsage}<span className="text-sm text-muted-foreground ml-1">hrs</span></p>
            <p className="text-xs text-muted-foreground">Avg Daily Wear</p>
          </div>

          {/* Interventions */}
          <div className="bg-gradient-to-br from-[#9b89c9]/20 to-[#9b89c9]/5 rounded-2xl p-4 border border-[var(--chart-3)]/20">
            <div className="flex items-center justify-between mb-2">
              <Activity className="w-5 h-5 text-[var(--chart-3)]" />
              <TrendIndicator trend={metrics.interventionTrend} change={metrics.interventionChange} />
            </div>
            <p className="text-2xl text-foreground mb-1">{metrics.totalInterventions}</p>
            <p className="text-xs text-muted-foreground">Total Interventions</p>
          </div>

          {/* Recovery Time */}
          <div className="bg-gradient-to-br from-[#f2a154]/20 to-[#f2a154]/5 rounded-2xl p-4 border border-[var(--warning)]/20">
            <div className="flex items-center justify-between mb-2">
              <TrendingDown className="w-5 h-5 text-[var(--warning)]" />
              <TrendIndicator trend={metrics.recoveryTrend} change={metrics.recoveryChange} />
            </div>
            <p className="text-2xl text-foreground mb-1">{metrics.avgRecoveryTime}<span className="text-sm text-muted-foreground ml-1">min</span></p>
            <p className="text-xs text-muted-foreground">Avg Recovery Time</p>
          </div>
        </motion.div>

        {/* Intervention Frequency Chart */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-2">
              <BarChart3 className="w-4 h-4 text-muted-foreground" />
              <h3 className="text-card-foreground">Intervention Frequency</h3>
            </div>
            <p className="text-xs text-muted-foreground">Per day</p>
          </div>

          <div className="h-40">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={weeklyInterventions} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
                <XAxis
                  key="interventions-x-axis"
                  dataKey="day"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                />
                <YAxis
                  key="interventions-y-axis"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                />
                <Tooltip
                  key="interventions-tooltip"
                  contentStyle={{
                    backgroundColor: 'var(--card)',
                    border: '1px solid var(--border)',
                    borderRadius: '0.75rem',
                    padding: '6px 10px',
                  }}
                  labelStyle={{ fontSize: 12 }}
                  itemStyle={{ fontSize: 12 }}
                />
                <Bar
                  key="interventions-bar"
                  dataKey="count"
                  fill="var(--chart-3)"
                  radius={[8, 8, 0, 0]}
                  name="Interventions"
                />
              </BarChart>
            </ResponsiveContainer>
          </div>

          <p className="text-xs text-muted-foreground">
            Intervention frequency has decreased by 15% this week, indicating improved regulation.
          </p>
        </motion.div>

        {/* Daily Usage Chart */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-2">
              <Clock className="w-4 h-4 text-muted-foreground" />
              <h3 className="text-card-foreground">Daily Wear Time</h3>
            </div>
            <p className="text-xs text-muted-foreground">Hours per day</p>
          </div>

          <div className="h-40">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={weeklyUsage} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
                <XAxis
                  key="usage-x-axis"
                  dataKey="day"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                />
                <YAxis
                  key="usage-y-axis"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                  domain={[0, 10]}
                />
                <Tooltip
                  key="usage-tooltip"
                  contentStyle={{
                    backgroundColor: 'var(--card)',
                    border: '1px solid var(--border)',
                    borderRadius: '0.75rem',
                    padding: '6px 10px',
                  }}
                  labelStyle={{ fontSize: 12 }}
                  itemStyle={{ fontSize: 12 }}
                />
                <Line
                  key="usage-line"
                  type="monotone"
                  dataKey="hours"
                  stroke="var(--chart-1)"
                  strokeWidth={3}
                  dot={{ fill: 'var(--chart-1)', r: 4 }}
                  name="Hours"
                />
              </LineChart>
            </ResponsiveContainer>
          </div>

          <div className="flex items-center justify-between text-xs">
            <span className="text-muted-foreground">Target: 6+ hours/day</span>
            <span className="text-[var(--success)]">✓ Goal met 6/7 days</span>
          </div>
        </motion.div>

        {/* Recovery Time Trend */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-2">
              <TrendingDown className="w-4 h-4 text-muted-foreground" />
              <h3 className="text-card-foreground">Recovery Time</h3>
            </div>
            <p className="text-xs text-muted-foreground">Minutes</p>
          </div>

          <div className="h-40">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={weeklyRecovery} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
                <XAxis
                  key="recovery-x-axis"
                  dataKey="day"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                />
                <YAxis
                  key="recovery-y-axis"
                  tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }}
                  axisLine={{ stroke: 'var(--border)' }}
                  tickLine={false}
                  domain={[0, 15]}
                />
                <Tooltip
                  key="recovery-tooltip"
                  contentStyle={{
                    backgroundColor: 'var(--card)',
                    border: '1px solid var(--border)',
                    borderRadius: '0.75rem',
                    padding: '6px 10px',
                  }}
                  labelStyle={{ fontSize: 12 }}
                  itemStyle={{ fontSize: 12 }}
                />
                <Line
                  key="recovery-line"
                  type="monotone"
                  dataKey="time"
                  stroke="var(--chart-2)"
                  strokeWidth={3}
                  dot={{ fill: 'var(--chart-2)', r: 4 }}
                  name="Minutes"
                />
              </LineChart>
            </ResponsiveContainer>
          </div>

          <p className="text-xs text-muted-foreground">
            Recovery time has improved by 12%, indicating better self-regulation skills.
          </p>
        </motion.div>

        {/* Insights Summary */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.6, duration: 0.4 }}
          className="bg-gradient-to-br from-[#4a7c9e]/10 to-[#6bb6a0]/10 rounded-2xl p-5 border border-[var(--chart-1)]/20 space-y-3"
        >
          <div className="flex items-center gap-2">
            <Calendar className="w-5 h-5 text-[var(--chart-1)]" />
            <h3 className="text-foreground">Weekly Insights</h3>
          </div>
          <ul className="space-y-2 text-sm text-muted-foreground">
            <li className="flex items-start gap-2">
              <CheckCircle className="w-4 h-4 text-[var(--success)] mt-0.5 flex-shrink-0" />
              <span>Your regulation success rate has improved by 5% this week</span>
            </li>
            <li className="flex items-start gap-2">
              <CheckCircle className="w-4 h-4 text-[var(--success)] mt-0.5 flex-shrink-0" />
              <span>You met your daily wear time goal on 6 out of 7 days</span>
            </li>
            <li className="flex items-start gap-2">
              <CheckCircle className="w-4 h-4 text-[var(--success)] mt-0.5 flex-shrink-0" />
              <span>Recovery times are decreasing, showing improved coping skills</span>
            </li>
          </ul>
        </motion.div>
      </div>
    </div>
  );
}
