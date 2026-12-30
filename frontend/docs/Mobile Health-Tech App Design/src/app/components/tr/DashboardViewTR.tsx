import { motion } from 'motion/react';
import { Activity, Wifi, WifiOff, Waves, Heart, Clock, CheckCircle } from 'lucide-react';

interface DashboardViewTRProps {
  deviceConnected: boolean;
  currentStatus: 'stable' | 'alert' | 'intervention';
  onNavigate: (screen: string) => void;
}

export function DashboardViewTR({ deviceConnected, currentStatus, onNavigate }: DashboardViewTRProps) {
  const statusConfig = {
    stable: {
      label: 'Stabil',
      color: 'from-[#6bb6a0] to-[#7fa3bc]',
      icon: CheckCircle,
      message: 'Her şey yolunda gidiyor',
    },
    alert: {
      label: 'Uyarı',
      color: 'from-[#f2a154] to-[#e8956f]',
      icon: Activity,
      message: 'Artan düzensizlik tespit edildi',
    },
    intervention: {
      label: 'Müdahale',
      color: 'from-[#9b89c9] to-[#a8c5da]',
      icon: Waves,
      message: 'Aktif destek sağlanıyor',
    },
  };

  const status = statusConfig[currentStatus];
  const StatusIcon = status.icon;

  return (
    <div className="min-h-screen bg-background">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-8">
        <h1 className="text-2xl font-bold mb-1">Ana Sayfa</h1>
        <p className="text-white/80 text-sm">Hoş geldiniz</p>
      </div>

      <div className="px-6 py-6 space-y-4">
        {/* Current Status */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className={`bg-gradient-to-r ${status.color} rounded-2xl p-6 text-white shadow-lg`}
        >
          <div className="flex items-center justify-between mb-4">
            <div>
              <p className="text-white/80 text-sm mb-1">Mevcut Durum</p>
              <h2 className="text-2xl font-bold">{status.label}</h2>
            </div>
            <div className="w-14 h-14 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center">
              <StatusIcon className="w-7 h-7" />
            </div>
          </div>
          <p className="text-white/90 text-sm">{status.message}</p>
        </motion.div>

        {/* Device Status */}
        <motion.button
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1 }}
          onClick={() => onNavigate('device-pairing')}
          className="w-full bg-card rounded-2xl p-5 border border-border text-left hover:bg-secondary transition-colors"
        >
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              {deviceConnected ? (
                <Wifi className="w-5 h-5 text-success" />
              ) : (
                <WifiOff className="w-5 h-5 text-destructive" />
              )}
              <div>
                <h3 className="font-semibold text-foreground">Cihaz Durumu</h3>
                <p className="text-sm text-muted-foreground">
                  {deviceConnected ? 'Bağlı • Duyusal Bileklik' : 'Bağlı Değil'}
                </p>
              </div>
            </div>
            <div className={`w-3 h-3 rounded-full ${deviceConnected ? 'bg-success' : 'bg-destructive'}`} />
          </div>
        </motion.button>

        {/* Latest Intervention */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2 }}
          className="bg-card rounded-2xl p-5 border border-border"
        >
          <h3 className="font-semibold text-foreground mb-4">Son Müdahale</h3>
          <div className="flex items-start gap-3">
            <div className="w-10 h-10 rounded-xl bg-[#9b89c9]/10 flex items-center justify-center flex-shrink-0">
              <Waves className="w-5 h-5 text-[#9b89c9]" />
            </div>
            <div className="flex-1">
              <div className="flex items-center justify-between mb-1">
                <p className="font-medium text-foreground">Sakinleştirici Titreşim</p>
                <span className="text-xs text-muted-foreground">14:32</span>
              </div>
              <p className="text-sm text-muted-foreground mb-2">Süre: 3 dakika</p>
              <div className="flex items-center gap-2">
                <div className="px-2 py-1 bg-success/10 text-success rounded text-xs font-medium">
                  Etkili
                </div>
                <span className="text-xs text-muted-foreground">7.2 dk toparlanma</span>
              </div>
            </div>
          </div>
        </motion.div>

        {/* Daily Overview */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.3 }}
          className="bg-card rounded-2xl p-5 border border-border"
        >
          <h3 className="font-semibold text-foreground mb-4">Günlük Özet</h3>
          <div className="grid grid-cols-2 gap-4">
            <div className="text-center">
              <div className="text-2xl font-bold text-foreground mb-1">6.5s</div>
              <div className="text-xs text-muted-foreground">Kullanım Süresi</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-foreground mb-1">72</div>
              <div className="text-xs text-muted-foreground">Ort. Kalp Hızı</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-foreground mb-1">2</div>
              <div className="text-xs text-muted-foreground">Uyarılar</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-foreground mb-1">4</div>
              <div className="text-xs text-muted-foreground">Müdahaleler</div>
            </div>
          </div>
        </motion.div>

        {/* Quick Actions */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
        >
          <h3 className="font-semibold text-foreground mb-3 px-1">Hızlı İşlemler</h3>
          <div className="grid grid-cols-2 gap-3">
            <button
              onClick={() => onNavigate('live')}
              className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] rounded-2xl p-4 text-white text-left shadow-md hover:shadow-lg transition-all"
            >
              <Activity className="w-6 h-6 mb-2" />
              <div className="font-medium">Canlı Durum</div>
            </button>
            <button
              onClick={() => onNavigate('history')}
              className="bg-gradient-to-br from-[#6bb6a0] to-[#7fa3bc] rounded-2xl p-4 text-white text-left shadow-md hover:shadow-lg transition-all"
            >
              <Clock className="w-6 h-6 mb-2" />
              <div className="font-medium">Geçmiş</div>
            </button>
            <button
              onClick={() => onNavigate('progress')}
              className="bg-gradient-to-br from-[#7fa3bc] to-[#9b89c9] rounded-2xl p-4 text-white text-left shadow-md hover:shadow-lg transition-all"
            >
              <Heart className="w-6 h-6 mb-2" />
              <div className="font-medium">İlerleme</div>
            </button>
            <button
              onClick={() => onNavigate('alerts')}
              className="bg-gradient-to-br from-[#9b89c9] to-[#a8c5da] rounded-2xl p-4 text-white text-left shadow-md hover:shadow-lg transition-all"
            >
              <Waves className="w-6 h-6 mb-2" />
              <div className="font-medium">Uyarılar</div>
            </button>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
