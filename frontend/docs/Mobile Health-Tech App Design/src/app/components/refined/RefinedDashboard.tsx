import { motion } from 'motion/react';
import { Activity, Brain, Zap, TrendingDown, CheckCircle, Clock, ArrowRight } from 'lucide-react';

interface RefinedDashboardProps {
  onNavigate: (screen: string) => void;
}

export function RefinedDashboard({ onNavigate }: RefinedDashboardProps) {
  // Current regulation state
  const regulationState = {
    status: 'regulated', // 'regulated' | 'detecting' | 'intervening' | 'recovering'
    confidence: 92,
    message: 'All physiological markers within baseline range',
  };

  // Latest closed-loop cycle
  const latestCycle = {
    detection: {
      trigger: 'Elevated EMG + Accelerating HR',
      baseline: { emg: 28, hr: 68 },
      detected: { emg: 54, hr: 82 },
      pattern: 'Early dysregulation pattern',
      time: '14:32',
    },
    intervention: {
      type: 'Deep Pressure + Rhythmic Vibration',
      duration: 180, // seconds
      intensity: 'Moderate',
      rationale: 'Pattern matches sensory overload signature',
    },
    outcome: {
      success: true,
      recoveryTime: 7.2, // minutes
      effectiveness: 89, // percentage
      endState: { emg: 31, hr: 71 },
      improvement: 'Returned to baseline +3% above target',
    },
  };

  // Today's system performance
  const todayStats = {
    detections: 4,
    interventions: 4,
    prevented: 2, // prevented full dysregulation
    avgRecovery: 6.8, // minutes
    systemUptime: 6.5, // hours
    successRate: 100, // percentage
  };

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* System Status Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <div className="flex items-center justify-between mb-4">
          <div>
            <p className="text-white/80 text-sm mb-1">Regulation System</p>
            <h1 className="text-2xl font-bold">Active Monitoring</h1>
          </div>
          <div className="w-12 h-12 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center">
            <Activity className="w-6 h-6 animate-pulse" />
          </div>
        </div>

        {/* Current Regulation State */}
        <div className="bg-white/10 backdrop-blur-sm rounded-2xl p-5 border border-white/20">
          <div className="flex items-center gap-3 mb-3">
            <div className="w-10 h-10 rounded-xl bg-[#6bb6a0] flex items-center justify-center">
              <CheckCircle className="w-6 h-6 text-white" />
            </div>
            <div className="flex-1">
              <h3 className="font-semibold text-lg">Regulated</h3>
              <p className="text-sm text-white/80">{regulationState.message}</p>
            </div>
            <div className="text-right">
              <div className="text-2xl font-bold">{regulationState.confidence}%</div>
              <div className="text-xs text-white/70">Confidence</div>
            </div>
          </div>
          <div className="h-2 bg-white/20 rounded-full overflow-hidden">
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${regulationState.confidence}%` }}
              className="h-full bg-white/90 rounded-full"
            />
          </div>
        </div>
      </div>

      <div className="px-6 py-6 space-y-5">
        {/* Latest Closed-Loop Cycle */}
        <div>
          <div className="flex items-center justify-between mb-3">
            <h2 className="font-semibold text-foreground">Latest Regulation Cycle</h2>
            <span className="text-xs text-muted-foreground">{latestCycle.detection.time}</span>
          </div>

          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            {/* Step 1: Detection */}
            <div className="p-5 border-b border-border">
              <div className="flex items-start gap-3 mb-3">
                <div className="w-8 h-8 rounded-lg bg-[#f2a154]/10 flex items-center justify-center flex-shrink-0">
                  <Brain className="w-5 h-5 text-[#f2a154]" />
                </div>
                <div className="flex-1">
                  <h4 className="font-semibold text-foreground mb-1">Detection</h4>
                  <p className="text-sm text-muted-foreground">{latestCycle.detection.trigger}</p>
                </div>
              </div>
              <div className="grid grid-cols-2 gap-3 pl-11">
                <div className="bg-muted/50 rounded-lg p-3">
                  <div className="text-xs text-muted-foreground mb-1">Baseline</div>
                  <div className="text-sm font-medium text-foreground">
                    EMG: {latestCycle.detection.baseline.emg}µV
                  </div>
                  <div className="text-sm font-medium text-foreground">
                    HR: {latestCycle.detection.baseline.hr} bpm
                  </div>
                </div>
                <div className="bg-warning/10 rounded-lg p-3 border border-warning/20">
                  <div className="text-xs text-muted-foreground mb-1">Detected</div>
                  <div className="text-sm font-semibold text-warning">
                    EMG: {latestCycle.detection.detected.emg}µV ↑
                  </div>
                  <div className="text-sm font-semibold text-warning">
                    HR: {latestCycle.detection.detected.hr} bpm ↑
                  </div>
                </div>
              </div>
              <div className="mt-3 pl-11">
                <div className="inline-flex items-center gap-2 px-3 py-1.5 bg-info/10 text-info rounded-lg text-xs font-medium">
                  <Brain className="w-3 h-3" />
                  AI: {latestCycle.detection.pattern}
                </div>
              </div>
            </div>

            {/* Arrow */}
            <div className="flex justify-center py-2 bg-muted/30">
              <ArrowRight className="w-5 h-5 text-muted-foreground" />
            </div>

            {/* Step 2: Intervention */}
            <div className="p-5 border-b border-border">
              <div className="flex items-start gap-3 mb-3">
                <div className="w-8 h-8 rounded-lg bg-[#9b89c9]/10 flex items-center justify-center flex-shrink-0">
                  <Zap className="w-5 h-5 text-[#9b89c9]" />
                </div>
                <div className="flex-1">
                  <h4 className="font-semibold text-foreground mb-1">Intervention Delivered</h4>
                  <p className="text-sm font-medium text-foreground">{latestCycle.intervention.type}</p>
                </div>
              </div>
              <div className="pl-11 space-y-2">
                <div className="flex items-center justify-between text-sm">
                  <span className="text-muted-foreground">Duration</span>
                  <span className="font-medium text-foreground">{latestCycle.intervention.duration}s</span>
                </div>
                <div className="flex items-center justify-between text-sm">
                  <span className="text-muted-foreground">Intensity</span>
                  <span className="font-medium text-foreground">{latestCycle.intervention.intensity}</span>
                </div>
                <div className="mt-3 p-3 bg-info/5 border border-info/20 rounded-lg">
                  <p className="text-xs text-foreground/80">
                    <span className="font-semibold">Why this intervention:</span> {latestCycle.intervention.rationale}
                  </p>
                </div>
              </div>
            </div>

            {/* Arrow */}
            <div className="flex justify-center py-2 bg-muted/30">
              <ArrowRight className="w-5 h-5 text-muted-foreground" />
            </div>

            {/* Step 3: Outcome */}
            <div className="p-5 bg-success/5">
              <div className="flex items-start gap-3 mb-3">
                <div className="w-8 h-8 rounded-lg bg-success/20 flex items-center justify-center flex-shrink-0">
                  <TrendingDown className="w-5 h-5 text-success" />
                </div>
                <div className="flex-1">
                  <h4 className="font-semibold text-foreground mb-1">Successful Recovery</h4>
                  <p className="text-sm text-success font-medium">{latestCycle.outcome.improvement}</p>
                </div>
              </div>
              <div className="pl-11 space-y-3">
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <div className="text-xs text-muted-foreground mb-1">Recovery Time</div>
                    <div className="text-lg font-bold text-success">{latestCycle.outcome.recoveryTime} min</div>
                  </div>
                  <div>
                    <div className="text-xs text-muted-foreground mb-1">Effectiveness</div>
                    <div className="text-lg font-bold text-success">{latestCycle.outcome.effectiveness}%</div>
                  </div>
                </div>
                <div className="bg-success/10 rounded-lg p-3">
                  <div className="text-xs text-muted-foreground mb-2">Final State</div>
                  <div className="flex items-center justify-between text-sm">
                    <span className="text-foreground">EMG: {latestCycle.outcome.endState.emg}µV</span>
                    <span className="text-foreground">HR: {latestCycle.outcome.endState.hr} bpm</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <button
            onClick={() => onNavigate('history')}
            className="mt-3 w-full py-2 text-sm text-primary hover:text-primary/80 transition-colors"
          >
            View all regulation cycles →
          </button>
        </div>

        {/* System Performance Today */}
        <div className="bg-card rounded-2xl border border-border p-5">
          <h3 className="font-semibold text-foreground mb-4">System Performance Today</h3>
          <div className="grid grid-cols-2 gap-4">
            <div className="text-center">
              <div className="text-3xl font-bold text-foreground mb-1">{todayStats.interventions}/{todayStats.detections}</div>
              <div className="text-xs text-muted-foreground">Detections → Interventions</div>
            </div>
            <div className="text-center">
              <div className="text-3xl font-bold text-success mb-1">{todayStats.prevented}</div>
              <div className="text-xs text-muted-foreground">Full Episodes Prevented</div>
            </div>
            <div className="text-center">
              <div className="text-3xl font-bold text-foreground mb-1">{todayStats.avgRecovery}m</div>
              <div className="text-xs text-muted-foreground">Avg Recovery Time</div>
            </div>
            <div className="text-center">
              <div className="text-3xl font-bold text-success mb-1">{todayStats.successRate}%</div>
              <div className="text-xs text-muted-foreground">Success Rate</div>
            </div>
          </div>
          <div className="mt-4 pt-4 border-t border-border">
            <div className="flex items-center justify-between text-sm">
              <div className="flex items-center gap-2">
                <Clock className="w-4 h-4 text-muted-foreground" />
                <span className="text-muted-foreground">Active monitoring</span>
              </div>
              <span className="font-semibold text-foreground">{todayStats.systemUptime} hours</span>
            </div>
          </div>
        </div>

        {/* Quick Actions */}
        <div className="grid grid-cols-2 gap-3">
          <button
            onClick={() => onNavigate('live')}
            className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] rounded-2xl p-4 text-white text-left shadow-md"
          >
            <Activity className="w-6 h-6 mb-2" />
            <div className="font-medium text-sm">Live Monitoring</div>
            <div className="text-xs text-white/70 mt-1">Real-time sensors</div>
          </button>
          <button
            onClick={() => onNavigate('progress')}
            className="bg-gradient-to-br from-[#6bb6a0] to-[#7fa3bc] rounded-2xl p-4 text-white text-left shadow-md"
          >
            <TrendingDown className="w-6 h-6 mb-2" />
            <div className="font-medium text-sm">Progress</div>
            <div className="text-xs text-white/70 mt-1">Trends & insights</div>
          </button>
        </div>
      </div>
    </div>
  );
}
