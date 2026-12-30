import { useState } from 'react';
import { motion } from 'motion/react';
import { Activity, RotateCw, Heart, TrendingUp, TrendingDown, Minus, CheckCircle, AlertCircle, Info } from 'lucide-react';
import { LineChart, Line, ResponsiveContainer, ReferenceLine } from 'recharts';

interface SensorMonitoringScreenTRProps {
  onBack?: () => void;
}

type TrendStatus = 'normal' | 'elevated' | 'decreasing' | 'irregular';

export function SensorMonitoringScreenTR({ onBack }: SensorMonitoringScreenTRProps) {
  // EMG sensor data
  const emgSensor = {
    current: 42,
    baseline: 28,
    unit: 'µV',
    trend: 'elevated' as TrendStatus,
    trendLabel: 'Yüksek',
    trendIcon: TrendingUp,
    interpretation: 'Motor aktivite taban çizgisinin üzerinde',
    details: 'Kas gerginliği kişisel taban çizginizden daha yüksek. Bu fiziksel aktiviteyi veya vücutta gerginlik tutmayı gösterebilir.',
    trendData: [
      { t: 0, v: 28 }, { t: 1, v: 30 }, { t: 2, v: 32 }, { t: 3, v: 35 },
      { t: 4, v: 38 }, { t: 5, v: 40 }, { t: 6, v: 42 }, { t: 7, v: 43 },
      { t: 8, v: 42 }, { t: 9, v: 42 },
    ],
  };

  // Gyroscope / Motion sensor data
  const motionSensor = {
    current: 'Orta',
    pattern: 'Tekrarlayan',
    trend: 'irregular' as TrendStatus,
    trendLabel: 'Düzensiz Desen',
    trendIcon: AlertCircle,
    interpretation: 'Olası tremor deseni tespit edildi',
    details: 'Hareket desenleri, kendi kendini sakinleştirme davranışını, uyarı arayışını veya hafif tremoru gösterebilecek tekrarlayan döngüler gösteriyor.',
    trendData: [
      { t: 0, v: 0.2 }, { t: 1, v: 0.5 }, { t: 2, v: 0.3 }, { t: 3, v: 0.6 },
      { t: 4, v: 0.4 }, { t: 5, v: 0.7 }, { t: 6, v: 0.5 }, { t: 7, v: 0.8 },
      { t: 8, v: 0.6 }, { t: 9, v: 0.5 },
    ],
  };

  // Heart rate sensor data
  const heartRateSensor = {
    current: 78,
    baseline: 68,
    unit: 'vuru/dk',
    trend: 'normal' as TrendStatus,
    trendLabel: 'Sabit',
    trendIcon: Minus,
    interpretation: 'Kalp hızı normal aralıkta',
    details: 'Kardiyovasküler aktivite sabit ve dinlenme kalp hızı bölgenizde. Stres veya uyarılma belirtisi yok.',
    trendData: [
      { t: 0, v: 76 }, { t: 1, v: 77 }, { t: 2, v: 78 }, { t: 3, v: 77 },
      { t: 4, v: 78 }, { t: 5, v: 79 }, { t: 6, v: 78 }, { t: 7, v: 77 },
      { t: 8, v: 78 }, { t: 9, v: 78 },
    ],
  };

  const getTrendConfig = (trend: TrendStatus) => {
    switch (trend) {
      case 'normal':
        return {
          color: 'text-success',
          bgColor: 'bg-success/10',
          borderColor: 'border-success/30',
          lineColor: '#6bb6a0',
        };
      case 'elevated':
        return {
          color: 'text-warning',
          bgColor: 'bg-warning/10',
          borderColor: 'border-warning/30',
          lineColor: '#f2a154',
        };
      case 'decreasing':
        return {
          color: 'text-[#4a7c9e]',
          bgColor: 'bg-[#4a7c9e]/10',
          borderColor: 'border-[#4a7c9e]/30',
          lineColor: '#4a7c9e',
        };
      case 'irregular':
        return {
          color: 'text-destructive',
          bgColor: 'bg-destructive/10',
          borderColor: 'border-destructive/30',
          lineColor: '#ef4444',
        };
      default:
        return {
          color: 'text-muted-foreground',
          bgColor: 'bg-muted/10',
          borderColor: 'border-muted',
          lineColor: '#888888',
        };
    }
  };

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <h1 className="text-2xl font-bold mb-1">Sensör Verileri</h1>
        <p className="text-white/80 text-sm">Yorumlu gerçek zamanlı fizyolojik izleme</p>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* EMG Sensor */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="bg-card rounded-2xl border border-border overflow-hidden"
        >
          <div className="bg-gradient-to-r from-[#4a7c9e]/5 to-[#6bb6a0]/5 px-6 py-4 border-b border-border">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-4">
                <div className="w-12 h-12 rounded-xl bg-[#4a7c9e]/10 flex items-center justify-center flex-shrink-0">
                  <Activity className="w-6 h-6 text-[#4a7c9e]" />
                </div>
                <div className="flex-1 min-w-0">
                  <h3 className="font-semibold text-foreground">Kas Aktivitesi (EMG)</h3>
                  <p className="text-xs text-muted-foreground">Elektromiyografi sensörü</p>
                </div>
              </div>
            </div>
          </div>

          <div className="p-6 space-y-4">
            {/* Status Label */}
            <div className="flex items-center justify-between gap-4">
              <div className="flex items-center gap-2 flex-1 min-w-0">
                <emgSensor.trendIcon className={`w-5 h-5 ${getTrendConfig(emgSensor.trend).color} flex-shrink-0`} />
                <div className="min-w-0">
                  <div className="text-xs text-muted-foreground">Durum</div>
                  <div className={`text-sm font-semibold ${getTrendConfig(emgSensor.trend).color}`}>
                    {emgSensor.trendLabel}
                  </div>
                </div>
              </div>
              <div className="text-right flex-shrink-0">
                <div className="text-2xl font-bold text-foreground">{emgSensor.current}</div>
                <div className="text-xs text-muted-foreground">{emgSensor.unit}</div>
              </div>
            </div>

            {/* Simplified Trend */}
            <div>
              <div className="text-xs text-muted-foreground mb-2">10 saniyelik eğilim</div>
              <div className="h-24 bg-muted/20 rounded-lg overflow-hidden relative">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={emgSensor.trendData}>
                    <ReferenceLine y={emgSensor.baseline} stroke="var(--success)" strokeDasharray="3 3" opacity={0.5} />
                    <Line
                      type="monotone"
                      dataKey="v"
                      stroke={getTrendConfig(emgSensor.trend).lineColor}
                      strokeWidth={3}
                      dot={false}
                    />
                  </LineChart>
                </ResponsiveContainer>
                <div className="absolute bottom-1 left-2 text-[10px] text-muted-foreground">
                  Taban çizgisi: {emgSensor.baseline}{emgSensor.unit}
                </div>
              </div>
            </div>

            {/* Clinical Interpretation */}
            <div className={`p-4 rounded-xl border-2 ${getTrendConfig(emgSensor.trend).borderColor} ${getTrendConfig(emgSensor.trend).bgColor}`}>
              <div className="flex items-start gap-2">
                <Info className={`w-4 h-4 ${getTrendConfig(emgSensor.trend).color} flex-shrink-0 mt-0.5`} />
                <div className="flex-1 min-w-0">
                  <h4 className={`text-sm font-semibold ${getTrendConfig(emgSensor.trend).color} mb-2`}>
                    {emgSensor.interpretation}
                  </h4>
                  <p className="text-xs text-foreground/80 leading-relaxed">
                    {emgSensor.details}
                  </p>
                </div>
              </div>
            </div>

            {/* Comparison to Baseline */}
            <div className="flex items-center justify-between text-sm">
              <span className="text-muted-foreground">Taban çizgisi aralığı</span>
              <span className="font-medium text-foreground whitespace-nowrap">{emgSensor.baseline}{emgSensor.unit}</span>
            </div>
          </div>
        </motion.div>

        {/* Motion/Gyroscope Sensor */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1 }}
          className="bg-card rounded-2xl border border-border overflow-hidden"
        >
          <div className="bg-gradient-to-r from-[#4a7c9e]/5 to-[#6bb6a0]/5 px-6 py-4 border-b border-border">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-4">
                <div className="w-12 h-12 rounded-xl bg-[#9b89c9]/10 flex items-center justify-center flex-shrink-0">
                  <RotateCw className="w-6 h-6 text-[#9b89c9]" />
                </div>
                <div className="flex-1 min-w-0">
                  <h3 className="font-semibold text-foreground">Hareket Desenleri</h3>
                  <p className="text-xs text-muted-foreground">Hareket sensörü / Jiroskop</p>
                </div>
              </div>
            </div>
          </div>

          <div className="p-6 space-y-4">
            {/* Status Label */}
            <div className="flex items-center justify-between gap-4">
              <div className="flex items-center gap-2 flex-1 min-w-0">
                <motionSensor.trendIcon className={`w-5 h-5 ${getTrendConfig(motionSensor.trend).color} flex-shrink-0`} />
                <div className="min-w-0">
                  <div className="text-xs text-muted-foreground">Durum</div>
                  <div className={`text-sm font-semibold ${getTrendConfig(motionSensor.trend).color}`}>
                    {motionSensor.trendLabel}
                  </div>
                </div>
              </div>
              <div className="text-right flex-shrink-0">
                <div className="text-2xl font-bold text-foreground">{motionSensor.current}</div>
                <div className="text-xs text-muted-foreground">Yoğunluk</div>
              </div>
            </div>

            {/* Simplified Trend */}
            <div>
              <div className="text-xs text-muted-foreground mb-2">10 saniyelik desen</div>
              <div className="h-24 bg-muted/20 rounded-lg overflow-hidden relative">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={motionSensor.trendData}>
                    <Line
                      type="monotone"
                      dataKey="v"
                      stroke={getTrendConfig(motionSensor.trend).lineColor}
                      strokeWidth={3}
                      dot={false}
                    />
                  </LineChart>
                </ResponsiveContainer>
                <div className="absolute bottom-1 left-2 text-[10px] text-muted-foreground">
                  Desen: {motionSensor.pattern}
                </div>
              </div>
            </div>

            {/* Clinical Interpretation */}
            <div className={`p-4 rounded-xl border-2 ${getTrendConfig(motionSensor.trend).borderColor} ${getTrendConfig(motionSensor.trend).bgColor}`}>
              <div className="flex items-start gap-2">
                <Info className={`w-4 h-4 ${getTrendConfig(motionSensor.trend).color} flex-shrink-0 mt-0.5`} />
                <div className="flex-1 min-w-0">
                  <h4 className={`text-sm font-semibold ${getTrendConfig(motionSensor.trend).color} mb-2`}>
                    {motionSensor.interpretation}
                  </h4>
                  <p className="text-xs text-foreground/80 leading-relaxed">
                    {motionSensor.details}
                  </p>
                </div>
              </div>
            </div>

            {/* Pattern Details */}
            <div className="grid grid-cols-2 gap-4">
              <div className="bg-muted/30 rounded-lg p-4">
                <div className="text-xs text-muted-foreground mb-1">Frekans</div>
                <div className="text-sm font-medium text-foreground">2-3 döngü/dk</div>
              </div>
              <div className="bg-muted/30 rounded-lg p-4">
                <div className="text-xs text-muted-foreground mb-1">Genlik</div>
                <div className="text-sm font-medium text-foreground">Orta</div>
              </div>
            </div>
          </div>
        </motion.div>

        {/* Heart Rate Sensor */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2 }}
          className="bg-card rounded-2xl border border-border overflow-hidden"
        >
          <div className="bg-gradient-to-r from-[#4a7c9e]/5 to-[#6bb6a0]/5 px-6 py-4 border-b border-border">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-4">
                <div className="w-12 h-12 rounded-xl bg-[#f2a154]/10 flex items-center justify-center flex-shrink-0">
                  <Heart className="w-6 h-6 text-[#f2a154]" />
                </div>
                <div className="flex-1 min-w-0">
                  <h3 className="font-semibold text-foreground">Kalp Hızı</h3>
                  <p className="text-xs text-muted-foreground">Kardiyovasküler izleme</p>
                </div>
              </div>
            </div>
          </div>

          <div className="p-6 space-y-4">
            {/* Status Label */}
            <div className="flex items-center justify-between gap-4">
              <div className="flex items-center gap-2 flex-1 min-w-0">
                <heartRateSensor.trendIcon className={`w-5 h-5 ${getTrendConfig(heartRateSensor.trend).color} flex-shrink-0`} />
                <div className="min-w-0">
                  <div className="text-xs text-muted-foreground">Durum</div>
                  <div className={`text-sm font-semibold ${getTrendConfig(heartRateSensor.trend).color}`}>
                    {heartRateSensor.trendLabel}
                  </div>
                </div>
              </div>
              <div className="text-right flex-shrink-0">
                <div className="text-2xl font-bold text-foreground">{heartRateSensor.current}</div>
                <div className="text-xs text-muted-foreground">{heartRateSensor.unit}</div>
              </div>
            </div>

            {/* Simplified Trend */}
            <div>
              <div className="text-xs text-muted-foreground mb-2">10 saniyelik eğilim</div>
              <div className="h-24 bg-muted/20 rounded-lg overflow-hidden relative">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={heartRateSensor.trendData}>
                    <ReferenceLine y={heartRateSensor.baseline} stroke="var(--success)" strokeDasharray="3 3" opacity={0.5} />
                    <Line
                      type="monotone"
                      dataKey="v"
                      stroke={getTrendConfig(heartRateSensor.trend).lineColor}
                      strokeWidth={3}
                      dot={false}
                    />
                  </LineChart>
                </ResponsiveContainer>
                <div className="absolute bottom-1 left-2 text-[10px] text-muted-foreground">
                  Taban çizgisi: {heartRateSensor.baseline}{heartRateSensor.unit}
                </div>
              </div>
            </div>

            {/* Clinical Interpretation */}
            <div className={`p-4 rounded-xl border-2 ${getTrendConfig(heartRateSensor.trend).borderColor} ${getTrendConfig(heartRateSensor.trend).bgColor}`}>
              <div className="flex items-start gap-2">
                <Info className={`w-4 h-4 ${getTrendConfig(heartRateSensor.trend).color} flex-shrink-0 mt-0.5`} />
                <div className="flex-1 min-w-0">
                  <h4 className={`text-sm font-semibold ${getTrendConfig(heartRateSensor.trend).color} mb-2`}>
                    {heartRateSensor.interpretation}
                  </h4>
                  <p className="text-xs text-foreground/80 leading-relaxed">
                    {heartRateSensor.details}
                  </p>
                </div>
              </div>
            </div>

            {/* Comparison to Baseline */}
            <div className="flex items-center justify-between text-sm">
              <span className="text-muted-foreground">Dinlenme aralığınız</span>
              <span className="font-medium text-foreground whitespace-nowrap">{heartRateSensor.baseline}-{heartRateSensor.baseline + 10}{heartRateSensor.unit}</span>
            </div>
          </div>
        </motion.div>

        {/* Overall Summary */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3 }}
          className="bg-gradient-to-br from-[#4a7c9e]/10 to-[#6bb6a0]/10 border-2 border-[#4a7c9e]/30 rounded-2xl p-6"
        >
          <div className="flex items-start gap-4">
            <div className="w-12 h-12 rounded-xl bg-[#4a7c9e]/20 flex items-center justify-center flex-shrink-0">
              <CheckCircle className="w-6 h-6 text-[#4a7c9e]" />
            </div>
            <div className="flex-1 min-w-0">
              <h3 className="font-semibold text-foreground mb-2">Genel Özet</h3>
              <p className="text-sm text-foreground/80 leading-relaxed">
                Kas aktiviteniz hafif yüksek, bu günlük aktiviteler sırasında yaygındır. Hareket desenleri bir miktar tekrar gösteriyor, bu kendi kendini sakinleştirme davranışı olabilir. Kalp hızı sabit ve sağlıklı kalıyor. Sistem endişe verici değişiklikler için izlemeye devam ediyor.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Educational Note */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
          className="bg-info/10 border border-info/20 rounded-2xl p-6"
        >
          <div className="flex items-start gap-4">
            <Info className="w-5 h-5 text-info flex-shrink-0 mt-0.5" />
            <div className="flex-1 min-w-0">
              <h4 className="font-semibold text-foreground text-sm mb-2">Sensörlerinizi Anlama</h4>
              <p className="text-xs text-foreground/80 leading-relaxed">
                Bu sensörler vücudunuzun sinyallerini sürekli izler. Sistem, sadece ham sayılar değil, anlamlı değişiklikleri tespit etmek için mevcut okumaları kişisel taban çizginizle karşılaştırır. Tüm yorumlar size özeldir.
              </p>
            </div>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
