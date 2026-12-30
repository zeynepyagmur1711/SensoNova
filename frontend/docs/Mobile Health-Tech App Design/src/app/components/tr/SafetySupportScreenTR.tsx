import {
  Heart, MessageCircle, Phone, StopCircle, HelpCircle,
  User, Shield, Info, CheckCircle, AlertCircle
} from 'lucide-react';
import { useState } from 'react';

interface SafetySupportScreenTRProps {
  onBack: () => void;
}

export default function SafetySupportScreenTR({ onBack }: SafetySupportScreenTRProps) {
  const [deviceStopped, setDeviceStopped] = useState(false);
  const [helpRequested, setHelpRequested] = useState(false);

  const handleStopDevice = () => {
    setDeviceStopped(true);
    setTimeout(() => setDeviceStopped(false), 3000);
  };

  const handleRequestHelp = () => {
    setHelpRequested(true);
    setTimeout(() => setHelpRequested(false), 3000);
  };

  return (
    <div className="min-h-screen bg-background pb-20">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#6bb6a0] to-[#4a7c9e] text-white px-6 pt-12 pb-8">
        <button onClick={onBack} className="mb-4 text-white/90 hover:text-white">
          ← Geri
        </button>
        <div className="flex items-center gap-3 mb-2">
          <div className="w-12 h-12 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center">
            <Shield className="w-6 h-6" />
          </div>
          <div>
            <h1 className="text-2xl font-bold">Güvenlik ve Destek</h1>
            <p className="text-white/80 text-sm">Yalnız değilsiniz—size yardım etmek için buradayız</p>
          </div>
        </div>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* Reassurance Message */}
        <div className="bg-gradient-to-br from-[#6bb6a0]/10 to-[#4a7c9e]/10 border border-[#6bb6a0]/30 rounded-2xl p-5">
          <div className="flex items-start gap-3">
            <Heart className="w-6 h-6 text-[#6bb6a0] flex-shrink-0 mt-0.5" />
            <div>
              <h3 className="font-semibold text-foreground mb-1">Güvendesiniz</h3>
              <p className="text-sm text-muted-foreground leading-relaxed">
                Bir şey doğru hissetmiyor veya yardıma ihtiyacınız varsa, aşağıdaki seçenekleri kullanın. Bakım ekibiniz sizi desteklemeye hazır.
              </p>
            </div>
          </div>
        </div>

        {/* Quick Actions */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-4 px-1">ACİL DESTEK</h2>
          <div className="space-y-3">
            {/* Request Help */}
            <button
              onClick={handleRequestHelp}
              className="w-full bg-gradient-to-r from-[#6bb6a0] to-[#4a7c9e] rounded-2xl p-6 text-white shadow-lg hover:shadow-xl transition-all active:scale-[0.98]"
            >
              {helpRequested ? (
                <div className="flex items-center justify-center gap-3">
                  <CheckCircle className="w-6 h-6" />
                  <div className="text-left">
                    <div className="text-lg font-semibold">Yardım İsteği Gönderildi</div>
                    <div className="text-sm text-white/80">Bakım ekibiniz bilgilendirildi</div>
                  </div>
                </div>
              ) : (
                <div className="flex items-center gap-4">
                  <div className="w-14 h-14 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center flex-shrink-0">
                    <Heart className="w-7 h-7" />
                  </div>
                  <div className="text-left flex-1">
                    <div className="text-lg font-semibold mb-1">Hemen Yardıma İhtiyacım Var</div>
                    <div className="text-sm text-white/90">Bakım ekibinizi hemen uyarın</div>
                  </div>
                </div>
              )}
            </button>

            {/* Notify Caregiver */}
            <button className="w-full bg-card border-2 border-[#6bb6a0] rounded-2xl p-5 text-left hover:bg-[#6bb6a0]/5 transition-colors active:scale-[0.98]">
              <div className="flex items-center gap-4">
                <div className="w-12 h-12 rounded-xl bg-[#6bb6a0]/10 flex items-center justify-center flex-shrink-0">
                  <User className="w-6 h-6 text-[#6bb6a0]" />
                </div>
                <div className="flex-1">
                  <div className="font-semibold text-foreground mb-1">Bakıcımla İletişime Geç</div>
                  <div className="text-sm text-muted-foreground">Mesaj gönderin veya arayın</div>
                </div>
                <MessageCircle className="w-5 h-5 text-muted-foreground" />
              </div>
            </button>

            {/* Notify Therapist */}
            <button className="w-full bg-card border-2 border-[#9b89c9] rounded-2xl p-5 text-left hover:bg-[#9b89c9]/5 transition-colors active:scale-[0.98]">
              <div className="flex items-center gap-4">
                <div className="w-12 h-12 rounded-xl bg-[#9b89c9]/10 flex items-center justify-center flex-shrink-0">
                  <MessageCircle className="w-6 h-6 text-[#9b89c9]" />
                </div>
                <div className="flex-1">
                  <div className="font-semibold text-foreground mb-1">Terapistimle İletişime Geç</div>
                  <div className="text-sm text-muted-foreground">Randevu alın veya acil mesaj gönderin</div>
                </div>
                <Phone className="w-5 h-5 text-muted-foreground" />
              </div>
            </button>
          </div>
        </div>

        {/* Device Control */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-4 px-1">CİHAZ KONTROLÜ</h2>
          <button
            onClick={handleStopDevice}
            className="w-full bg-card border-2 border-border rounded-2xl p-5 text-left hover:bg-muted/30 transition-colors active:scale-[0.98]"
          >
            <div className="flex items-center gap-4">
              <div className="w-12 h-12 rounded-xl bg-muted flex items-center justify-center flex-shrink-0">
                <StopCircle className="w-6 h-6 text-foreground" />
              </div>
              <div className="flex-1">
                <div className="font-semibold text-foreground mb-1">
                  {deviceStopped ? 'Tüm Müdahaleler Durduruldu' : 'Tüm Müdahaleleri Durdur'}
                </div>
                <div className="text-sm text-muted-foreground">
                  {deviceStopped
                    ? 'Cihaz konforunuz için duraklatıldı'
                    : 'Otomatik ve aktif müdahaleleri duraklat'}
                </div>
              </div>
              {deviceStopped && <CheckCircle className="w-5 h-5 text-success" />}
            </div>
          </button>
        </div>

        {/* Common Issues */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-4 px-1">SORU İŞARETLERİ</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-start gap-3 text-left hover:bg-muted/30 transition-colors border-b border-border">
              <HelpCircle className="w-5 h-5 text-[#4a7c9e] flex-shrink-0 mt-0.5" />
              <div className="flex-1">
                <div className="font-medium text-foreground mb-1">Cihaz rahatsız edici</div>
                <div className="text-sm text-muted-foreground">
                  Bantın oturmasını ayarlamayı veya Cihaz Ayarları'ndan müdahale yoğunluğunu azaltmayı deneyin
                </div>
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-start gap-3 text-left hover:bg-muted/30 transition-colors border-b border-border">
              <HelpCircle className="w-5 h-5 text-[#4a7c9e] flex-shrink-0 mt-0.5" />
              <div className="flex-1">
                <div className="font-medium text-foreground mb-1">Müdahaleler yardımcı olmuyor</div>
                <div className="text-sm text-muted-foreground">
                  Ayarları değiştirmek için terapistinizle iletişime geçin veya manuel destek seçeneklerini deneyin
                </div>
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-start gap-3 text-left hover:bg-muted/30 transition-colors border-b border-border">
              <HelpCircle className="w-5 h-5 text-[#4a7c9e] flex-shrink-0 mt-0.5" />
              <div className="flex-1">
                <div className="font-medium text-foreground mb-1">Cihaz sürekli bağlantı kesiyor</div>
                <div className="text-sm text-muted-foreground">
                  Cihaz Durumu'ndan Bluetooth bağlantısını ve pil seviyesini kontrol edin
                </div>
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-start gap-3 text-left hover:bg-muted/30 transition-colors">
              <HelpCircle className="w-5 h-5 text-[#4a7c9e] flex-shrink-0 mt-0.5" />
              <div className="flex-1">
                <div className="font-medium text-foreground mb-1">Sensörler yanlış okumalar gösteriyor</div>
                <div className="text-sm text-muted-foreground">
                  Cihaz Ayarları'ndan sensörleri yeniden kalibre edin veya bandı çıkarıp yeniden konumlandırın
                </div>
              </div>
            </button>
          </div>
        </div>

        {/* Troubleshooting Guide */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-4 px-1">SORUN GİDERME ADIMLARI</h2>
          <div className="bg-card rounded-2xl border border-border p-5 space-y-4">
            <div className="flex items-start gap-3">
              <div className="w-6 h-6 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0 mt-0.5">
                <span className="text-xs font-bold text-primary">1</span>
              </div>
              <div className="flex-1">
                <div className="text-sm font-medium text-foreground mb-1">Cihaz bağlantısını kontrol edin</div>
                <div className="text-sm text-muted-foreground">
                  Bileziğin Bluetooth üzerinden bağlı olduğundan ve pilin %20'nin üzerinde olduğundan emin olun
                </div>
              </div>
            </div>

            <div className="flex items-start gap-3">
              <div className="w-6 h-6 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0 mt-0.5">
                <span className="text-xs font-bold text-primary">2</span>
              </div>
              <div className="flex-1">
                <div className="text-sm font-medium text-foreground mb-1">Doğru oturmasını doğrulayın</div>
                <div className="text-sm text-muted-foreground">
                  Bant sıkı ama rahat olmalı, sensörler cildinize değmelidir
                </div>
              </div>
            </div>

            <div className="flex items-start gap-3">
              <div className="w-6 h-6 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0 mt-0.5">
                <span className="text-xs font-bold text-primary">3</span>
              </div>
              <div className="flex-1">
                <div className="text-sm font-medium text-foreground mb-1">Cihazı yeniden başlatın</div>
                <div className="text-sm text-muted-foreground">
                  Bileziği kapatın, 10 saniye bekleyin, ardından tekrar açın
                </div>
              </div>
            </div>

            <div className="flex items-start gap-3">
              <div className="w-6 h-6 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0 mt-0.5">
                <span className="text-xs font-bold text-primary">4</span>
              </div>
              <div className="flex-1">
                <div className="text-sm font-medium text-foreground mb-1">Destekle iletişime geçin</div>
                <div className="text-sm text-muted-foreground">
                  Sorunlar devam ederse, terapistinize veya teknik desteğe ulaşın
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Emergency Resources */}
        <div className="bg-muted/50 border border-border rounded-2xl p-5">
          <div className="flex items-start gap-3 mb-4">
            <AlertCircle className="w-5 h-5 text-info flex-shrink-0 mt-0.5" />
            <div>
              <h3 className="font-semibold text-foreground mb-1">Kriz Kaynakları</h3>
              <p className="text-sm text-muted-foreground">
                Acil tehlike altındaysanız veya ruh sağlığı krizi yaşıyorsanız:
              </p>
            </div>
          </div>
          <div className="space-y-2">
            <button className="w-full bg-background border border-border rounded-xl p-3 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="text-left">
                <div className="text-sm font-medium text-foreground">Acil Servisler</div>
                <div className="text-xs text-muted-foreground">Acil yardım</div>
              </div>
              <div className="text-sm font-bold text-foreground">112</div>
            </button>
            <button className="w-full bg-background border border-border rounded-xl p-3 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="text-left">
                <div className="text-sm font-medium text-foreground">Kriz Yardım Hattı</div>
                <div className="text-xs text-muted-foreground">7/24 destek ve danışmanlık</div>
              </div>
              <div className="text-sm font-bold text-foreground">182</div>
            </button>
          </div>
        </div>

        {/* Support Note */}
        <div className="text-center pt-2 pb-4">
          <p className="text-sm text-muted-foreground">
            İyiliğiniz önemlidir. Destek için tereddüt etmeyin.
          </p>
        </div>
      </div>
    </div>
  );
}
