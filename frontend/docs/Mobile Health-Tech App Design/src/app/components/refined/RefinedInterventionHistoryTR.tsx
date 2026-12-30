import { Brain, Zap, TrendingDown, TrendingUp, Minus, CheckCircle, AlertCircle, XCircle, Clock, Activity, Heart } from 'lucide-react';
import { useState } from 'react';
import { motion } from 'motion/react';

interface RefinedInterventionHistoryTRProps {
  onEventClick: (eventId: string) => void;
}

interface InterventionCycle {
  id: string;
  timestamp: string;
  date: string;
  timeAgo: string;
  detection: {
    issue: string;
    metrics: string;
    severity: 'mild' | 'moderate' | 'significant';
  };
  interpretation: {
    pattern: string;
    reasoning: string;
  };
  intervention: {
    type: string;
    modality: string[];
    duration: string;
    intensity: 'Hafif' | 'Orta' | 'Güçlü';
  };
  outcome: {
    status: 'improved' | 'partial_recovery' | 'no_change';
    label: string;
    recoveryTime: string;
    effectiveness: number;
    details: string;
  };
}

export function RefinedInterventionHistoryTR({ onEventClick }: RefinedInterventionHistoryTRProps) {
  const [timeFilter, setTimeFilter] = useState<'today' | 'week' | 'month'>('week');

  const cycles: InterventionCycle[] = [
    {
      id: '1',
      timestamp: '14:32',
      date: 'Bugün',
      timeAgo: '3 saat önce',
      detection: {
        issue: 'Yüksek EMG + Hızlanan Kalp Hızı',
        metrics: 'EMG: 54µV (taban çizgisinden +%93) • Kalp: 82vuru/dk (taban çizgisinden +%21)',
        severity: 'moderate',
      },
      interpretation: {
        pattern: 'Duyusal Aşırı Yüklenme İmzası',
        reasoning: 'Desen, hızlı EMG yükselmesi ve sempatik aktivasyon ile belgelenmiş duyusal aşırı yüklenme tepkisiyle eşleşiyor',
      },
      intervention: {
        type: 'Derin Basınç + Ritmik Titreşim',
        modality: ['Derin Basınç', 'Ritmik Titreşim'],
        duration: '3 dakika',
        intensity: 'Orta',
      },
      outcome: {
        status: 'improved',
        label: 'Taban Çizgisine Başarılı Dönüş',
        recoveryTime: '7,2 dakika',
        effectiveness: 89,
        details: 'Tam düzenleme sağlandı. EMG 30µV\'ye döndü, kalp hızı 69vuru/dk\'da stabilize oldu.',
      },
    },
    {
      id: '2',
      timestamp: '11:18',
      date: 'Bugün',
      timeAgo: '6 saat önce',
      detection: {
        issue: 'Tekrarlayan Hareket Artışı + Yüksek Kas Gerginliği',
        metrics: 'EMG: 42µV (taban çizgisinden +%50) • Hareket: Yüksek frekanslı desenler',
        severity: 'mild',
      },
      interpretation: {
        pattern: 'Erken Düzensizlik Deseni',
        reasoning: 'Hareket desenleri sürekli EMG yükselmesiyle tekrarlanıyor, kendi kendini düzenleme girişimiyle tutarlı',
      },
      intervention: {
        type: 'Hafif Titreşim',
        modality: ['Hafif Titreşim'],
        duration: '2 dakika',
        intensity: 'Hafif',
      },
      outcome: {
        status: 'improved',
        label: 'Tırmanma Önlendi',
        recoveryTime: '4,8 dakika',
        effectiveness: 92,
        details: 'Müdahale tırmanmayı durdurdu. Hareket desenleri normalleşti, EMG taban çizgisine düştü.',
      },
    },
    {
      id: '3',
      timestamp: '16:45',
      date: 'Dün',
      timeAgo: '1 gün önce',
      detection: {
        issue: 'Sürekli EMG Yükselmesi + Hızlı Kalp Hızı Artışı',
        metrics: 'EMG: 62µV (taban çizgisinden +%121) • Kalp: 88vuru/dk (taban çizgisinden +%29)',
        severity: 'significant',
      },
      interpretation: {
        pattern: 'Akut Stres Tepkisi',
        reasoning: 'İşaretçiler, birden fazla sensörde kişisel taban çizgisinden önemli sapma ile akut stres tepkisi gösteriyor',
      },
      intervention: {
        type: 'Derin Basınç',
        modality: ['Derin Basınç'],
        duration: '4 dakika',
        intensity: 'Güçlü',
      },
      outcome: {
        status: 'partial_recovery',
        label: 'Kısmi İyileşme',
        recoveryTime: '9,5 dakika',
        effectiveness: 72,
        details: 'Kısmi iyileşme. EMG 38µV\'ye düştü ancak taban çizgisine dönmedi. Kullanıcı ek destek talep etti.',
      },
    },
    {
      id: '4',
      timestamp: '09:22',
      date: 'Dün',
      timeAgo: '1 gün önce',
      detection: {
        issue: 'Kademeli EMG Artışı + Hareket Deseni Değişikliği',
        metrics: 'EMG: 38µV (taban çizgisinden +%36) • Hareket: Huzursuz desenler tespit edildi',
        severity: 'mild',
      },
      interpretation: {
        pattern: 'Çevresel Tetikleyici Tepkisi',
        reasoning: 'Kademeli fizyolojik tepki, iç durumdan ziyade dış çevresel tetikleyici önerir',
      },
      intervention: {
        type: 'Ritmik Titreşim + Nefes Sinyali',
        modality: ['Ritmik Titreşim', 'Nefes Sinyali'],
        duration: '2,5 dakika',
        intensity: 'Hafif',
      },
      outcome: {
        status: 'improved',
        label: 'Hızlı İyileşme',
        recoveryTime: '3,1 dakika',
        effectiveness: 94,
        details: 'Taban çizgisine hızlı dönüş. Kullanıcı müdahalenin ilk dakikasında kendini daha sakin hissettiğini bildirdi.',
      },
    },
  ];

  // Statistics
  const stats = {
    total: cycles.length,
    successful: cycles.filter(c => c.outcome.status === 'improved').length,
    partial: cycles.filter(c => c.outcome.status === 'partial_recovery').length,
    avgEffectiveness: Math.round(cycles.reduce((sum, c) => sum + c.outcome.effectiveness, 0) / cycles.length),
  };

  const getSeverityConfig = (severity: string) => {
    switch (severity) {
      case 'mild':
        return {
          color: 'text-warning',
          bgColor: 'bg-warning/10',
          borderColor: 'border-warning/30',
          label: 'Hafif',
        };
      case 'moderate':
        return {
          color: 'text-[#f2a154]',
          bgColor: 'bg-[#f2a154]/10',
          borderColor: 'border-[#f2a154]/30',
          label: 'Orta',
        };
      case 'significant':
        return {
          color: 'text-destructive',
          bgColor: 'bg-destructive/10',
          borderColor: 'border-destructive/30',
          label: 'Önemli',
        };
      default:
        return {
          color: 'text-muted-foreground',
          bgColor: 'bg-muted',
          borderColor: 'border-muted',
          label: 'Bilinmiyor',
        };
    }
  };

  const getOutcomeConfig = (status: string) => {
    switch (status) {
      case 'improved':
        return {
          color: 'text-success',
          bgColor: 'bg-success/10',
          borderColor: 'border-success/30',
          icon: CheckCircle,
        };
      case 'partial_recovery':
        return {
          color: 'text-warning',
          bgColor: 'bg-warning/10',
          borderColor: 'border-warning/30',
          icon: Minus,
        };
      case 'no_change':
        return {
          color: 'text-muted-foreground',
          bgColor: 'bg-muted/10',
          borderColor: 'border-muted',
          icon: XCircle,
        };
      default:
        return {
          color: 'text-muted-foreground',
          bgColor: 'bg-muted',
          borderColor: 'border-muted',
          icon: AlertCircle,
        };
    }
  };

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-8">
        <h1 className="text-2xl font-bold mb-2">Müdahale Geçmişi</h1>
        <p className="text-white/80 text-sm">Tam kapalı döngü düzenleme çevrimleri</p>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* System Performance Summary */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="bg-card rounded-2xl border border-border p-6"
        >
          <h3 className="font-semibold text-foreground mb-5">Sistem Performansı</h3>
          <div className="grid grid-cols-3 gap-4">
            <div className="bg-success/10 rounded-xl p-4 border border-success/30 text-center">
              <div className="text-2xl font-bold text-success mb-2">{stats.successful}</div>
              <div className="text-xs text-muted-foreground leading-tight">Başarılı</div>
            </div>
            <div className="bg-warning/10 rounded-xl p-4 border border-warning/30 text-center">
              <div className="text-2xl font-bold text-warning mb-2">{stats.partial}</div>
              <div className="text-xs text-muted-foreground leading-tight">Kısmi</div>
            </div>
            <div className="bg-[#4a7c9e]/10 rounded-xl p-4 border border-[#4a7c9e]/30 text-center">
              <div className="text-2xl font-bold text-[#4a7c9e] mb-2">{stats.avgEffectiveness}%</div>
              <div className="text-xs text-muted-foreground leading-tight">Ort. Başarı</div>
            </div>
          </div>
        </motion.div>

        {/* Time Filter */}
        <div className="flex gap-3">
          {(['today', 'week', 'month'] as const).map((filter) => (
            <button
              key={filter}
              onClick={() => setTimeFilter(filter)}
              className={`flex-1 px-4 py-2.5 rounded-xl text-sm font-medium transition-colors ${
                timeFilter === filter
                  ? 'bg-primary text-primary-foreground'
                  : 'bg-muted text-muted-foreground hover:bg-muted/80'
              }`}
            >
              {filter === 'today' ? 'Bugün' : filter === 'week' ? 'Bu Hafta' : 'Bu Ay'}
            </button>
          ))}
        </div>

        {/* Intervention Cycles */}
        <div className="space-y-6">
          {cycles.map((cycle, idx) => {
            const severityConfig = getSeverityConfig(cycle.detection.severity);
            const outcomeConfig = getOutcomeConfig(cycle.outcome.status);

            return (
              <motion.div
                key={cycle.id}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: idx * 0.1 }}
                className="bg-card rounded-2xl border-2 border-border overflow-hidden hover:border-primary/50 transition-colors"
              >
                {/* Card Header */}
                <div className="bg-gradient-to-r from-[#4a7c9e]/5 to-[#6bb6a0]/5 px-6 py-4 border-b border-border">
                  <div className="flex items-center justify-between gap-4">
                    <div className="min-w-0">
                      <div className="text-xs text-muted-foreground mb-1">{cycle.date} • {cycle.timeAgo}</div>
                      <div className="font-semibold text-foreground">{cycle.timestamp}</div>
                    </div>
                    <div className={`px-3 py-1.5 rounded-full ${severityConfig.bgColor} ${severityConfig.color} text-xs font-medium whitespace-nowrap flex-shrink-0`}>
                      {severityConfig.label}
                    </div>
                  </div>
                </div>

                <div className="p-6 space-y-6">
                  {/* 1. DETECTION (CAUSE) */}
                  <div>
                    <div className="flex items-start gap-3 mb-3">
                      <div className={`w-10 h-10 rounded-lg ${severityConfig.bgColor} flex items-center justify-center flex-shrink-0`}>
                        <AlertCircle className={`w-5 h-5 ${severityConfig.color}`} />
                      </div>
                      <div className="flex-1 min-w-0">
                        <div className="text-xs font-semibold text-muted-foreground mb-1.5">TESPİT EDİLEN SORUN</div>
                        <h4 className="text-sm font-semibold text-foreground leading-snug">{cycle.detection.issue}</h4>
                      </div>
                    </div>
                    <div className="ml-[52px] text-xs text-muted-foreground leading-relaxed">{cycle.detection.metrics}</div>
                  </div>

                  <div className="ml-5 border-l-2 border-dashed border-border pl-7 py-2 relative">
                    <div className="w-3 h-3 rounded-full bg-[#4a7c9e] absolute -left-[0.4375rem] top-1" />
                  </div>

                  {/* 2. SYSTEM INTERPRETATION */}
                  <div>
                    <div className="flex items-start gap-3 mb-3">
                      <div className="w-10 h-10 rounded-lg bg-[#4a7c9e]/10 flex items-center justify-center flex-shrink-0">
                        <Brain className="w-5 h-5 text-[#4a7c9e]" />
                      </div>
                      <div className="flex-1 min-w-0">
                        <div className="text-xs font-semibold text-muted-foreground mb-1.5">SİSTEM YORUMU</div>
                        <h4 className="text-sm font-semibold text-[#4a7c9e] leading-snug">{cycle.interpretation.pattern}</h4>
                      </div>
                    </div>
                    <div className="ml-[52px] text-xs text-foreground/80 leading-relaxed">
                      {cycle.interpretation.reasoning}
                    </div>
                  </div>

                  <div className="ml-5 border-l-2 border-dashed border-border pl-7 py-2 relative">
                    <div className="w-3 h-3 rounded-full bg-[#9b89c9] absolute -left-[0.4375rem] top-1" />
                  </div>

                  {/* 3. INTERVENTION (ACTION) */}
                  <div>
                    <div className="flex items-start gap-3 mb-3">
                      <div className="w-10 h-10 rounded-lg bg-[#9b89c9]/10 flex items-center justify-center flex-shrink-0">
                        <Zap className="w-5 h-5 text-[#9b89c9]" />
                      </div>
                      <div className="flex-1 min-w-0">
                        <div className="text-xs font-semibold text-muted-foreground mb-1.5">UYGULANAN MÜDAHALE</div>
                        <h4 className="text-sm font-semibold text-foreground leading-snug">{cycle.intervention.type}</h4>
                      </div>
                    </div>
                    <div className="ml-[52px] space-y-3">
                      <div className="flex flex-wrap gap-2">
                        {cycle.intervention.modality.map((mod, i) => (
                          <span key={i} className="px-3 py-1 bg-[#9b89c9]/10 text-[#9b89c9] text-xs font-medium rounded-full">
                            {mod}
                          </span>
                        ))}
                      </div>
                      <div className="text-xs text-muted-foreground">
                        Süre: {cycle.intervention.duration} • Yoğunluk: {cycle.intervention.intensity}
                      </div>
                    </div>
                  </div>

                  <div className="ml-5 border-l-2 border-dashed border-border pl-7 py-2 relative">
                    <div className={`w-3 h-3 rounded-full ${outcomeConfig.color.replace('text-', 'bg-')} absolute -left-[0.4375rem] top-1`} />
                  </div>

                  {/* 4. OUTCOME (RESULT) */}
                  <div>
                    <div className="flex items-start gap-3 mb-3">
                      <div className={`w-10 h-10 rounded-lg ${outcomeConfig.bgColor} flex items-center justify-center flex-shrink-0`}>
                        <outcomeConfig.icon className={`w-5 h-5 ${outcomeConfig.color}`} />
                      </div>
                      <div className="flex-1 min-w-0">
                        <div className="text-xs font-semibold text-muted-foreground mb-1.5">SONUÇ</div>
                        <h4 className={`text-sm font-semibold ${outcomeConfig.color} leading-snug`}>{cycle.outcome.label}</h4>
                      </div>
                      <div className="text-right flex-shrink-0">
                        <div className={`text-xl font-bold ${outcomeConfig.color} leading-none mb-1`}>{cycle.outcome.effectiveness}%</div>
                        <div className="text-xs text-muted-foreground">Etkili</div>
                      </div>
                    </div>
                    <div className="ml-[52px] space-y-3">
                      <div className="flex items-center gap-2 text-xs">
                        <Clock className="w-4 h-4 text-muted-foreground flex-shrink-0" />
                        <span className="text-foreground">İyileşme süresi: <span className="font-medium">{cycle.outcome.recoveryTime}</span></span>
                      </div>
                      <div className="text-xs text-foreground/80 leading-relaxed">
                        {cycle.outcome.details}
                      </div>
                    </div>
                  </div>
                </div>

                {/* Footer */}
                <button
                  onClick={() => onEventClick(cycle.id)}
                  className="w-full py-4 border-t border-border text-sm font-medium text-primary hover:bg-muted/50 transition-colors"
                >
                  Detaylı analizi görüntüle →
                </button>
              </motion.div>
            );
          })}
        </div>

        {/* Educational Note */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5 }}
          className="bg-info/10 border border-info/20 rounded-2xl p-5"
        >
          <div className="flex items-start gap-4">
            <Brain className="w-6 h-6 text-info flex-shrink-0" />
            <div>
              <h4 className="font-semibold text-foreground text-sm mb-2">Kapalı Döngü Düzenlemeyi Anlama</h4>
              <p className="text-xs text-foreground/80 leading-relaxed">
                Her müdahale döngüsü tam hikayeyi gösterir: sistemin ne tespit ettiği, deseni nasıl yorumladığı, hangi müdahalenin uygulandığı ve ölçülebilir sonuç. Bu kapalı döngü yaklaşımı kişiselleştirilmiş, veriye dayalı destek sağlar.
              </p>
            </div>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
