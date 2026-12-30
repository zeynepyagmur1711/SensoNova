import { Brain, Activity, Heart, TrendingUp, TrendingDown, Minus, CheckCircle, AlertTriangle, Zap, Info } from 'lucide-react';
import { LineChart, Line, XAxis, YAxis, ResponsiveContainer, ReferenceLine } from 'recharts';
import { useState } from 'react';
import { motion } from 'motion/react';

interface RefinedLiveMonitoringTRProps {
  onBack: () => void;
}

export function RefinedLiveMonitoringTR({ onBack }: RefinedLiveMonitoringTRProps) {
  const [selectedMood, setSelectedMood] = useState<string | null>(null);

  // Current regulation state
  const regulationState = {
    status: 'stable', // 'stable' | 'mild_dysregulation' | 'high_risk' | 'intervention_active'
    label: 'Düzenli',
    color: 'from-[#6bb6a0] to-[#7fa3bc]',
    icon: CheckCircle,
    textColor: 'text-[#6bb6a0]',
    bgColor: 'bg-[#6bb6a0]/10',
    borderColor: 'border-[#6bb6a0]/30',
  };

  // Risk level
  const riskLevel = {
    level: 'low', // 'low' | 'moderate' | 'elevated'
    label: 'Düşük Risk',
    color: 'text-success',
    bgColor: 'bg-success/10',
  };

  // Short-term trend (last 5 minutes)
  const shortTermTrend = {
    direction: 'stable', // 'improving' | 'stable' | 'worsening'
    label: 'Sabit',
    icon: Minus,
    color: 'text-muted-foreground',
    description: 'Son 5 dakikada önemli bir değişiklik yok',
  };

  // Real-time sensor data
  const currentReadings = {
    emg: { value: 32, baseline: 28, unit: 'µV' },
    heartRate: { value: 72, baseline: 68, unit: 'vuru/dk' },
    motion: { value: 'Düşük', status: 'normal' },
  };

  // System interpretation
  const systemInterpretation = [
    { text: 'Aktivite desenleri taban çizgisiyle tutarlı', status: 'normal' },
    { text: 'Kalp hızı beklenen aralıkta sabit', status: 'normal' },
    { text: 'EMG seviyeleri tipik varyasyon gösteriyor', status: 'normal' },
  ];

  // Trend data (last 15 minutes)
  const trendData = [
    { time: '15dk önce', emg: 29, hr: 69 },
    { time: '12dk önce', emg: 30, hr: 70 },
    { time: '9dk önce', emg: 28, hr: 68 },
    { time: '6dk önce', emg: 31, hr: 71 },
    { time: '3dk önce', emg: 33, hr: 72 },
    { time: 'Şimdi', emg: 32, hr: 72 },
  ];

  // System action
  const systemAction = {
    status: 'monitoring', // 'monitoring' | 'suggestion_pending' | 'intervention_active'
    label: 'Aktif İzleme',
    description: 'Sistem desenleri gözlemliyor. Şu anda müdahaleye gerek yok.',
    color: 'text-[#4a7c9e]',
    bgColor: 'bg-[#4a7c9e]/10',
    icon: Activity,
  };

  // Self-report options
  const moodOptions = [
    { id: 'calm', label: 'Sakin', icon: '😌', color: 'bg-success/10 border-success/30 text-success' },
    { id: 'uncomfortable', label: 'Rahatsız', icon: '😟', color: 'bg-warning/10 border-warning/30 text-warning' },
    { id: 'stressed', label: 'Stresli', icon: '😰', color: 'bg-destructive/10 border-destructive/30 text-destructive' },
    { id: 'need-support', label: 'Desteğe İhtiyacım Var', icon: '🆘', color: 'bg-[#9b89c9]/10 border-[#9b89c9]/30 text-[#9b89c9]' },
  ];

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <button onClick={onBack} className="mb-4 text-white/90 hover:text-white">
          ← Geri
        </button>
        <h1 className="text-2xl font-bold mb-1">Canlı Durum</h1>
        <p className="text-white/80 text-sm">Gerçek zamanlı düzenleme izleme</p>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* Current Regulation State */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className={`bg-gradient-to-br ${regulationState.color} rounded-2xl p-6 text-white shadow-lg`}
        >
          <div className="flex items-start justify-between mb-4">
            <div className="flex items-center gap-3">
              <div className="w-12 h-12 rounded-xl bg-white/20 backdrop-blur-sm flex items-center justify-center">
                <regulationState.icon className="w-7 h-7" />
              </div>
              <div>
                <div className="text-xs text-white/70 mb-1">Mevcut Durum</div>
                <h2 className="text-2xl font-bold">{regulationState.label}</h2>
              </div>
            </div>
          </div>

          {/* Risk Level and Short-term Trend */}
          <div className="grid grid-cols-2 gap-4">
            <div className="bg-white/10 backdrop-blur-sm rounded-lg p-4">
              <div className="text-xs text-white/70 mb-2">Risk Seviyesi</div>
              <div className="text-sm font-semibold">{riskLevel.label}</div>
            </div>
            <div className="bg-white/10 backdrop-blur-sm rounded-lg p-4">
              <div className="text-xs text-white/70 mb-2">Kısa Vadeli Eğilim</div>
              <div className="flex items-center gap-1.5">
                <shortTermTrend.icon className="w-4 h-4" />
                <span className="text-sm font-semibold">{shortTermTrend.label}</span>
              </div>
            </div>
          </div>

          <p className="text-xs text-white/80 mt-4">{shortTermTrend.description}</p>
        </motion.div>

        {/* System Interpretation */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1 }}
          className="bg-card rounded-2xl border border-border p-6"
        >
          <div className="flex items-start gap-4 mb-4">
            <div className="w-12 h-12 rounded-xl bg-[#4a7c9e]/10 flex items-center justify-center flex-shrink-0">
              <Brain className="w-6 h-6 text-[#4a7c9e]" />
            </div>
            <div className="flex-1 min-w-0">
              <h3 className="font-semibold text-foreground mb-2">Sistem Yorumu</h3>
              <p className="text-xs text-muted-foreground">Yapay zeka şu anda ne gözlemliyor</p>
            </div>
          </div>

          <div className="space-y-2">
            {systemInterpretation.map((item, idx) => (
              <div key={idx} className="flex items-start gap-2">
                <CheckCircle className="w-4 h-4 text-success flex-shrink-0 mt-0.5" />
                <p className="text-sm text-foreground/90">{item.text}</p>
              </div>
            ))}
          </div>
        </motion.div>

        {/* Current Metrics */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2 }}
        >
          <h3 className="font-semibold text-foreground mb-4">Mevcut Metrikler</h3>

          <div className="grid grid-cols-2 gap-4 mb-4">
            <div className="bg-card rounded-xl border border-border p-4">
              <div className="flex items-center gap-2 mb-2">
                <Activity className="w-5 h-5 text-[#4a7c9e] flex-shrink-0" />
                <span className="text-xs text-muted-foreground font-medium">EMG</span>
              </div>
              <div className="text-2xl font-bold text-foreground leading-snug">{currentReadings.emg.value}</div>
              <div className="text-xs text-muted-foreground">{currentReadings.emg.unit}</div>
              <div className="text-xs text-success mt-2">Taban çizgisi: {currentReadings.emg.baseline}{currentReadings.emg.unit}</div>
            </div>

            <div className="bg-card rounded-xl border border-border p-4">
              <div className="flex items-center gap-2 mb-2">
                <Heart className="w-5 h-5 text-[#f2a154] flex-shrink-0" />
                <span className="text-xs text-muted-foreground font-medium">Kalp Hızı</span>
              </div>
              <div className="text-2xl font-bold text-foreground leading-snug">{currentReadings.heartRate.value}</div>
              <div className="text-xs text-muted-foreground">{currentReadings.heartRate.unit}</div>
              <div className="text-xs text-success mt-2">Taban çizgisi: {currentReadings.heartRate.baseline}{currentReadings.heartRate.unit}</div>
            </div>
          </div>

          {/* Trend Chart */}
          <div className="bg-card rounded-xl border border-border p-4">
            <div className="text-sm font-medium text-foreground mb-4">15 Dakikalık Eğilim</div>
            <div className="h-40">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={trendData}>
                  <XAxis dataKey="time" stroke="var(--muted-foreground)" fontSize={10} />
                  <YAxis stroke="var(--muted-foreground)" fontSize={10} />
                  <ReferenceLine y={currentReadings.emg.baseline} stroke="var(--success)" strokeDasharray="3 3" opacity={0.5} />
                  <Line type="monotone" dataKey="emg" stroke="#4a7c9e" strokeWidth={2} dot={false} key="emg-line" />
                  <Line type="monotone" dataKey="hr" stroke="#f2a154" strokeWidth={2} dot={false} key="hr-line" />
                </LineChart>
              </ResponsiveContainer>
            </div>
            <div className="flex items-center justify-center gap-4 mt-2">
              <div className="flex items-center gap-1.5">
                <div className="w-3 h-3 rounded-full bg-[#4a7c9e]" />
                <span className="text-xs text-muted-foreground">EMG</span>
              </div>
              <div className="flex items-center gap-1.5">
                <div className="w-3 h-3 rounded-full bg-[#f2a154]" />
                <span className="text-xs text-muted-foreground">Kalp Hızı</span>
              </div>
            </div>
          </div>
        </motion.div>

        {/* Self-Report Section */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3 }}
          className="bg-card rounded-2xl border border-border p-6"
        >
          <h3 className="font-semibold text-foreground mb-2">Kendinizi Nasıl Hissediyorsunuz?</h3>
          <p className="text-xs text-muted-foreground mb-4">Girdileriniz sistemin öğrenmesine ve uyum sağlamasına yardımcı olur</p>

          <div className="grid grid-cols-2 gap-4">
            {moodOptions.map((mood) => (
              <button
                key={mood.id}
                onClick={() => setSelectedMood(mood.id)}
                className={`p-4 rounded-xl border-2 transition-all ${
                  selectedMood === mood.id
                    ? mood.color + ' font-semibold'
                    : 'bg-card border-border text-foreground hover:bg-muted/50'
                }`}
              >
                <div className="text-2xl mb-2">{mood.icon}</div>
                <div className="text-sm font-medium">{mood.label}</div>
              </button>
            ))}
          </div>

          {selectedMood === 'need-support' && (
            <motion.div
              initial={{ opacity: 0, height: 0 }}
              animate={{ opacity: 1, height: 'auto' }}
              className="mt-4 p-4 bg-[#9b89c9]/10 border border-[#9b89c9]/30 rounded-lg"
            >
              <p className="text-sm text-foreground/90 mb-4">Yardım etmek için buradayız. Ne yapmak istersiniz?</p>
              <div className="flex gap-2">
                <button className="flex-1 py-2 px-4 bg-[#9b89c9] text-white rounded-lg text-sm font-medium">
                  Manuel Destek Talep Et
                </button>
                <button className="flex-1 py-2 px-4 bg-card border border-border rounded-lg text-sm font-medium">
                  Bakıcıyla İletişime Geç
                </button>
              </div>
            </motion.div>
          )}
        </motion.div>

        {/* System Action Section */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
          className={`${systemAction.bgColor} border-2 ${systemAction.bgColor.replace('/10', '/30')} rounded-2xl p-6`}
        >
          <div className="flex items-start gap-4">
            <div className={`w-12 h-12 rounded-xl ${systemAction.bgColor.replace('/10', '/20')} flex items-center justify-center flex-shrink-0`}>
              <systemAction.icon className={`w-6 h-6 ${systemAction.color}`} />
            </div>
            <div className="flex-1 min-w-0">
              <h3 className="font-semibold text-foreground mb-2">Sistem İşlemi</h3>
              <div className={`text-sm font-medium ${systemAction.color} mb-2`}>{systemAction.label}</div>
              <p className="text-sm text-foreground/80 leading-relaxed">{systemAction.description}</p>
            </div>
          </div>
        </motion.div>

        {/* Educational Info */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5 }}
          className="flex items-start gap-4 p-4 bg-info/10 border border-info/20 rounded-xl"
        >
          <Info className="w-6 h-6 text-info flex-shrink-0 mt-0.5" />
          <div className="flex-1 min-w-0">
            <h4 className="font-semibold text-foreground text-sm mb-2">Bu Ekran Hakkında</h4>
            <p className="text-xs text-foreground/80 leading-relaxed">
              Bu ekran, giyilebilir cihazınızdan gelen gerçek zamanlı verileri gösterir. Sistem, düzensizliğin erken belirtilerini tespit etmek için desenleri sürekli analiz eder ve gerektiğinde müdahaleler önerebilir veya uygulayabilir. Kontrol her zaman sizde kalır.
            </p>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
