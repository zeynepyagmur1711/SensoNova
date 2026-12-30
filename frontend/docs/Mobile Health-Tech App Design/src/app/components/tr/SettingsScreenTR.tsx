import {
  User, Bell, Globe, Palette, Shield, Lock,
  ChevronRight, LogOut, Trash2, Download,
  Eye, Fingerprint, Smartphone, Mail, Phone, Check
} from 'lucide-react';
import { useState } from 'react';
import { useLanguage } from '../../contexts/LanguageContext';

interface SettingsScreenTRProps {
  onBack: () => void;
}

export default function SettingsScreenTR({ onBack }: SettingsScreenTRProps) {
  const { setLanguage } = useLanguage();
  const [notificationsEnabled, setNotificationsEnabled] = useState(true);
  const [interventionAlerts, setInterventionAlerts] = useState(true);
  const [deviceAlerts, setDeviceAlerts] = useState(true);
  const [therapistMessages, setTherapistMessages] = useState(true);
  const [dataSharing, setDataSharing] = useState(true);
  const [biometricAuth, setBiometricAuth] = useState(false);
  const [showLanguageSelector, setShowLanguageSelector] = useState(false);

  return (
    <div className="min-h-screen bg-background pb-20">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-8">
        <button onClick={onBack} className="mb-4 text-white/90 hover:text-white">
          ← Geri
        </button>
        <h1 className="text-2xl font-bold mb-1">Ayarlar</h1>
        <p className="text-white/80 text-sm">Deneyiminizi özelleştirin</p>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* Profile Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">PROFİL</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-full bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center text-white">
                  <User className="w-5 h-5" />
                </div>
                <div className="text-left">
                  <div className="font-medium text-foreground">Kişisel Bilgiler</div>
                  <div className="text-sm text-muted-foreground">İsim, yaş, tercihler</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Mail className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">E-posta</div>
                  <div className="text-sm text-muted-foreground">kullanici@ornek.com</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="flex items-center gap-3">
                <Phone className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Telefon Numarası</div>
                  <div className="text-sm text-muted-foreground">Ayarlanmadı</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Notifications Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">BİLDİRİMLER</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <div className="px-5 py-4 flex items-center justify-between border-b border-border">
              <div className="flex items-center gap-3">
                <Bell className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Anlık Bildirimler</div>
                  <div className="text-sm text-muted-foreground">Tüm bildirimleri etkinleştir</div>
                </div>
              </div>
              <button
                onClick={() => setNotificationsEnabled(!notificationsEnabled)}
                className={`w-12 h-7 rounded-full transition-colors ${
                  notificationsEnabled ? 'bg-success' : 'bg-muted'
                }`}
              >
                <div
                  className={`w-5 h-5 rounded-full bg-white shadow-md transition-transform ${
                    notificationsEnabled ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>

            <div className="px-5 py-4 flex items-center justify-between border-b border-border">
              <div className="text-left">
                <div className="font-medium text-foreground">Müdahale Uyarıları</div>
                <div className="text-sm text-muted-foreground">Cihaz düzensizlik tespit ettiğinde</div>
              </div>
              <button
                onClick={() => setInterventionAlerts(!interventionAlerts)}
                className={`w-12 h-7 rounded-full transition-colors ${
                  interventionAlerts ? 'bg-success' : 'bg-muted'
                }`}
              >
                <div
                  className={`w-5 h-5 rounded-full bg-white shadow-md transition-transform ${
                    interventionAlerts ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>

            <div className="px-5 py-4 flex items-center justify-between border-b border-border">
              <div className="text-left">
                <div className="font-medium text-foreground">Cihaz Uyarıları</div>
                <div className="text-sm text-muted-foreground">Pil, bağlantı sorunları</div>
              </div>
              <button
                onClick={() => setDeviceAlerts(!deviceAlerts)}
                className={`w-12 h-7 rounded-full transition-colors ${
                  deviceAlerts ? 'bg-success' : 'bg-muted'
                }`}
              >
                <div
                  className={`w-5 h-5 rounded-full bg-white shadow-md transition-transform ${
                    deviceAlerts ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>

            <div className="px-5 py-4 flex items-center justify-between">
              <div className="text-left">
                <div className="font-medium text-foreground">Terapist Mesajları</div>
                <div className="text-sm text-muted-foreground">Bakım ekibinden yeni mesajlar</div>
              </div>
              <button
                onClick={() => setTherapistMessages(!therapistMessages)}
                className={`w-12 h-7 rounded-full transition-colors ${
                  therapistMessages ? 'bg-success' : 'bg-muted'
                }`}
              >
                <div
                  className={`w-5 h-5 rounded-full bg-white shadow-md transition-transform ${
                    therapistMessages ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>
          </div>
        </div>

        {/* Preferences Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">TERCİHLER</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button
              onClick={() => setShowLanguageSelector(!showLanguageSelector)}
              className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border"
            >
              <div className="flex items-center gap-3">
                <Globe className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Dil</div>
                  <div className="text-sm text-muted-foreground">Türkçe</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            {showLanguageSelector && (
              <div className="px-5 py-3 border-b border-border bg-muted/30">
                <div className="space-y-2">
                  <button
                    onClick={() => {
                      setLanguage('en');
                      setShowLanguageSelector(false);
                    }}
                    className="w-full p-3 rounded-xl flex items-center justify-between transition-colors bg-background hover:bg-muted"
                  >
                    <span className="font-medium">English</span>
                  </button>
                  <button
                    onClick={() => {
                      setLanguage('tr');
                      setShowLanguageSelector(false);
                    }}
                    className="w-full p-3 rounded-xl flex items-center justify-between transition-colors bg-primary text-primary-foreground"
                  >
                    <span className="font-medium">Türkçe</span>
                    <Check className="w-5 h-5" />
                  </button>
                </div>
              </div>
            )}

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="flex items-center gap-3">
                <Palette className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Görünüm</div>
                  <div className="text-sm text-muted-foreground">Açık mod</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Privacy & Security Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">GİZLİLİK VE GÜVENLİK</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Shield className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Gizlilik Ayarları</div>
                  <div className="text-sm text-muted-foreground">Veri paylaşımı, izinler</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <div className="px-5 py-4 flex items-center justify-between border-b border-border">
              <div className="flex items-center gap-3">
                <Eye className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Veri Paylaşımı</div>
                  <div className="text-sm text-muted-foreground">Terapistlerle paylaş</div>
                </div>
              </div>
              <button
                onClick={() => setDataSharing(!dataSharing)}
                className={`w-12 h-7 rounded-full transition-colors ${
                  dataSharing ? 'bg-success' : 'bg-muted'
                }`}
              >
                <div
                  className={`w-5 h-5 rounded-full bg-white shadow-md transition-transform ${
                    dataSharing ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Lock className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Şifre Değiştir</div>
                  <div className="text-sm text-muted-foreground">Şifrenizi güncelleyin</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <div className="px-5 py-4 flex items-center justify-between border-b border-border">
              <div className="flex items-center gap-3">
                <Fingerprint className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Biyometrik Kimlik Doğrulama</div>
                  <div className="text-sm text-muted-foreground">Yüz tanıma veya parmak izi</div>
                </div>
              </div>
              <button
                onClick={() => setBiometricAuth(!biometricAuth)}
                className={`w-12 h-7 rounded-full transition-colors ${
                  biometricAuth ? 'bg-success' : 'bg-muted'
                }`}
              >
                <div
                  className={`w-5 h-5 rounded-full bg-white shadow-md transition-transform ${
                    biometricAuth ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="flex items-center gap-3">
                <Smartphone className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Bağlı Cihazlar</div>
                  <div className="text-sm text-muted-foreground">Güvenilir cihazları yönetin</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Data Management Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">VERİ YÖNETİMİ</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Download className="w-5 h-5 text-[#4a7c9e]" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Verilerimi Dışa Aktar</div>
                  <div className="text-sm text-muted-foreground">Tüm sağlık verilerinizi indirin</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="flex items-center gap-3">
                <Trash2 className="w-5 h-5 text-destructive" />
                <div className="text-left">
                  <div className="font-medium text-destructive">Tüm Verileri Sil</div>
                  <div className="text-sm text-muted-foreground">Verilerinizi kalıcı olarak kaldırın</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Account Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">HESAP</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <User className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Hesap Türü</div>
                  <div className="text-sm text-muted-foreground">Hasta</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <button className="w-full px-5 py-4 flex items-center gap-3 hover:bg-destructive/5 transition-colors">
              <LogOut className="w-5 h-5 text-destructive" />
              <div className="font-medium text-destructive">Çıkış Yap</div>
            </button>
          </div>
        </div>

        {/* App Info */}
        <div className="pt-4 pb-2">
          <div className="text-center space-y-1">
            <p className="text-sm text-muted-foreground">Duyusal Bileklik Uygulaması</p>
            <p className="text-xs text-muted-foreground">Sürüm 1.2.0</p>
            <div className="flex items-center justify-center gap-4 pt-2">
              <button className="text-xs text-primary hover:underline">Gizlilik Politikası</button>
              <span className="text-muted-foreground">•</span>
              <button className="text-xs text-primary hover:underline">Hizmet Şartları</button>
              <span className="text-muted-foreground">•</span>
              <button className="text-xs text-primary hover:underline">Yardım</button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
