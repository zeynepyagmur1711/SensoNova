import { useState } from 'react';
import { motion } from 'motion/react';
import { Phone, User, UserCheck, Power, HelpCircle, AlertCircle, CheckCircle, Shield } from 'lucide-react';

interface SafetySupportScreenTRProps {
  onBack?: () => void;
}

export function SafetySupportScreenTR({ onBack }: SafetySupportScreenTRProps) {
  const [showTroubleshooting, setShowTroubleshooting] = useState(false);

  const troubleshootingTips = [
    {
      issue: 'Cihaz yanıt vermiyor',
      solution: 'Cihazı yeniden başlatmak için güç düğmesine 5 saniye basılı tutun.',
    },
    {
      issue: 'Sensörler okuma yapmıyor',
      solution: 'Cihazın doğru şekilde takıldığından ve sensörlerin cildinizle temas halinde olduğundan emin olun.',
    },
    {
      issue: 'Titreşim çalışmıyor',
      solution: 'Cihazın pil seviyesini ve uygulamadaki yoğunluk ayarlarını kontrol edin.',
    },
    {
      issue: 'Uygulama bağlanmıyor',
      solution: 'Telefonunuzda Bluetooth\'u etkinleştirin ve cihazın açık olduğundan emin olun.',
    },
  ];

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <div className="flex items-center gap-3 mb-2">
          <Shield className="w-8 h-8" />
          <h1 className="text-2xl font-bold">Güvenlik ve Destek</h1>
        </div>
        <p className="text-white/80 text-sm">Yalnız değilsiniz—yardım mevcuttur</p>
      </div>

      <div className="px-6 py-6 space-y-4">
        {/* Reassurance Message */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="bg-gradient-to-br from-[#6bb6a0]/10 to-[#4a7c9e]/10 rounded-2xl p-5 border border-[#6bb6a0]/30"
        >
          <div className="flex items-start gap-3">
            <Shield className="w-6 h-6 text-[#6bb6a0] flex-shrink-0 mt-0.5" />
            <div>
              <h3 className="font-semibold text-foreground mb-1">Güvendesiniz</h3>
              <p className="text-sm text-foreground/80 leading-relaxed">
                Bir şey doğru hissetmiyorsa veya desteğe ihtiyacınız varsa, ulaşmak için aşağıdaki seçenekleri kullanın. İyiliğiniz önemlidir.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Emergency Contact Options */}
        <div className="space-y-3">
          <h3 className="font-semibold text-foreground">Yardım Alın</h3>

          {/* Immediate Help */}
          <motion.button
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.1 }}
            className="w-full bg-gradient-to-br from-[#f2a154] to-[#ef4444] text-white rounded-2xl p-5 shadow-lg hover:shadow-xl transition-all active:scale-98"
          >
            <div className="flex items-center gap-4">
              <div className="w-14 h-14 rounded-2xl bg-white/20 flex items-center justify-center flex-shrink-0">
                <Phone className="w-7 h-7" />
              </div>
              <div className="flex-1 text-left">
                <h4 className="text-lg font-bold mb-1">Hemen Yardıma İhtiyacım Var</h4>
                <p className="text-sm text-white/80">Acil servislere ulaşın</p>
              </div>
            </div>
          </motion.button>

          {/* Notify Caregiver */}
          <motion.button
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.15 }}
            className="w-full bg-card border-2 border-[#4a7c9e] rounded-2xl p-5 hover:bg-muted/50 transition-all active:scale-98"
          >
            <div className="flex items-center gap-4">
              <div className="w-14 h-14 rounded-2xl bg-[#4a7c9e]/10 flex items-center justify-center flex-shrink-0">
                <User className="w-7 h-7 text-[#4a7c9e]" />
              </div>
              <div className="flex-1 text-left">
                <h4 className="text-lg font-bold text-foreground mb-1">Bakıcımı Bilgilendir</h4>
                <p className="text-sm text-muted-foreground">Belirlediğiniz bakıcıya uyarı gönderin</p>
              </div>
            </div>
          </motion.button>

          {/* Notify Therapist */}
          <motion.button
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.2 }}
            className="w-full bg-card border-2 border-[#6bb6a0] rounded-2xl p-5 hover:bg-muted/50 transition-all active:scale-98"
          >
            <div className="flex items-center gap-4">
              <div className="w-14 h-14 rounded-2xl bg-[#6bb6a0]/10 flex items-center justify-center flex-shrink-0">
                <UserCheck className="w-7 h-7 text-[#6bb6a0]" />
              </div>
              <div className="flex-1 text-left">
                <h4 className="text-lg font-bold text-foreground mb-1">Terapistimle İletişime Geç</h4>
                <p className="text-sm text-muted-foreground">Kontrol veya randevu talep edin</p>
              </div>
            </div>
          </motion.button>
        </div>

        {/* Device Controls */}
        <div className="space-y-3 pt-4">
          <h3 className="font-semibold text-foreground">Cihaz Kontrolleri</h3>

          {/* Stop Device */}
          <motion.button
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.25 }}
            className="w-full bg-card border-2 border-warning rounded-2xl p-5 hover:bg-muted/50 transition-all active:scale-98"
          >
            <div className="flex items-center gap-4">
              <div className="w-14 h-14 rounded-2xl bg-warning/10 flex items-center justify-center flex-shrink-0">
                <Power className="w-7 h-7 text-warning" />
              </div>
              <div className="flex-1 text-left">
                <h4 className="text-lg font-bold text-foreground mb-1">Tüm Müdahaleleri Durdur</h4>
                <p className="text-sm text-muted-foreground">Tüm cihaz aktivitesini hemen durdurun</p>
              </div>
            </div>
          </motion.button>

          {/* Troubleshooting */}
          <motion.button
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.3 }}
            onClick={() => setShowTroubleshooting(!showTroubleshooting)}
            className="w-full bg-card border-2 border-border rounded-2xl p-5 hover:bg-muted/50 transition-all active:scale-98"
          >
            <div className="flex items-center gap-4">
              <div className="w-14 h-14 rounded-2xl bg-info/10 flex items-center justify-center flex-shrink-0">
                <HelpCircle className="w-7 h-7 text-info" />
              </div>
              <div className="flex-1 text-left">
                <h4 className="text-lg font-bold text-foreground mb-1">Sorun Giderme İpuçları</h4>
                <p className="text-sm text-muted-foreground">Yaygın sorunlar ve çözümler</p>
              </div>
            </div>
          </motion.button>

          {/* Troubleshooting Expanded */}
          {showTroubleshooting && (
            <motion.div
              initial={{ opacity: 0, height: 0 }}
              animate={{ opacity: 1, height: 'auto' }}
              exit={{ opacity: 0, height: 0 }}
              className="bg-info/5 border border-info/20 rounded-2xl p-5 space-y-4"
            >
              {troubleshootingTips.map((tip, idx) => (
                <div key={idx} className="space-y-2">
                  <div className="flex items-start gap-2">
                    <AlertCircle className="w-4 h-4 text-warning flex-shrink-0 mt-0.5" />
                    <h5 className="font-semibold text-foreground text-sm">{tip.issue}</h5>
                  </div>
                  <div className="flex items-start gap-2 ml-6">
                    <CheckCircle className="w-4 h-4 text-success flex-shrink-0 mt-0.5" />
                    <p className="text-sm text-foreground/80">{tip.solution}</p>
                  </div>
                  {idx < troubleshootingTips.length - 1 && (
                    <div className="border-b border-border mt-3" />
                  )}
                </div>
              ))}
            </motion.div>
          )}
        </div>

        {/* Crisis Resources */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.35 }}
          className="bg-card border border-border rounded-2xl p-5"
        >
          <h3 className="font-semibold text-foreground mb-3">Kriz Kaynakları</h3>
          <div className="space-y-3 text-sm">
            <div>
              <div className="font-medium text-foreground mb-1">Acil Yardım Hattı</div>
              <a href="tel:112" className="text-primary hover:underline">112 - 7/24 Hizmet</a>
            </div>
            <div>
              <div className="font-medium text-foreground mb-1">Alo 182 - Psikolojik Destek</div>
              <a href="tel:182" className="text-primary hover:underline">182</a>
            </div>
            <div>
              <div className="font-medium text-foreground mb-1">Psikolojik Kriz Hattı</div>
              <a href="tel:4441515" className="text-primary hover:underline">444 15 15</a>
            </div>
          </div>
        </motion.div>

        {/* Support Message */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
          className="bg-gradient-to-br from-[#6bb6a0]/10 to-[#9b89c9]/10 rounded-2xl p-5 border border-[#6bb6a0]/20 text-center"
        >
          <p className="text-sm text-foreground/80 leading-relaxed">
            İyiliğiniz önemlidir. Ulaşmaktan çekinmeyin—destek her zaman mevcuttur ve güvende ve önemsenmiş hissetmeyi hak ediyorsunuz.
          </p>
        </motion.div>
      </div>
    </div>
  );
}
