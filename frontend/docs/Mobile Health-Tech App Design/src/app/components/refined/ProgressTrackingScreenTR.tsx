import { useState } from 'react';
import { motion } from 'motion/react';
import { TrendingUp, TrendingDown, Minus, AlertTriangle, Zap, Clock, Activity, CheckCircle } from 'lucide-react';
import { BarChart, Bar, LineChart, Line, ResponsiveContainer, XAxis, YAxis } from 'recharts';

interface ProgressTrackingScreenTRProps {
  onBack?: () => void;
}

type TimeView = 'daily' | 'weekly' | 'monthly';
type TrendStatus = 'improving' | 'stable' | 'worsening';

export function ProgressTrackingScreenTR({ onBack }: ProgressTrackingScreenTRProps) {
  const [timeView, setTimeView] = useState<TimeView>('weekly');

  // Sample data for weekly view
  const weeklyData = {
    dysregulationEvents: [
      { day: 'Pzt', count: 2 },
      { day: 'Sal', count: 1 },
      { day: 'Çar', count: 3 },
      { day: 'Per', count: 1 },
      { day: 'Cum', count: 2 },
      { day: 'Cmt', count: 1 },
      { day: 'Paz', count: 1 },
    ],
    interventions: [
      { day: 'Pzt', count: 3 },
      { day: 'Sal', count: 2 },
      { day: 'Çar', count: 4 },
      { day: 'Per', count: 2 },
      { day: 'Cum', count: 3 },
      { day: 'Cmt', count: 2 },
      { day: 'Paz', count: 2 },
    ],
    recoveryTime: [
      { day: 'Pzt', time: 8.2 },
      { day: 'Sal', time: 6.5 },
      { day: 'Çar', time: 9.1 },
      { day: 'Per', time: 5.8 },
      { day: 'Cum', time: 6.2 },
      { day: 'Cmt', time: 5.5 },
      { day: 'Paz', time: 5.1 },
    ],
    usage: [
      { day: 'Pzt', hours: 7.2 },
      { day: 'Sal', hours: 6.8 },
      { day: 'Çar', hours: 8.1 },
      { day: 'Per', hours: 7.5 },
      { day: 'Cum', hours: 7.8 },
      { day: 'Cmt', hours: 6.2 },
      { day: 'Paz', hours: 6.9 },
    ],
  };

  // Clinical metrics summary
  const metrics = {
    dysregulationEvents: {
      total: 11,
      average: 1.6,
      trend: 'improving' as TrendStatus,
      change: -18,
      description: 'günlük',
    },
    interventions: {
      total: 18,
      average: 2.6,
      trend: 'stable' as TrendStatus,
      change: -3,
      description: 'günlük',
    },
    recoveryTime: {
      average: 6.6,
      trend: 'improving' as TrendStatus,
      change: -22,
      description: 'dakika',
    },
    usageDuration: {
      average: 7.2,
      total: 50.5,
      trend: 'stable' as TrendStatus,
      change: 5,
      description: 'saat/gün',
    },
  };

  const getTrendConfig = (trend: TrendStatus) => {
    switch (trend) {
      case 'improving':
        return {
          icon: TrendingUp,
          color: 'text-success',
          bgColor: 'bg-success/10',
          borderColor: 'border-success/30',
          label: 'İyileşiyor',
        };
      case 'stable':
        return {
          icon: Minus,
          color: 'text-[#4a7c9e]',
          bgColor: 'bg-[#4a7c9e]/10',
          borderColor: 'border-[#4a7c9e]/30',
          label: 'Stabil',
        };
      case 'worsening':
        return {
          icon: TrendingDown,
          color: 'text-warning',
          bgColor: 'bg-warning/10',
          borderColor: 'border-warning/30',
          label: 'Dikkat Gerekli',
        };
    }
  };

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <h1 className="text-2xl font-bold mb-1">Klinik İlerleme</h1>
        <p className="text-white/80 text-sm">Regülasyon yolculuğunuzu zaman içinde izleyin</p>
      </div>

      <div className="px-6 py-6 space-y-5">
        {/* Time View Selector */}
        <div className="flex gap-2">
          {(['daily', 'weekly', 'monthly'] as TimeView[]).map((view) => (
            <button
              key={view}
              onClick={() => setTimeView(view)}
              className={`flex-1 py-2 px-4 rounded-xl text-sm font-medium transition-colors ${
                timeView === view
                  ? 'bg-primary text-primary-foreground'
                  : 'bg-muted text-muted-foreground hover:bg-muted/80'
              }`}
            >
              {view === 'daily' && 'Bugün'}
              {view === 'weekly' && 'Bu Hafta'}
              {view === 'monthly' && 'Bu Ay'}
            </button>
          ))}
        </div>

        {/* Key Metrics Summary */}
        <div className="grid grid-cols-2 gap-3">
          {/* Dysregulation Events */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            className={`rounded-2xl border-2 ${getTrendConfig(metrics.dysregulationEvents.trend).borderColor} ${getTrendConfig(metrics.dysregulationEvents.trend).bgColor} p-4`}
          >
            <div className="flex items-center gap-2 mb-2">
              <AlertTriangle className={`w-5 h-5 ${getTrendConfig(metrics.dysregulationEvents.trend).color}`} />
              <h3 className="text-xs font-semibold text-foreground">Olaylar</h3>
            </div>
            <div className="text-3xl font-bold text-foreground mb-1">{metrics.dysregulationEvents.total}</div>
            <div className="text-xs text-muted-foreground mb-2">{metrics.dysregulationEvents.average} {metrics.dysregulationEvents.description}</div>
            <div className={`flex items-center gap-1 ${getTrendConfig(metrics.dysregulationEvents.trend).color} text-xs font-medium`}>
              {(() => {
                const TrendIcon = getTrendConfig(metrics.dysregulationEvents.trend).icon;
                return <TrendIcon className="w-3 h-3" />;
              })()}
              <span>%{Math.abs(metrics.dysregulationEvents.change)} {getTrendConfig(metrics.dysregulationEvents.trend).label}</span>
            </div>
          </motion.div>

          {/* Interventions */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.05 }}
            className={`rounded-2xl border-2 ${getTrendConfig(metrics.interventions.trend).borderColor} ${getTrendConfig(metrics.interventions.trend).bgColor} p-4`}
          >
            <div className="flex items-center gap-2 mb-2">
              <Zap className={`w-5 h-5 ${getTrendConfig(metrics.interventions.trend).color}`} />
              <h3 className="text-xs font-semibold text-foreground">Müdahaleler</h3>
            </div>
            <div className="text-3xl font-bold text-foreground mb-1">{metrics.interventions.total}</div>
            <div className="text-xs text-muted-foreground mb-2">{metrics.interventions.average} {metrics.interventions.description}</div>
            <div className={`flex items-center gap-1 ${getTrendConfig(metrics.interventions.trend).color} text-xs font-medium`}>
              {(() => {
                const TrendIcon = getTrendConfig(metrics.interventions.trend).icon;
                return <TrendIcon className="w-3 h-3" />;
              })()}
              <span>%{Math.abs(metrics.interventions.change)} {getTrendConfig(metrics.interventions.trend).label}</span>
            </div>
          </motion.div>

          {/* Recovery Time */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.1 }}
            className={`rounded-2xl border-2 ${getTrendConfig(metrics.recoveryTime.trend).borderColor} ${getTrendConfig(metrics.recoveryTime.trend).bgColor} p-4`}
          >
            <div className="flex items-center gap-2 mb-2">
              <Clock className={`w-5 h-5 ${getTrendConfig(metrics.recoveryTime.trend).color}`} />
              <h3 className="text-xs font-semibold text-foreground">Ort. İyileşme</h3>
            </div>
            <div className="text-3xl font-bold text-foreground mb-1">{metrics.recoveryTime.average}</div>
            <div className="text-xs text-muted-foreground mb-2">{metrics.recoveryTime.description}</div>
            <div className={`flex items-center gap-1 ${getTrendConfig(metrics.recoveryTime.trend).color} text-xs font-medium`}>
              {(() => {
                const TrendIcon = getTrendConfig(metrics.recoveryTime.trend).icon;
                return <TrendIcon className="w-3 h-3" />;
              })()}
              <span>%{Math.abs(metrics.recoveryTime.change)} {getTrendConfig(metrics.recoveryTime.trend).label}</span>
            </div>
          </motion.div>

          {/* Usage Duration */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.15 }}
            className={`rounded-2xl border-2 ${getTrendConfig(metrics.usageDuration.trend).borderColor} ${getTrendConfig(metrics.usageDuration.trend).bgColor} p-4`}
          >
            <div className="flex items-center gap-2 mb-2">
              <Activity className={`w-5 h-5 ${getTrendConfig(metrics.usageDuration.trend).color}`} />
              <h3 className="text-xs font-semibold text-foreground">Kullanım</h3>
            </div>
            <div className="text-3xl font-bold text-foreground mb-1">{metrics.usageDuration.average}</div>
            <div className="text-xs text-muted-foreground mb-2">{metrics.usageDuration.description}</div>
            <div className={`flex items-center gap-1 ${getTrendConfig(metrics.usageDuration.trend).color} text-xs font-medium`}>
              {(() => {
                const TrendIcon = getTrendConfig(metrics.usageDuration.trend).icon;
                return <TrendIcon className="w-3 h-3" />;
              })()}
              <span>%{Math.abs(metrics.usageDuration.change)} {getTrendConfig(metrics.usageDuration.trend).label}</span>
            </div>
          </motion.div>
        </div>

        {/* Dysregulation Events Chart */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2 }}
          className="bg-card rounded-2xl border border-border p-5"
        >
          <h3 className="font-semibold text-foreground mb-3">Düzensizlik Olayları</h3>
          <div className="h-48">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={weeklyData.dysregulationEvents}>
                <XAxis dataKey="day" stroke="var(--muted-foreground)" fontSize={12} />
                <YAxis stroke="var(--muted-foreground)" fontSize={12} />
                <Bar dataKey="count" fill="#f2a154" radius={[8, 8, 0, 0]} key="dysregulation-bar" />
              </BarChart>
            </ResponsiveContainer>
          </div>
          <p className="text-xs text-muted-foreground mt-3">
            Düşük daha iyidir. Daha az düzensizlik olayı, gelişmiş öz-regülasyon gösterir.
          </p>
        </motion.div>

        {/* Recovery Time Trend */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.25 }}
          className="bg-card rounded-2xl border border-border p-5"
        >
          <h3 className="font-semibold text-foreground mb-3">İyileşme Süresi Eğilimi</h3>
          <div className="h-48">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={weeklyData.recoveryTime}>
                <XAxis dataKey="day" stroke="var(--muted-foreground)" fontSize={12} />
                <YAxis stroke="var(--muted-foreground)" fontSize={12} />
                <Line type="monotone" dataKey="time" stroke="#6bb6a0" strokeWidth={3} dot={{ fill: '#6bb6a0', r: 4 }} key="recovery-line" />
              </LineChart>
            </ResponsiveContainer>
          </div>
          <p className="text-xs text-muted-foreground mt-3">
            Azalan iyileşme süresi, sisteminizin müdahalelere daha hızlı yanıt verdiğini gösterir.
          </p>
        </motion.div>

        {/* Device Usage */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3 }}
          className="bg-card rounded-2xl border border-border p-5"
        >
          <h3 className="font-semibold text-foreground mb-3">Günlük Cihaz Kullanımı</h3>
          <div className="h-48">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={weeklyData.usage}>
                <XAxis dataKey="day" stroke="var(--muted-foreground)" fontSize={12} />
                <YAxis stroke="var(--muted-foreground)" fontSize={12} />
                <Bar dataKey="hours" fill="#4a7c9e" radius={[8, 8, 0, 0]} key="usage-bar" />
              </BarChart>
            </ResponsiveContainer>
          </div>
          <p className="text-xs text-muted-foreground mt-3">
            Tutarlı kullanım, sistemin desenlerinizi öğrenmesine ve daha iyi destek sağlamasına yardımcı olur.
          </p>
        </motion.div>

        {/* Clinical Summary */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.35 }}
          className="bg-gradient-to-br from-[#6bb6a0]/10 to-[#4a7c9e]/10 border-2 border-[#6bb6a0]/30 rounded-2xl p-5"
        >
          <div className="flex items-start gap-3">
            <div className="w-10 h-10 rounded-xl bg-[#6bb6a0]/20 flex items-center justify-center flex-shrink-0">
              <CheckCircle className="w-6 h-6 text-[#6bb6a0]" />
            </div>
            <div>
              <h3 className="font-semibold text-foreground mb-2">Klinik İlerleme Özeti</h3>
              <p className="text-sm text-foreground/80 leading-relaxed">
                Bu hafta mükemmel ilerleme kaydediyorsunuz. Düzensizlik olaylarınız %18 azaldı ve iyileşme süreniz istikrarlı bir şekilde iyileşiyor. Bu, sistemin desenlerinizi etkili bir şekilde öğrendiğini ve zamanında destek sağladığını gösteriyor.
              </p>
            </div>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
