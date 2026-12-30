import { motion } from 'motion/react';
import { CheckCircle, Brain, AlertTriangle, Activity, Zap, TrendingDown, Eye, Heart, Wifi, Battery, Clock, ArrowUpRight } from 'lucide-react';

interface ClinicalDashboardTRProps {
  onNavigate: (screen: string) => void;
}

export function ClinicalDashboardTR({ onNavigate }: ClinicalDashboardTRProps) {
  // Regulation state
  const regulationState = {
    status: 'stable', // 'stable' | 'mild_dysregulation' | 'high_risk' | 'intervention_active'
    label: 'Düzenli',
    message: 'Tüm işaretçiler temel aralıkta',
    confidence: 94,
    color: 'from-[#6bb6a0] to-[#7fa3bc]',
    icon: CheckCircle,
    textColor: 'text-[#6bb6a0]',
    bgColor: 'bg-[#6bb6a0]/10',
    borderColor: 'border-[#6bb6a0]/30',
  };

  // Quick metrics preview
  const quickMetrics = [
    { label: 'EMG', value: '32 µV', status: 'normal' },
    { label: 'Kalp Hızı', value: '72 bpm', status: 'normal' },
    { label: 'Hareket', value: 'Düşük', status: 'normal' },
  ];

  // AI Insight
  const aiInsight = {
    icon: Brain,
    color: 'text-[#4a7c9e]',
    bgColor: 'bg-[#4a7c9e]/10',
    message: 'Aktivite desenleri temel davranışla tutarlı',
    detail: 'Son 2 saatte endişe verici eğilim yok',
  };

  // Last intervention
  const lastIntervention = {
    detection: {
      trigger: 'Yüksek EMG + Hızlanan Kalp',
      time: '14:32',
    },
    intervention: {
      type: 'Derin Basınç + Ritmik Titreşim',
      duration: '3 dakika',
      intensity: 'Orta',
    },
    outcome: {
      status: 'Başarılı taban çizgisine dönüş',
      recoveryTime: '7,2 dakika',
      effectiveness: '89%',
    },
  };

  // Device status
  const deviceStatus = {
    connection: 'connected', // 'connected' | 'disconnected'
    battery: 78,
    sensors: [
      { name: 'EMG', status: 'optimal' },
      { name: 'Kalp', status: 'optimal' },
      { name: 'Hareket', status: 'optimal' },
    ],
    lastSync: '2 dakika önce',
  };

  const getBatteryIcon = () => {
    if (deviceStatus.battery > 20) return Battery;
    return BatteryWarning;
  };

  const getBatteryColor = () => {
    if (deviceStatus.battery > 50) return 'text-success';
    if (deviceStatus.battery > 20) return 'text-warning';
    return 'text-destructive';
  };

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <h1 className="text-2xl font-bold mb-1">Ana Sayfa</h1>
        <p className="text-white/80 text-sm">Düzenleme Sisteminiz</p>
      </div>

      <div className="px-6 space-y-6">
        {/* 1. Regulation Status Card (PRIMARY FOCUS) */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className={`bg-gradient-to-br ${regulationState.color} rounded-2xl p-6 text-white shadow-lg`}
        >
          <div className="flex items-start justify-between mb-4">
            <div className="flex-1">
              <div className="flex items-center gap-2 mb-2">
                <regulationState.icon className="w-8 h-8" />
                <div>
                  <h2 className="text-2xl font-bold">{regulationState.label}</h2>
                  <p className="text-white/80 text-sm">{regulationState.message}</p>
                </div>
              </div>
            </div>
            <div className="text-right">
              <div className="text-3xl font-bold mb-1">{regulationState.confidence}%</div>
              <div className="text-xs text-white/70">Güven</div>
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

          {/* Quick metrics preview */}
          <div className="grid grid-cols-3 gap-4 mt-5 pt-5 border-t border-white/20">
            {quickMetrics.map((metric, idx) => (
              <div key={idx}>
                <div className="text-xs text-white/70 mb-1.5">{metric.label}</div>
                <div className="text-sm font-semibold">{metric.value}</div>
              </div>
            ))}
          </div>
        </motion.div>

        {/* 2. AI Insight Card */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1 }}
          className={`bg-card rounded-2xl border-2 border-[#4a7c9e]/20 p-6`}
        >
          <div className="flex items-start gap-4">
            <div className={`w-12 h-12 rounded-xl ${aiInsight.bgColor} flex items-center justify-center flex-shrink-0`}>
              <aiInsight.icon className={`w-6 h-6 ${aiInsight.color}`} />
            </div>
            <div className="flex-1 min-w-0">
              <div className="flex items-center gap-2 mb-2">
                <h3 className="font-semibold text-foreground text-sm">Yapay Zeka Yorumu</h3>
                <span className="px-2.5 py-1 bg-[#4a7c9e]/10 text-[#4a7c9e] text-xs font-medium rounded-full">
                  Gerçek zamanlı
                </span>
              </div>
              <p className="text-foreground font-medium mb-2 leading-snug">{aiInsight.message}</p>
              <p className="text-sm text-muted-foreground leading-relaxed">{aiInsight.detail}</p>
            </div>
          </div>
        </motion.div>

        {/* 3. Last Intervention Card (TELLS THE STORY) */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2 }}
          className="bg-card rounded-2xl border border-border overflow-hidden"
        >
          <div className="px-6 py-4 bg-muted/30 border-b border-border">
            <div className="flex items-center justify-between gap-4">
              <h3 className="font-semibold text-foreground">Son Müdahale Döngüsü</h3>
              <span className="text-xs text-muted-foreground whitespace-nowrap">{lastIntervention.detection.time}</span>
            </div>
          </div>

          <div className="p-6 space-y-5">
            {/* Detection */}
            <div>
              <div className="text-xs font-medium text-muted-foreground mb-2">TESPİT EDİLDİ</div>
              <div className="flex items-start gap-3">
                <AlertTriangle className="w-5 h-5 text-[#f2a154] flex-shrink-0" />
                <p className="text-sm font-medium text-foreground leading-snug">{lastIntervention.detection.trigger}</p>
              </div>
            </div>

            {/* Arrow */}
            <div className="flex justify-center">
              <div className="w-8 h-8 rounded-full bg-muted flex items-center justify-center">
                <Activity className="w-4 h-4 text-muted-foreground rotate-90" />
              </div>
            </div>

            {/* Intervention */}
            <div>
              <div className="text-xs font-medium text-muted-foreground mb-2">MÜDAHALE</div>
              <div className="bg-[#9b89c9]/10 border border-[#9b89c9]/20 rounded-xl p-4">
                <div className="flex items-center gap-3 mb-3">
                  <Zap className="w-5 h-5 text-[#9b89c9] flex-shrink-0" />
                  <span className="text-sm font-semibold text-foreground leading-snug">
                    {lastIntervention.intervention.type}
                  </span>
                </div>
                <div className="text-xs text-muted-foreground">
                  {lastIntervention.intervention.duration} • {lastIntervention.intervention.intensity}
                </div>
              </div>
            </div>

            {/* Arrow */}
            <div className="flex justify-center">
              <div className="w-8 h-8 rounded-full bg-muted flex items-center justify-center">
                <TrendingDown className="w-4 h-4 text-muted-foreground rotate-90" />
              </div>
            </div>

            {/* Outcome */}
            <div>
              <div className="text-xs font-medium text-muted-foreground mb-2">SONUÇ</div>
              <div className="bg-success/10 border border-success/20 rounded-xl p-4">
                <div className="flex items-center justify-between gap-3 mb-3">
                  <div className="flex items-center gap-3 min-w-0">
                    <CheckCircle className="w-5 h-5 text-success flex-shrink-0" />
                    <span className="text-sm font-semibold text-foreground leading-snug">
                      {lastIntervention.outcome.status}
                    </span>
                  </div>
                </div>
                <div className="flex items-center gap-4 text-xs">
                  <div>
                    <span className="text-muted-foreground">İyileşme: </span>
                    <span className="font-semibold text-foreground">{lastIntervention.outcome.recoveryTime}</span>
                  </div>
                  <div>
                    <span className="text-muted-foreground">Etkililik: </span>
                    <span className="font-semibold text-success">{lastIntervention.outcome.effectiveness}</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <button
            onClick={() => onNavigate('history')}
            className="w-full px-6 py-4 bg-muted/30 hover:bg-muted/50 transition-colors border-t border-border"
          >
            <span className="text-sm font-medium text-primary">Tüm müdahale döngülerini görüntüle →</span>
          </button>
        </motion.div>

        {/* 4. Device Status Card */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3 }}
          className="bg-card rounded-2xl border border-border p-6"
        >
          <h3 className="font-semibold text-foreground mb-5">Cihaz Durumu</h3>

          <div className="space-y-4">
            {/* Connection */}
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                {deviceStatus.connection === 'connected' ? (
                  <Wifi className="w-4 h-4 text-success" />
                ) : (
                  <WifiOff className="w-4 h-4 text-destructive" />
                )}
                <span className="text-sm text-muted-foreground">Bağlantı</span>
              </div>
              <span className={`text-sm font-medium ${
                deviceStatus.connection === 'connected' ? 'text-success' : 'text-destructive'
              }`}>
                {deviceStatus.connection === 'connected' ? 'Bağlı' : 'Bağlantı Kesildi'}
              </span>
            </div>

            {/* Battery */}
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                {(() => {
                  const BatteryIcon = getBatteryIcon();
                  return <BatteryIcon className={`w-4 h-4 ${getBatteryColor()}`} />;
                })()}
                <span className="text-sm text-muted-foreground">Pil</span>
              </div>
              <span className={`text-sm font-medium ${getBatteryColor()}`}>
                {deviceStatus.battery}%
              </span>
            </div>

            {/* Sensor Health */}
            <div className="pt-4 border-t border-border">
              <div className="text-xs font-medium text-muted-foreground mb-3">SENSÖR SAĞLIĞI</div>
              <div className="grid grid-cols-3 gap-3">
                {deviceStatus.sensors.map((sensor, idx) => (
                  <div key={idx} className="flex flex-col items-center gap-2 p-3 bg-muted/30 rounded-lg">
                    <CheckCircle className="w-4 h-4 text-success" />
                    <span className="text-xs text-muted-foreground font-medium">{sensor.name}</span>
                  </div>
                ))}
              </div>
            </div>

            {/* Last Sync */}
            <div className="flex items-center justify-between text-xs pt-4 border-t border-border">
              <span className="text-muted-foreground">Son senkronizasyon</span>
              <span className="font-medium text-foreground">{deviceStatus.lastSync}</span>
            </div>
          </div>
        </motion.div>

        {/* 5. Quick Actions */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
          className="space-y-3"
        >
          <h3 className="font-semibold text-foreground mb-4">Hızlı İşlemler</h3>
          <div className="grid grid-cols-2 gap-4">
            <button
              onClick={() => onNavigate('live')}
              className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] rounded-2xl p-6 text-white text-left shadow-lg hover:shadow-xl transition-all active:scale-[0.98]"
            >
              <div className="w-12 h-12 rounded-xl bg-white/20 flex items-center justify-center mb-4">
                <Eye className="w-6 h-6" />
              </div>
              <div className="font-semibold mb-1.5">Canlı Durum</div>
              <div className="text-xs text-white/80 leading-relaxed">Gerçek zamanlı izleme</div>
            </button>

            <button
              onClick={() => onNavigate('manual-support')}
              className="bg-gradient-to-br from-[#6bb6a0] to-[#7fa3bc] rounded-2xl p-6 text-white text-left shadow-lg hover:shadow-xl transition-all active:scale-[0.98]"
            >
              <div className="w-12 h-12 rounded-xl bg-white/20 flex items-center justify-center mb-4">
                <Heart className="w-6 h-6" />
              </div>
              <div className="font-semibold mb-1.5">Destek Talep Et</div>
              <div className="text-xs text-white/80 leading-relaxed">Manuel müdahaleler</div>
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
                  <div className="font-semibold mb-1.5">İlerlemeyi Görüntüle</div>
                  <div className="text-xs text-white/80 leading-relaxed">Zaman içinde eğilimler ve içgörüler</div>
                </div>
              </div>
            </button>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
