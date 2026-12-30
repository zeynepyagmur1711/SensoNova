import { useState, useEffect } from 'react';
import { motion } from 'motion/react';
import { Clock, TrendingUp, CheckCircle, AlertCircle, Lightbulb, Heart, Activity } from 'lucide-react';

interface BaselineCollectionScreenProps {
  onComplete?: () => void;
}

export function BaselineCollectionScreen({ onComplete }: BaselineCollectionScreenProps) {
  const [currentDay] = useState(2);
  const totalDays = 3;
  const progressPercentage = (currentDay / totalDays) * 100;

  // Simulated daily data
  const dailyData = [
    { day: 1, wearTime: 8.5, quality: 'excellent', status: 'complete' },
    { day: 2, wearTime: 6.2, quality: 'good', status: 'complete' },
    { day: 3, wearTime: 3.8, quality: 'good', status: 'in-progress' },
  ];

  const tips = [
    'Wear your wristband during your typical daily activities',
    'The more consistent your routine, the better we can learn your baseline',
    'Try to wear it for at least 6 hours each day',
    'You can remove it during sleep or water activities',
  ];

  const qualityConfig = {
    excellent: {
      color: 'text-[var(--success)]',
      bg: 'bg-[var(--success)]/10',
      label: 'Excellent',
    },
    good: {
      color: 'text-[var(--chart-2)]',
      bg: 'bg-[var(--chart-2)]/10',
      label: 'Good',
    },
    fair: {
      color: 'text-[var(--warning)]',
      bg: 'bg-[var(--warning)]/10',
      label: 'Fair',
    },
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
          <h1 className="text-2xl text-foreground">Learning Your Baseline</h1>
          <p className="text-sm text-muted-foreground mt-1">
            Building your personalized profile
          </p>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-4">
        {/* Overall Progress */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1, duration: 0.4 }}
          className="bg-gradient-to-br from-[#4a7c9e]/10 to-[#6bb6a0]/10 rounded-2xl p-6 border border-[var(--chart-1)]/20"
        >
          <div className="flex items-center justify-between mb-4">
            <div>
              <h2 className="text-foreground">Day {currentDay} of {totalDays}</h2>
              <p className="text-sm text-muted-foreground">
                {totalDays - currentDay} {totalDays - currentDay === 1 ? 'day' : 'days'} remaining
              </p>
            </div>
            <div className="w-16 h-16 rounded-full bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center">
              <TrendingUp className="w-8 h-8 text-white" />
            </div>
          </div>

          {/* Progress Bar */}
          <div className="space-y-2">
            <div className="flex items-center justify-between text-sm">
              <span className="text-muted-foreground">Overall Progress</span>
              <span className="text-foreground font-medium">{Math.round(progressPercentage)}%</span>
            </div>
            <div className="h-3 bg-secondary rounded-full overflow-hidden">
              <motion.div
                initial={{ width: 0 }}
                animate={{ width: `${progressPercentage}%` }}
                transition={{ duration: 0.8, ease: 'easeOut' }}
                className="h-full bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0]"
              />
            </div>
          </div>
        </motion.div>

        {/* Why This Matters */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-3"
        >
          <div className="flex items-center gap-2">
            <Lightbulb className="w-5 h-5 text-[var(--chart-4)]" />
            <h3 className="text-card-foreground">Why Baseline Matters</h3>
          </div>
          <p className="text-sm text-muted-foreground leading-relaxed">
            We're learning what's normal for you—your unique patterns of muscle activity, heart rate, and movement. This helps us recognize when you might need support and provide the right intervention at the right time.
          </p>
        </motion.div>

        {/* Daily Progress Cards */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3, duration: 0.4 }}
          className="space-y-3"
        >
          <h3 className="text-foreground">Daily Activity</h3>
          {dailyData.map((data, idx) => {
            const quality = qualityConfig[data.quality as keyof typeof qualityConfig];
            const isComplete = data.status === 'complete';
            const isInProgress = data.status === 'in-progress';

            return (
              <motion.div
                key={data.day}
                initial={{ opacity: 0, x: -10 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ delay: 0.4 + idx * 0.1, duration: 0.4 }}
                className={`bg-card rounded-xl p-4 border ${
                  isInProgress ? 'border-primary shadow-md' : 'border-border'
                }`}
              >
                <div className="flex items-center justify-between mb-3">
                  <div className="flex items-center gap-3">
                    <div className={`w-10 h-10 rounded-xl flex items-center justify-center ${
                      isComplete ? 'bg-[var(--success)]/10 text-[var(--success)]' :
                      isInProgress ? 'bg-primary/10 text-primary' :
                      'bg-muted text-muted-foreground'
                    }`}>
                      {isComplete ? (
                        <CheckCircle className="w-5 h-5" />
                      ) : (
                        <span className="font-medium">Day {data.day}</span>
                      )}
                    </div>
                    <div>
                      <h4 className="text-card-foreground">
                        {isComplete ? `Day ${data.day} Complete` : `Day ${data.day} In Progress`}
                      </h4>
                      <p className="text-xs text-muted-foreground">
                        {data.wearTime.toFixed(1)} hours worn
                      </p>
                    </div>
                  </div>

                  {/* Data Quality Badge */}
                  <div className={`px-3 py-1.5 rounded-full ${quality.bg} ${quality.color} text-xs flex items-center gap-1`}>
                    <div className={`w-1.5 h-1.5 rounded-full ${quality.color.replace('text-', 'bg-')}`} />
                    {quality.label}
                  </div>
                </div>

                {/* Wear Time Progress */}
                {isInProgress && (
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between text-xs">
                      <span className="text-muted-foreground">Target: 6 hours</span>
                      <span className="text-muted-foreground">{((data.wearTime / 6) * 100).toFixed(0)}%</span>
                    </div>
                    <div className="h-2 bg-secondary rounded-full overflow-hidden">
                      <div
                        className="h-full bg-primary rounded-full"
                        style={{ width: `${Math.min((data.wearTime / 6) * 100, 100)}%` }}
                      />
                    </div>
                  </div>
                )}
              </motion.div>
            );
          })}
        </motion.div>

        {/* Current Data Quality */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.7, duration: 0.4 }}
          className="bg-card rounded-2xl p-5 border border-border space-y-4"
        >
          <h3 className="text-card-foreground">Today's Data Collection</h3>

          <div className="space-y-3">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Heart className="w-4 h-4 text-[var(--chart-2)]" />
                <span className="text-sm text-muted-foreground">Heart Rate</span>
              </div>
              <div className="flex items-center gap-2">
                <div className="w-2 h-2 rounded-full bg-[var(--success)]" />
                <span className="text-sm text-foreground">Active</span>
              </div>
            </div>

            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Activity className="w-4 h-4 text-[var(--chart-1)]" />
                <span className="text-sm text-muted-foreground">Muscle Activity</span>
              </div>
              <div className="flex items-center gap-2">
                <div className="w-2 h-2 rounded-full bg-[var(--success)]" />
                <span className="text-sm text-foreground">Active</span>
              </div>
            </div>

            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <TrendingUp className="w-4 h-4 text-[var(--chart-3)]" />
                <span className="text-sm text-muted-foreground">Motion Tracking</span>
              </div>
              <div className="flex items-center gap-2">
                <div className="w-2 h-2 rounded-full bg-[var(--success)]" />
                <span className="text-sm text-foreground">Active</span>
              </div>
            </div>
          </div>
        </motion.div>

        {/* Helpful Tips */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.8, duration: 0.4 }}
          className="bg-[var(--info)]/5 rounded-2xl p-5 border border-[var(--info)]/20 space-y-3"
        >
          <h3 className="text-foreground flex items-center gap-2">
            <Lightbulb className="w-5 h-5 text-[var(--info)]" />
            Helpful Tips
          </h3>
          <ul className="space-y-2">
            {tips.map((tip, idx) => (
              <li key={idx} className="flex items-start gap-2 text-sm text-muted-foreground">
                <div className="w-1.5 h-1.5 rounded-full bg-[var(--info)] mt-1.5 flex-shrink-0" />
                <span>{tip}</span>
              </li>
            ))}
          </ul>
        </motion.div>

        {/* Reassurance Message */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.9, duration: 0.4 }}
          className="bg-gradient-to-br from-[#6bb6a0]/10 to-[#9b89c9]/10 rounded-2xl p-5 border border-[var(--chart-2)]/20 text-center"
        >
          <p className="text-sm text-muted-foreground leading-relaxed">
            You're doing great! Each hour of wear helps us understand you better and provide more personalized support.
          </p>
        </motion.div>

        {/* Continue Button (only shown during initial setup) */}
        {onComplete && (
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 1.0, duration: 0.4 }}
            className="pt-4 pb-8"
          >
            <motion.button
              whileTap={{ scale: 0.98 }}
              onClick={onComplete}
              className="w-full py-4 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-xl shadow-lg"
            >
              Continue to App
            </motion.button>
            <p className="text-xs text-muted-foreground text-center mt-3">
              Baseline collection continues in the background
            </p>
          </motion.div>
        )}
      </div>
    </div>
  );
}
