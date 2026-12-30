import { useState } from 'react';
import { motion } from 'motion/react';
import { Clock, Brain, CheckCircle, AlertCircle, Info, Heart, Activity, TrendingUp, Star, Zap } from 'lucide-react';

interface BaselineCollectionScreenTRProps {
  onComplete?: () => void;
}

export function BaselineCollectionScreenTR({ onComplete }: BaselineCollectionScreenTRProps) {
  // Baseline collection state
  const [currentDay] = useState(2);
  const totalDays = 3;
  const progressPercentage = Math.round((currentDay / totalDays) * 100);
  const hoursRemaining = (totalDays - currentDay) * 24 + 18; // Remaining hours
  const daysRemaining = totalDays - currentDay;

  // Today's data collection
  const todayStatus = {
    hoursWorn: 6.2,
    targetHours: 6,
    quality: 'good', // 'excellent' | 'good' | 'fair' | 'insufficient'
    dataPoints: 2847,
    status: 'sufficient', // 'sufficient' | 'insufficient' | 'nearly_complete' | 'complete'
  };

  // Overall baseline status
  const baselineStatus = 'in_progress'; // 'in_progress' | 'nearly_complete' | 'complete'

  // Daily history
  const dailyHistory = [
    { day: 1, hoursWorn: 8.5, quality: 'excellent', dataPoints: 3892, status: 'complete' },
    { day: 2, hoursWorn: 6.2, quality: 'good', dataPoints: 2847, status: 'in_progress' },
    { day: 3, hoursWorn: 0, quality: null, dataPoints: 0, status: 'pending' },
  ];

  // Quality configuration
  const qualityConfig = {
    excellent: {
      color: 'text-success',
      bgColor: 'bg-success/10',
      borderColor: 'border-success/30',
      label: 'Mükemmel',
      icon: Star,
    },
    good: {
      color: 'text-[#6bb6a0]',
      bgColor: 'bg-[#6bb6a0]/10',
      borderColor: 'border-[#6bb6a0]/30',
      label: 'İyi',
      icon: CheckCircle,
    },
    fair: {
      color: 'text-warning',
      bgColor: 'bg-warning/10',
      borderColor: 'border-warning/30',
      label: 'Orta',
      icon: AlertCircle,
    },
    insufficient: {
      color: 'text-muted-foreground',
      bgColor: 'bg-muted/10',
      borderColor: 'border-muted',
      label: 'Yetersiz',
      icon: AlertCircle,
    },
  };

  // Status messages
  const getStatusMessage = () => {
    if (baselineStatus === 'complete') {
      return {
        title: 'Taban Çizgisi Tamamlandı!',
        message: 'Kişiselleştirilmiş sisteminiz hazır. Artık benzersiz desenlerinizi anlıyoruz ve özel destek sağlayabiliriz.',
        color: 'from-success/10 to-[#6bb6a0]/10',
        borderColor: 'border-success/30',
        icon: CheckCircle,
        iconColor: 'text-success',
      };
    }
    if (baselineStatus === 'nearly_complete') {
      return {
        title: 'Neredeyse Bitti!',
        message: 'Sadece birkaç saat daha ve taban çizginiz tamamlanacak. Normal aktiviteleriniz sırasında cihazınızı takmaya devam edin.',
        color: 'from-[#6bb6a0]/10 to-[#9b89c9]/10',
        borderColor: 'border-[#6bb6a0]/30',
        icon: Zap,
        iconColor: 'text-[#6bb6a0]',
      };
    }
    if (todayStatus.status === 'sufficient') {
      return {
        title: 'Bugün Harika İlerleme!',
        message: 'Bugün için yeterli veri topladınız. Sistem desenlerinizi öğreniyor.',
        color: 'from-[#6bb6a0]/10 to-[#4a7c9e]/10',
        borderColor: 'border-[#6bb6a0]/30',
        icon: CheckCircle,
        iconColor: 'text-[#6bb6a0]',
      };
    }
    return {
      title: 'Devam Edin',
      message: `Bugünkü hedefe ulaşmak için cihazınızı ${(todayStatus.targetHours - todayStatus.hoursWorn).toFixed(1)} saat daha takın.`,
      color: 'from-[#4a7c9e]/10 to-[#6bb6a0]/10',
      borderColor: 'border-[#4a7c9e]/30',
      icon: Activity,
      iconColor: 'text-[#4a7c9e]',
    };
  };

  const statusMessage = getStatusMessage();
  const currentQuality = qualityConfig[todayStatus.quality as keyof typeof qualityConfig];

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <h1 className="text-2xl font-bold mb-1">Taban Çizgisi Toplama</h1>
        <p className="text-white/80 text-sm">Sisteminizi kişiselleştirme</p>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* Main Explanation */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="bg-gradient-to-br from-[#9b89c9]/10 to-[#4a7c9e]/10 border-2 border-[#9b89c9]/30 rounded-2xl p-6"
        >
          <div className="flex items-start gap-4">
            <div className="w-12 h-12 rounded-xl bg-[#9b89c9]/20 flex items-center justify-center flex-shrink-0">
              <Brain className="w-6 h-6 text-[#9b89c9]" />
            </div>
            <div className="flex-1 min-w-0">
              <h2 className="font-bold text-foreground mb-2">Desenlerinizi Öğrenme</h2>
              <p className="text-sm text-foreground/90 leading-relaxed">
                Sistem normal duyusal ve hareket desenlerinizi öğreniyor. Bu, desteğe ihtiyaç duyabileceğiniz zamanları tespit edebilmemiz için kişiselleştirilmiş bir taban çizgisi oluşturur.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Overall Progress */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1 }}
          className="bg-card rounded-2xl border border-border p-6"
        >
          <div className="flex items-center justify-between mb-4">
            <div className="flex-1 min-w-0">
              <h3 className="font-semibold text-foreground">Genel İlerleme</h3>
              <p className="text-sm text-muted-foreground">{totalDays} günün {currentDay}. günü</p>
            </div>
            <div className="text-right flex-shrink-0">
              <div className="text-3xl font-bold text-[#4a7c9e]">{progressPercentage}%</div>
              <div className="text-xs text-muted-foreground">Tamamlandı</div>
            </div>
          </div>

          {/* Progress Bar */}
          <div className="mb-4">
            <div className="h-3 bg-muted rounded-full overflow-hidden">
              <motion.div
                initial={{ width: 0 }}
                animate={{ width: `${progressPercentage}%` }}
                transition={{ duration: 1, ease: 'easeOut' }}
                className="h-full bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] rounded-full"
              />
            </div>
          </div>

          {/* Remaining Time */}
          <div className="flex items-center justify-between text-sm">
            <div className="flex items-center gap-2">
              <Clock className="w-4 h-4 text-muted-foreground flex-shrink-0" />
              <span className="text-muted-foreground">Kalan süre</span>
            </div>
            <span className="font-medium text-foreground whitespace-nowrap">
              {daysRemaining > 0 ? `${daysRemaining} gün ` : ''}
              {hoursRemaining % 24} saat
            </span>
          </div>
        </motion.div>

        {/* Status Feedback */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2 }}
          className={`bg-gradient-to-br ${statusMessage.color} border-2 ${statusMessage.borderColor} rounded-2xl p-6`}
        >
          <div className="flex items-start gap-4">
            <div className={`w-12 h-12 rounded-xl ${statusMessage.color.split(' ')[0].replace('/10', '/20')} flex items-center justify-center flex-shrink-0`}>
              <statusMessage.icon className={`w-6 h-6 ${statusMessage.iconColor}`} />
            </div>
            <div className="flex-1 min-w-0">
              <h3 className="font-semibold text-foreground mb-2">{statusMessage.title}</h3>
              <p className="text-sm text-foreground/80 leading-relaxed">{statusMessage.message}</p>
            </div>
          </div>
        </motion.div>

        {/* Today's Collection */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3 }}
          className="bg-card rounded-2xl border border-border overflow-hidden"
        >
          <div className="bg-gradient-to-r from-[#4a7c9e]/5 to-[#6bb6a0]/5 px-6 py-4 border-b border-border">
            <h3 className="font-semibold text-foreground">Bugünkü Veri Toplama</h3>
          </div>

          <div className="p-6 space-y-4">
            {/* Wearable Usage Duration */}
            <div>
              <div className="flex items-center justify-between mb-2">
                <span className="text-sm text-muted-foreground">Giyilebilir Kullanımı</span>
                <span className="text-sm font-semibold text-foreground whitespace-nowrap">
                  {todayStatus.hoursWorn.toFixed(1)} / {todayStatus.targetHours} saat
                </span>
              </div>
              <div className="h-2.5 bg-muted rounded-full overflow-hidden">
                <motion.div
                  initial={{ width: 0 }}
                  animate={{ width: `${Math.min((todayStatus.hoursWorn / todayStatus.targetHours) * 100, 100)}%` }}
                  transition={{ duration: 1, delay: 0.5 }}
                  className={`h-full rounded-full ${
                    todayStatus.hoursWorn >= todayStatus.targetHours
                      ? 'bg-success'
                      : todayStatus.hoursWorn >= todayStatus.targetHours * 0.7
                      ? 'bg-[#6bb6a0]'
                      : 'bg-[#4a7c9e]'
                  }`}
                />
              </div>
            </div>

            {/* Data Quality Indicator */}
            <div className="flex items-center justify-between p-4 bg-muted/30 rounded-lg">
              <div className="flex items-center gap-2">
                <currentQuality.icon className={`w-5 h-5 ${currentQuality.color} flex-shrink-0`} />
                <span className="text-sm font-medium text-foreground">Veri Kalitesi</span>
              </div>
              <div className={`px-3 py-1 rounded-full ${currentQuality.bgColor} ${currentQuality.color} text-sm font-medium whitespace-nowrap`}>
                {currentQuality.label}
              </div>
            </div>

            {/* Data Points Collected */}
            <div className="flex items-center justify-between">
              <span className="text-sm text-muted-foreground">Toplanan Veri Noktaları</span>
              <span className="text-sm font-semibold text-foreground whitespace-nowrap">{todayStatus.dataPoints.toLocaleString()}</span>
            </div>

            {/* Sensor Status */}
            <div className="pt-4 border-t border-border">
              <div className="text-xs font-semibold text-muted-foreground mb-2">Aktif Sensörler</div>
              <div className="grid grid-cols-3 gap-4">
                <div className="flex items-center gap-2">
                  <div className="w-2 h-2 rounded-full bg-success flex-shrink-0" />
                  <span className="text-xs text-foreground">EMG</span>
                </div>
                <div className="flex items-center gap-2">
                  <div className="w-2 h-2 rounded-full bg-success flex-shrink-0" />
                  <span className="text-xs text-foreground">Kalp</span>
                </div>
                <div className="flex items-center gap-2">
                  <div className="w-2 h-2 rounded-full bg-success flex-shrink-0" />
                  <span className="text-xs text-foreground">Hareket</span>
                </div>
              </div>
            </div>
          </div>
        </motion.div>

        {/* Daily Collection Status */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
        >
          <h3 className="font-semibold text-foreground mb-4">Günlük Toplama Durumu</h3>
          <div className="space-y-4">
            {dailyHistory.map((day, idx) => {
              const isComplete = day.status === 'complete';
              const isInProgress = day.status === 'in_progress';
              const isPending = day.status === 'pending';
              const quality = day.quality ? qualityConfig[day.quality as keyof typeof qualityConfig] : null;

              return (
                <motion.div
                  key={day.day}
                  initial={{ opacity: 0, x: -20 }}
                  animate={{ opacity: 1, x: 0 }}
                  transition={{ delay: 0.5 + idx * 0.1 }}
                  className={`bg-card rounded-xl border p-4 ${
                    isInProgress ? 'border-primary shadow-md' : 'border-border'
                  }`}
                >
                  <div className="flex items-center justify-between gap-4">
                    <div className="flex items-center gap-4 flex-1 min-w-0">
                      <div className={`w-12 h-12 rounded-xl flex items-center justify-center flex-shrink-0 ${
                        isComplete ? 'bg-success/10 text-success' :
                        isInProgress ? 'bg-[#4a7c9e]/10 text-[#4a7c9e]' :
                        'bg-muted text-muted-foreground'
                      }`}>
                        {isComplete ? (
                          <CheckCircle className="w-6 h-6" />
                        ) : (
                          <span className="text-sm font-bold">{day.day}. Gün</span>
                        )}
                      </div>
                      <div className="flex-1 min-w-0">
                        <h4 className="text-sm font-medium text-foreground">
                          {isComplete && 'Tamamlandı'}
                          {isInProgress && 'Devam Ediyor'}
                          {isPending && 'Bekliyor'}
                        </h4>
                        <p className="text-xs text-muted-foreground">
                          {day.hoursWorn > 0 ? `${day.hoursWorn.toFixed(1)} saat takıldı` : 'Başlamadı'}
                        </p>
                      </div>
                    </div>

                    {quality && (
                      <div className={`px-3 py-1 rounded-full ${quality.bgColor} ${quality.color} text-xs font-medium whitespace-nowrap flex-shrink-0`}>
                        {quality.label}
                      </div>
                    )}
                  </div>
                </motion.div>
              );
            })}
          </div>
        </motion.div>

        {/* Helpful Tips */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.7 }}
          className="flex items-start gap-4 p-6 bg-info/10 border border-info/20 rounded-xl"
        >
          <Info className="w-5 h-5 text-info flex-shrink-0 mt-0.5" />
          <div className="flex-1 min-w-0">
            <h4 className="font-semibold text-foreground text-sm mb-2">En İyi Sonuçlar için İpuçları</h4>
            <ul className="text-xs text-foreground/80 leading-relaxed space-y-1">
              <li>• Tipik günlük aktiviteler sırasında takın</li>
              <li>• Günde en az 6 saat kullanmayı hedefleyin</li>
              <li>• Uyanık saatlerde takılı tutun</li>
              <li>• Rutininiz ne kadar tutarlıysa o kadar iyi</li>
            </ul>
          </div>
        </motion.div>

        {/* Reassurance */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.8 }}
          className="bg-gradient-to-br from-[#6bb6a0]/10 to-[#9b89c9]/10 rounded-2xl p-6 border border-[#6bb6a0]/20 text-center"
        >
          <p className="text-sm text-foreground/80 leading-relaxed">
            Harika gidiyorsunuz! Her saat, benzersiz desenlerinizi daha iyi anlamamıza ve daha kişiselleştirilmiş destek sağlamamıza yardımcı oluyor.
          </p>
        </motion.div>

        {/* Continue Button (only during initial setup) */}
        {onComplete && (
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.9 }}
          >
            <button
              onClick={onComplete}
              className="w-full py-4 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-xl shadow-lg font-medium"
            >
              Uygulamaya Devam Et
            </button>
            <p className="text-xs text-muted-foreground text-center mt-4">
              Taban çizgisi toplama arka planda devam ediyor
            </p>
          </motion.div>
        )}
      </div>
    </div>
  );
}
