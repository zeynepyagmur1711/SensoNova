import { motion } from 'motion/react';

interface SensorCardProps {
  icon: React.ReactNode;
  label: string;
  value: string | number;
  unit: string;
  status: 'normal' | 'elevated';
  color: 'blue' | 'green' | 'purple';
}

export function SensorCard({ icon, label, value, unit, status, color }: SensorCardProps) {
  const colorClasses = {
    blue: 'text-[var(--chart-1)]',
    green: 'text-[var(--chart-2)]',
    purple: 'text-[var(--chart-3)]',
  };

  const bgClasses = {
    blue: 'bg-[var(--chart-1)]/10',
    green: 'bg-[var(--chart-2)]/10',
    purple: 'bg-[var(--chart-3)]/10',
  };

  return (
    <motion.div
      initial={{ scale: 0.95, opacity: 0 }}
      animate={{ scale: 1, opacity: 1 }}
      transition={{ duration: 0.3 }}
      className="bg-card rounded-2xl p-5 border border-border"
    >
      <div className="flex items-start justify-between">
        <div className="flex items-center gap-3">
          <div className={`${bgClasses[color]} ${colorClasses[color]} p-2.5 rounded-xl`}>
            {icon}
          </div>
          <div>
            <p className="text-sm text-muted-foreground">{label}</p>
            <div className="flex items-baseline gap-1.5 mt-1">
              <span className="text-3xl text-card-foreground tabular-nums">{value}</span>
              <span className="text-sm text-muted-foreground">{unit}</span>
            </div>
          </div>
        </div>

        {status === 'elevated' && (
          <motion.div
            initial={{ scale: 0 }}
            animate={{ scale: 1 }}
            transition={{ type: 'spring', stiffness: 200 }}
            className="flex items-center gap-1 px-2.5 py-1 bg-[var(--warning)]/10 text-[var(--warning)] rounded-full text-xs"
          >
            Elevated
          </motion.div>
        )}
      </div>
    </motion.div>
  );
}
