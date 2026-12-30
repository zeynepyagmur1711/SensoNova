import { motion } from 'motion/react';
import {
  CheckCircle, AlertTriangle, TrendingUp, Zap,
  Brain, Clock, Wifi, Battery, Activity,
  Eye, Heart, TrendingDown, ArrowUpRight
} from 'lucide-react';

interface ClinicalDashboardProps {
  onNavigate: (screen: string) => void;
}

export function ClinicalDashboard({ onNavigate }: ClinicalDashboardProps) {
  // 1. Current Regulation State
  const regulationState = {
    status: 'stable', // 'stable' | 'mild_dysregulation' | 'high_risk' | 'intervention_active'
    label: 'Regulated',
    message: 'All markers within baseline range',
    confidence: 94,
    color: 'from-[#6bb6a0] to-[#7fa3bc]',
    icon: CheckCircle,
    textColor: 'text-[#6bb6a0]',
    bgColor: 'bg-[#6bb6a0]/10',
    borderColor: 'border-[#6bb6a0]/30',
  };

  // Example states for reference:
  /*
  const mildDysregulation = {
    status: 'mild_dysregulation',
    label: 'Mild Dysregulation',
    message: 'Early warning signs detected',
    confidence: 78,
    color: 'from-[#f2a154] to-[#e8956f]',
    icon: AlertTriangle,
    textColor: 'text-[#f2a154]',
    bgColor: 'bg-[#f2a154]/10',
    borderColor: 'border-[#f2a154]/30',
  };

  const interventionActive = {
    status: 'intervention_active',
    label: 'Intervention Active',
    message: 'System delivering support now',
    confidence: 92,
    color: 'from-[#9b89c9] to-[#a8c5da]',
    icon: Zap,
    textColor: 'text-[#9b89c9]',
    bgColor: 'bg-[#9b89c9]/10',
    borderColor: 'border-[#9b89c9]/30',
  };
  */

  const StatusIcon = regulationState.icon;

  // 2. AI Insight
  const aiInsight = {
    type: 'observation', // 'observation' | 'warning' | 'pattern'
    message: 'Activity patterns consistent with baseline behavior',
    detail: 'No concerning trends in the last 2 hours',
    icon: Brain,
  };

  // Example insights:
  /*
  const warningInsight = {
    type: 'warning',
    message: 'Increased motor activity detected',
    detail: 'EMG levels rising gradually over past 15 minutes',
    icon: TrendingUp,
  };

  const patternInsight = {
    type: 'pattern',
    message: 'Possible dysregulation pattern emerging',
    detail: 'Matches sensory overload signature (67% confidence)',
    icon: AlertTriangle,
  };
  */

  // 3. Last Intervention
  const lastIntervention = {
    timestamp: '2:32 PM',
    timeAgo: '42 minutes ago',
    detection: 'Elevated EMG + Accelerating HR',
    intervention: {
      type: 'Deep Pressure + Rhythmic Vibration',
      duration: '3 minutes',
      intensity: 'Moderate',
    },
    outcome: {
      success: true,
      recovery: '7.2 minutes',
      effectiveness: 89,
      description: 'Successful return to baseline',
    },
  };

  // 4. Device Status
  const deviceStatus = {
    connected: true,
    battery: 78,
    sensors: {
      emg: 'optimal',
      heartRate: 'optimal',
      motion: 'optimal',
    },
    lastSync: '2 min ago',
  };

  const getSensorIcon = (status: string) => {
    if (status === 'optimal') return <CheckCircle className="w-4 h-4 text-success" />;
    if (status === 'fair') return <AlertTriangle className="w-4 h-4 text-warning" />;
    return <AlertTriangle className="w-4 h-4 text-destructive" />;
  };

  const getBatteryColor = (level: number) => {
    if (level > 50) return 'text-success';
    if (level > 20) return 'text-warning';
    return 'text-destructive';
  };

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Minimal Header */}
      <div className="px-6 pt-12 pb-6">
        <h1 className="text-2xl font-bold text-foreground mb-1">Regulation System</h1>
        <p className="text-sm text-muted-foreground">Active monitoring</p>
      </div>

      <div className="px-6 space-y-6">
        {/* 1. REGULATION STATUS CARD - Primary Focus */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className={`bg-gradient-to-br ${regulationState.color} rounded-3xl p-6 text-white shadow-xl`}
        >
          <div className="flex items-start justify-between mb-4">
            <div className="flex-1">
              <div className="flex items-center gap-2 mb-2">
                <StatusIcon className="w-8 h-8" />
                <div>
                  <h2 className="text-2xl font-bold">{regulationState.label}</h2>
                  <p className="text-white/80 text-sm">{regulationState.message}</p>
                </div>
              </div>
            </div>
            <div className="text-right">
              <div className="text-3xl font-bold mb-1">{regulationState.confidence}%</div>
              <div className="text-xs text-white/70">Confidence</div>
            </div>
          </div>

          {/* Confidence Bar */}
          <div className="h-2 bg-white/20 rounded-full overflow-hidden">
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${regulationState.confidence}%` }}
              transition={{ duration: 1, ease: "easeOut" }}
              className="h-full bg-white/90 rounded-full"
            />
          </div>

          {/* Quick Metric Preview */}
          <div className="grid grid-cols-3 gap-4 mt-5 pt-5 border-t border-white/20">
            <div>
              <div className="text-xs text-white/70 mb-1.5">EMG</div>
              <div className="text-sm font-semibold">32 µV</div>
            </div>
            <div>
              <div className="text-xs text-white/70 mb-1.5">Heart Rate</div>
              <div className="text-sm font-semibold">72 bpm</div>
            </div>
            <div>
              <div className="text-xs text-white/70 mb-1.5">Motion</div>
              <div className="text-sm font-semibold">Low</div>
            </div>
          </div>
        </motion.div>

        {/* 2. AI INSIGHT CARD */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1 }}
          className="bg-card rounded-2xl border-2 border-[#4a7c9e]/20 p-6"
        >
          <div className="flex items-start gap-4">
            <div className="w-12 h-12 rounded-xl bg-[#4a7c9e]/10 flex items-center justify-center flex-shrink-0">
              <aiInsight.icon className="w-6 h-6 text-[#4a7c9e]" />
            </div>
            <div className="flex-1 min-w-0">
              <div className="flex items-center gap-2 mb-2">
                <h3 className="font-semibold text-foreground text-sm">AI Interpretation</h3>
                <span className="px-2.5 py-1 bg-[#4a7c9e]/10 text-[#4a7c9e] text-xs font-medium rounded-full">
                  Real-time
                </span>
              </div>
              <p className="text-foreground font-medium mb-2 leading-snug">{aiInsight.message}</p>
              <p className="text-sm text-muted-foreground leading-relaxed">{aiInsight.detail}</p>
            </div>
          </div>
        </motion.div>

        {/* 3. LAST INTERVENTION CARD */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2 }}
          className="bg-card rounded-2xl border border-border overflow-hidden"
        >
          <div className="px-6 py-4 bg-muted/30 border-b border-border">
            <div className="flex items-center justify-between gap-4">
              <h3 className="font-semibold text-foreground">Last Intervention</h3>
              <span className="text-xs text-muted-foreground whitespace-nowrap">{lastIntervention.timeAgo}</span>
            </div>
          </div>

          <div className="p-6 space-y-5">
            {/* What Was Detected */}
            <div>
              <div className="text-xs font-medium text-muted-foreground mb-2">DETECTED</div>
              <div className="flex items-start gap-3">
                <AlertTriangle className="w-5 h-5 text-[#f2a154] flex-shrink-0" />
                <p className="text-sm font-medium text-foreground leading-snug">{lastIntervention.detection}</p>
              </div>
            </div>

            {/* Arrow */}
            <div className="flex justify-center">
              <div className="w-8 h-8 rounded-full bg-muted flex items-center justify-center">
                <ArrowUpRight className="w-4 h-4 text-muted-foreground rotate-90" />
              </div>
            </div>

            {/* What Was Applied */}
            <div>
              <div className="text-xs font-medium text-muted-foreground mb-2">INTERVENTION</div>
              <div className="bg-[#9b89c9]/10 border border-[#9b89c9]/20 rounded-xl p-4">
                <div className="flex items-center gap-3 mb-3">
                  <Zap className="w-5 h-5 text-[#9b89c9] flex-shrink-0" />
                  <span className="text-sm font-semibold text-foreground leading-snug">
                    {lastIntervention.intervention.type}
                  </span>
                </div>
                <div className="flex items-center gap-4 text-xs text-muted-foreground">
                  <div className="flex items-center gap-1.5">
                    <Clock className="w-3.5 h-3.5" />
                    <span>{lastIntervention.intervention.duration}</span>
                  </div>
                  <div>Intensity: {lastIntervention.intervention.intensity}</div>
                </div>
              </div>
            </div>

            {/* Arrow */}
            <div className="flex justify-center">
              <div className="w-8 h-8 rounded-full bg-muted flex items-center justify-center">
                <ArrowUpRight className="w-4 h-4 text-muted-foreground rotate-90" />
              </div>
            </div>

            {/* Result */}
            <div>
              <div className="text-xs font-medium text-muted-foreground mb-2">OUTCOME</div>
              <div className="bg-success/10 border border-success/20 rounded-xl p-4">
                <div className="flex items-center justify-between gap-3 mb-3">
                  <div className="flex items-center gap-3 min-w-0">
                    <CheckCircle className="w-5 h-5 text-success flex-shrink-0" />
                    <span className="text-sm font-semibold text-foreground leading-snug">
                      {lastIntervention.outcome.description}
                    </span>
                  </div>
                  <span className="text-xs font-medium text-success whitespace-nowrap">
                    {lastIntervention.outcome.effectiveness}%
                  </span>
                </div>
                <div className="text-xs text-muted-foreground">
                  Recovery: {lastIntervention.outcome.recovery}
                </div>
              </div>
            </div>
          </div>

          <button
            onClick={() => onNavigate('history')}
            className="w-full px-6 py-4 bg-muted/30 hover:bg-muted/50 transition-colors border-t border-border"
          >
            <span className="text-sm font-medium text-primary">View all interventions →</span>
          </button>
        </motion.div>

        {/* 4. DEVICE STATUS CARD */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3 }}
          className="bg-card rounded-2xl border border-border p-6"
        >
          <h3 className="font-semibold text-foreground mb-5">Device Status</h3>

          <div className="space-y-4">
            {/* Connection */}
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Wifi className={deviceStatus.connected ? 'w-4 h-4 text-success' : 'w-4 h-4 text-destructive'} />
                <span className="text-sm text-muted-foreground">Connection</span>
              </div>
              <span className={`text-sm font-medium ${deviceStatus.connected ? 'text-success' : 'text-destructive'}`}>
                {deviceStatus.connected ? 'Connected' : 'Disconnected'}
              </span>
            </div>

            {/* Battery */}
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Battery className={`w-4 h-4 ${getBatteryColor(deviceStatus.battery)}`} />
                <span className="text-sm text-muted-foreground">Battery</span>
              </div>
              <span className={`text-sm font-medium ${getBatteryColor(deviceStatus.battery)}`}>
                {deviceStatus.battery}%
              </span>
            </div>

            {/* Sensor Health */}
            <div className="pt-4 border-t border-border">
              <div className="text-xs font-medium text-muted-foreground mb-3">SENSOR HEALTH</div>
              <div className="grid grid-cols-3 gap-3">
                <div className="flex flex-col items-center gap-2 p-3 bg-muted/30 rounded-lg">
                  {getSensorIcon(deviceStatus.sensors.emg)}
                  <span className="text-xs text-muted-foreground font-medium">EMG</span>
                </div>
                <div className="flex flex-col items-center gap-2 p-3 bg-muted/30 rounded-lg">
                  {getSensorIcon(deviceStatus.sensors.heartRate)}
                  <span className="text-xs text-muted-foreground font-medium">Heart</span>
                </div>
                <div className="flex flex-col items-center gap-2 p-3 bg-muted/30 rounded-lg">
                  {getSensorIcon(deviceStatus.sensors.motion)}
                  <span className="text-xs text-muted-foreground font-medium">Motion</span>
                </div>
              </div>
            </div>

            {/* Last Sync */}
            <div className="flex items-center justify-between text-xs pt-4 border-t border-border">
              <span className="text-muted-foreground">Last synced</span>
              <span className="font-medium text-foreground">{deviceStatus.lastSync}</span>
            </div>
          </div>

          <button
            onClick={() => onNavigate('device-pairing')}
            className="w-full mt-4 py-2.5 text-sm font-medium text-primary hover:text-primary/80 transition-colors"
          >
            Manage device →
          </button>
        </motion.div>

        {/* 5. QUICK ACTIONS */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
        >
          <h3 className="font-semibold text-foreground mb-4">Quick Actions</h3>
          <div className="grid grid-cols-2 gap-4">
            <button
              onClick={() => onNavigate('live')}
              className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] rounded-2xl p-6 text-white text-left shadow-lg hover:shadow-xl transition-all active:scale-[0.98]"
            >
              <div className="w-12 h-12 rounded-xl bg-white/20 flex items-center justify-center mb-4">
                <Eye className="w-6 h-6" />
              </div>
              <div className="font-semibold mb-1.5">Live Status</div>
              <div className="text-xs text-white/80 leading-relaxed">Real-time monitoring</div>
            </button>

            <button
              onClick={() => onNavigate('support')}
              className="bg-gradient-to-br from-[#6bb6a0] to-[#7fa3bc] rounded-2xl p-6 text-white text-left shadow-lg hover:shadow-xl transition-all active:scale-[0.98]"
            >
              <div className="w-12 h-12 rounded-xl bg-white/20 flex items-center justify-center mb-4">
                <Heart className="w-6 h-6" />
              </div>
              <div className="font-semibold mb-1.5">Request Support</div>
              <div className="text-xs text-white/80 leading-relaxed">Manual interventions</div>
            </button>

            <button
              onClick={() => onNavigate('progress')}
              className="bg-gradient-to-br from-[#7fa3bc] to-[#9b89c9] rounded-2xl p-6 text-white text-left shadow-lg hover:shadow-xl transition-all active:scale-[0.98] col-span-2"
            >
              <div className="flex items-center gap-4">
                <div className="w-12 h-12 rounded-xl bg-white/20 flex items-center justify-center flex-shrink-0">
                  <TrendingDown className="w-6 h-6" />
                </div>
                <div className="flex-1 min-w-0">
                  <div className="font-semibold mb-1.5">View Progress</div>
                  <div className="text-xs text-white/80 leading-relaxed">Trends and insights over time</div>
                </div>
              </div>
            </button>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
