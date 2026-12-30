import { motion } from 'motion/react';
import {
  Wifi,
  CheckCircle,
  AlertCircle,
  Activity,
  Clock,
  TrendingUp,
  Calendar,
  Bell,
  Settings,
  Play,
  Zap
} from 'lucide-react';

interface DashboardViewProps {
  deviceConnected: boolean;
  currentStatus: 'stable' | 'alert' | 'intervention';
  onNavigate: (screen: string) => void;
}

export function DashboardView({ deviceConnected, currentStatus, onNavigate }: DashboardViewProps) {
  // Status configuration
  const statusConfig = {
    stable: {
      icon: <CheckCircle className="w-8 h-8" />,
      title: 'Stable',
      description: 'All systems normal',
      bg: 'from-[#6bb6a0]/20 to-[#6bb6a0]/5',
      border: 'border-[var(--success)]/20',
      textColor: 'text-[var(--success)]',
    },
    alert: {
      icon: <AlertCircle className="w-8 h-8" />,
      title: 'Alert',
      description: 'Pattern detected',
      bg: 'from-[#f2a154]/20 to-[#f2a154]/5',
      border: 'border-[var(--warning)]/20',
      textColor: 'text-[var(--warning)]',
    },
    intervention: {
      icon: <Activity className="w-8 h-8" />,
      title: 'Intervention Active',
      description: 'Support in progress',
      bg: 'from-[#9b89c9]/20 to-[#9b89c9]/5',
      border: 'border-[var(--info)]/20',
      textColor: 'text-[var(--info)]',
    },
  };

  const current = statusConfig[currentStatus];

  // Daily summary data
  const dailySummary = {
    wearTime: 6.5,
    alerts: 3,
    interventions: 2,
    avgHeartRate: 76,
  };

  // Latest intervention
  const latestIntervention = {
    type: 'Deep Pressure',
    time: '2:30 PM',
    duration: '5 min',
    effectiveness: 'High',
  };

  // Quick actions
  const quickActions = [
    { id: 'live', icon: <Play className="w-5 h-5" />, label: 'Live Status', color: 'from-[#4a7c9e] to-[#6bb6a0]' },
    { id: 'history', icon: <Clock className="w-5 h-5" />, label: 'History', color: 'from-[#6bb6a0] to-[#7fa3bc]' },
    { id: 'progress', icon: <TrendingUp className="w-5 h-5" />, label: 'Progress', color: 'from-[#9b89c9] to-[#a8c5da]' },
    { id: 'alerts', icon: <Bell className="w-5 h-5" />, label: 'Alerts', color: 'from-[#7fa3bc] to-[#4a7c9e]' },
  ];

  return (
    <motion.div
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      transition={{ duration: 0.3 }}
      className="px-4 pt-6 pb-4 space-y-4"
    >
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-foreground">Dashboard</h1>
          <p className="text-muted-foreground text-sm">
            {new Date().toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' })}
          </p>
        </div>
        <button
          onClick={() => onNavigate('settings')}
          className="w-10 h-10 rounded-xl bg-secondary flex items-center justify-center hover:bg-accent transition-colors"
        >
          <Settings className="w-5 h-5 text-secondary-foreground" />
        </button>
      </div>

      {/* Current Regulation Status Card */}
      <motion.div
        initial={{ scale: 0.95, opacity: 0 }}
        animate={{ scale: 1, opacity: 1 }}
        transition={{ delay: 0.1, duration: 0.4 }}
        className={`bg-gradient-to-br ${current.bg} rounded-2xl p-6 border ${current.border}`}
      >
        <div className="flex items-start justify-between mb-4">
          <div className={current.textColor}>
            {current.icon}
          </div>
          {currentStatus === 'intervention' && (
            <motion.div
              animate={{ opacity: [0.5, 1, 0.5] }}
              transition={{ duration: 2, repeat: Infinity }}
              className={`px-3 py-1 rounded-full ${current.textColor} bg-white/50 text-xs flex items-center gap-1.5`}
            >
              <div className="w-1.5 h-1.5 rounded-full bg-current" />
              Active
            </motion.div>
          )}
        </div>
        <h2 className={`text-2xl mb-1 ${current.textColor}`}>{current.title}</h2>
        <p className="text-muted-foreground">{current.description}</p>
      </motion.div>

      {/* Device Connection Status */}
      <motion.button
        initial={{ opacity: 0, y: 10 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.2, duration: 0.4 }}
        onClick={() => onNavigate('device-pairing')}
        className="w-full bg-card rounded-2xl p-4 border border-border hover:bg-secondary transition-colors"
      >
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className={`w-10 h-10 rounded-xl flex items-center justify-center ${
              deviceConnected
                ? 'bg-[var(--success)]/10 text-[var(--success)]'
                : 'bg-[var(--destructive)]/10 text-[var(--destructive)]'
            }`}>
              <Wifi className="w-5 h-5" />
            </div>
            <div className="text-left">
              <h4 className="text-card-foreground">Sensory Wristband</h4>
              <div className="flex items-center gap-2 text-sm">
                <div className={`w-2 h-2 rounded-full ${
                  deviceConnected ? 'bg-[var(--success)]' : 'bg-[var(--destructive)]'
                }`} />
                <span className="text-muted-foreground">
                  {deviceConnected ? 'Connected' : 'Disconnected'}
                </span>
              </div>
            </div>
          </div>
          {deviceConnected && (
            <div className="flex items-center gap-2">
              <div className="text-right">
                <p className="text-xs text-muted-foreground">Battery</p>
                <p className="text-sm text-foreground">78%</p>
              </div>
            </div>
          )}
        </div>
      </motion.button>

      {/* Latest Intervention Summary */}
      <motion.div
        initial={{ opacity: 0, y: 10 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.3, duration: 0.4 }}
        className="bg-card rounded-2xl p-5 border border-border"
      >
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-card-foreground">Latest Intervention</h3>
          <Zap className="w-4 h-4 text-muted-foreground" />
        </div>

        <div className="space-y-3">
          <div className="flex items-center justify-between">
            <span className="text-sm text-muted-foreground">Type</span>
            <span className="text-sm text-foreground font-medium">{latestIntervention.type}</span>
          </div>
          <div className="flex items-center justify-between">
            <span className="text-sm text-muted-foreground">Time</span>
            <span className="text-sm text-foreground">{latestIntervention.time}</span>
          </div>
          <div className="flex items-center justify-between">
            <span className="text-sm text-muted-foreground">Duration</span>
            <span className="text-sm text-foreground">{latestIntervention.duration}</span>
          </div>
          <div className="flex items-center justify-between">
            <span className="text-sm text-muted-foreground">Effectiveness</span>
            <div className="flex items-center gap-1.5">
              <div className="w-2 h-2 rounded-full bg-[var(--success)]" />
              <span className="text-sm text-[var(--success)]">{latestIntervention.effectiveness}</span>
            </div>
          </div>
        </div>
      </motion.div>

      {/* Daily Overview */}
      <motion.div
        initial={{ opacity: 0, y: 10 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.4, duration: 0.4 }}
        className="bg-card rounded-2xl p-5 border border-border"
      >
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-card-foreground">Today's Summary</h3>
          <Calendar className="w-4 h-4 text-muted-foreground" />
        </div>

        <div className="grid grid-cols-2 gap-4">
          <div className="space-y-1">
            <p className="text-xs text-muted-foreground">Wear Time</p>
            <p className="text-2xl text-foreground">{dailySummary.wearTime}<span className="text-sm text-muted-foreground ml-1">hrs</span></p>
          </div>
          <div className="space-y-1">
            <p className="text-xs text-muted-foreground">Avg Heart Rate</p>
            <p className="text-2xl text-foreground">{dailySummary.avgHeartRate}<span className="text-sm text-muted-foreground ml-1">bpm</span></p>
          </div>
          <div className="space-y-1">
            <p className="text-xs text-muted-foreground">Alerts</p>
            <p className="text-2xl text-foreground">{dailySummary.alerts}</p>
          </div>
          <div className="space-y-1">
            <p className="text-xs text-muted-foreground">Interventions</p>
            <p className="text-2xl text-foreground">{dailySummary.interventions}</p>
          </div>
        </div>
      </motion.div>

      {/* Quick Actions */}
      <motion.div
        initial={{ opacity: 0, y: 10 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.5, duration: 0.4 }}
        className="space-y-3"
      >
        <h3 className="text-foreground">Quick Actions</h3>
        <div className="grid grid-cols-2 gap-3">
          {quickActions.map((action, idx) => (
            <motion.button
              key={action.id}
              whileTap={{ scale: 0.95 }}
              onClick={() => onNavigate(action.id)}
              className={`bg-gradient-to-br ${action.color} rounded-xl p-4 text-white flex flex-col items-center gap-2 shadow-md`}
            >
              {action.icon}
              <span className="text-sm font-medium">{action.label}</span>
            </motion.button>
          ))}
        </div>
      </motion.div>
    </motion.div>
  );
}
