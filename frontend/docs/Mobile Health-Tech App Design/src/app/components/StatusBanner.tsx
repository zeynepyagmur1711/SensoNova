import { motion } from 'motion/react';
import { Wifi, WifiOff, CheckCircle, AlertCircle, Activity } from 'lucide-react';

interface StatusBannerProps {
  connected: boolean;
  status: 'stable' | 'alert' | 'intervention';
}

export function StatusBanner({ connected, status }: StatusBannerProps) {
  const statusConfig = {
    stable: {
      icon: <CheckCircle className="w-4 h-4" />,
      text: 'All systems stable',
      bg: 'bg-[var(--success)]/10',
      text_color: 'text-[var(--success)]',
      border: 'border-[var(--success)]/20',
    },
    alert: {
      icon: <AlertCircle className="w-4 h-4" />,
      text: 'Deviation detected',
      bg: 'bg-[var(--warning)]/10',
      text_color: 'text-[var(--warning)]',
      border: 'border-[var(--warning)]/20',
    },
    intervention: {
      icon: <Activity className="w-4 h-4" />,
      text: 'Intervention active',
      bg: 'bg-[var(--info)]/10',
      text_color: 'text-[var(--info)]',
      border: 'border-[var(--info)]/20',
    },
  };

  const current = statusConfig[status];

  return (
    <div className="space-y-2">
      {/* Connection Status */}
      <div className={`flex items-center gap-2 px-3 py-2 rounded-xl ${
        connected ? 'bg-[var(--success)]/10 text-[var(--success)]' : 'bg-[var(--destructive)]/10 text-[var(--destructive)]'
      }`}>
        {connected ? <Wifi className="w-4 h-4" /> : <WifiOff className="w-4 h-4" />}
        <span className="text-sm">{connected ? 'Device connected' : 'Device disconnected'}</span>
      </div>

      {/* System Status */}
      <motion.div
        key={status}
        initial={{ scale: 0.95, opacity: 0 }}
        animate={{ scale: 1, opacity: 1 }}
        transition={{ duration: 0.3 }}
        className={`flex items-center gap-2 px-4 py-3 rounded-xl border ${current.bg} ${current.text_color} ${current.border}`}
      >
        {current.icon}
        <span className="text-sm">{current.text}</span>
      </motion.div>
    </div>
  );
}
