import { createContext, useContext, useState, useEffect, ReactNode } from 'react';

type Language = 'en' | 'tr';

interface LanguageContextType {
  language: Language;
  setLanguage: (lang: Language) => void;
  t: (key: string) => string;
}

const LanguageContext = createContext<LanguageContextType | undefined>(undefined);

export function LanguageProvider({ children }: { children: ReactNode }) {
  const [language, setLanguageState] = useState<Language>('en');

  useEffect(() => {
    const saved = localStorage.getItem('app-language') as Language;
    if (saved) {
      setLanguageState(saved);
    }
  }, []);

  const setLanguage = (lang: Language) => {
    setLanguageState(lang);
    localStorage.setItem('app-language', lang);
  };

  const t = (key: string): string => {
    return translations[language]?.[key] || translations.en[key] || key;
  };

  return (
    <LanguageContext.Provider value={{ language, setLanguage, t }}>
      {children}
    </LanguageContext.Provider>
  );
}

export function useLanguage() {
  const context = useContext(LanguageContext);
  if (!context) {
    throw new Error('useLanguage must be used within LanguageProvider');
  }
  return context;
}

const translations: Record<Language, Record<string, string>> = {
  en: {
    // Splash Screen
    'splash.name': 'Sensory Wristband',
    'splash.tagline': 'Your companion for regulation',

    // Language Selection
    'language.title': 'Choose Your Language',
    'language.subtitle': 'Select your preferred language',
    'language.english': 'English',
    'language.turkish': 'Türkçe',
    'language.continue': 'Continue',

    // Onboarding
    'onboarding.skip': 'Skip',
    'onboarding.continue': 'Continue',
    'onboarding.getStarted': 'Get Started',
    'onboarding.welcome.title': 'Welcome to Your Journey',
    'onboarding.welcome.desc': 'A wearable device designed to help you feel regulated and supported throughout your day.',
    'onboarding.monitoring.title': 'Real-Time Monitoring',
    'onboarding.monitoring.desc': 'Track your physiological patterns with EMG, heart rate, and motion sensors.',
    'onboarding.detection.title': 'Smart Detection',
    'onboarding.detection.desc': 'AI learns your baseline and detects dysregulation patterns before you feel overwhelmed.',
    'onboarding.support.title': 'Automatic Support',
    'onboarding.support.desc': 'Receive gentle interventions through vibration and deep pressure when you need them most.',

    // Auth
    'auth.signIn': 'Sign In',
    'auth.signUp': 'Sign Up',
    'auth.email': 'Email',
    'auth.password': 'Password',
    'auth.forgotPassword': 'Forgot password?',
    'auth.orContinueWith': 'Or continue with',
    'auth.noAccount': "Don't have an account?",
    'auth.haveAccount': 'Already have an account?',
    'auth.userType': 'I am a',
    'auth.user': 'User',
    'auth.caregiver': 'Caregiver',
    'auth.therapist': 'Therapist',

    // Dashboard
    'dashboard.title': 'Dashboard',
    'dashboard.currentStatus': 'Current Status',
    'dashboard.stable': 'Stable',
    'dashboard.alert': 'Alert',
    'dashboard.intervention': 'Intervention',
    'dashboard.deviceStatus': 'Device Status',
    'dashboard.connected': 'Connected',
    'dashboard.disconnected': 'Disconnected',
    'dashboard.tapToConnect': 'Tap to connect',
    'dashboard.latestIntervention': 'Latest Intervention',
    'dashboard.noInterventions': 'No interventions yet today',
    'dashboard.dailyOverview': 'Daily Overview',
    'dashboard.wearTime': 'Wear Time',
    'dashboard.avgHeartRate': 'Avg Heart Rate',
    'dashboard.alerts': 'Alerts',
    'dashboard.interventions': 'Interventions',
    'dashboard.quickActions': 'Quick Actions',
    'dashboard.liveStatus': 'Live Status',
    'dashboard.history': 'History',
    'dashboard.progress': 'Progress',

    // Bottom Navigation
    'nav.dashboard': 'Dashboard',
    'nav.history': 'History',
    'nav.profile': 'Profile',

    // Manual Support
    'support.title': 'Manual Support',
    'support.subtitle': 'Choose a calming intervention',
    'support.calmingVibration': 'Calming Vibration',
    'support.pressureSupport': 'Pressure Support',
    'support.breathingGuide': 'Breathing Guide',
    'support.sensoryBreak': 'Sensory Break',
    'support.needHelp': 'I Need Help',
    'support.stop': 'Stop',
    'support.breatheIn': 'Breathe In',
    'support.hold': 'Hold',
    'support.breatheOut': 'Breathe Out',
    'support.reassurance': "You're doing great. Take all the time you need.",

    // Safety Support
    'safety.title': 'Safety & Support',
    'safety.subtitle': "You're not alone—we're here to help",
    'safety.youAreSafe': "You're Safe",
    'safety.safetyMessage': "If something doesn't feel right or you need help, use the options below. Your care team is ready to support you.",
    'safety.immediateSupport': 'IMMEDIATE SUPPORT',
    'safety.needHelpNow': 'I Need Help Right Now',
    'safety.alertCareTeam': 'Alert your care team immediately',
    'safety.helpSent': 'Help Request Sent',
    'safety.careTeamNotified': 'Your care team has been notified',
    'safety.contactCaregiver': 'Contact My Caregiver',
    'safety.contactTherapist': 'Contact My Therapist',
    'safety.deviceControl': 'DEVICE CONTROL',
    'safety.stopInterventions': 'Stop All Interventions',
    'safety.interventionsStopped': 'All Interventions Stopped',
    'safety.commonConcerns': 'COMMON CONCERNS',
    'safety.troubleshooting': 'TROUBLESHOOTING STEPS',
    'safety.crisisResources': 'Crisis Resources',
    'safety.emergency': 'Emergency Services',
    'safety.crisisHelpline': 'Crisis Helpline',
    'safety.wellbeingMatters': "Your wellbeing matters. Don't hesitate to reach out for support.",

    // Settings
    'settings.title': 'Settings',
    'settings.subtitle': 'Customize your experience',
    'settings.profile': 'PROFILE',
    'settings.personalInfo': 'Personal Information',
    'settings.email': 'Email',
    'settings.phone': 'Phone Number',
    'settings.notifications': 'NOTIFICATIONS',
    'settings.pushNotifications': 'Push Notifications',
    'settings.interventionAlerts': 'Intervention Alerts',
    'settings.deviceAlerts': 'Device Alerts',
    'settings.therapistMessages': 'Therapist Messages',
    'settings.preferences': 'PREFERENCES',
    'settings.language': 'Language',
    'settings.appearance': 'Appearance',
    'settings.privacySecurity': 'PRIVACY & SECURITY',
    'settings.privacySettings': 'Privacy Settings',
    'settings.dataSharing': 'Data Sharing',
    'settings.changePassword': 'Change Password',
    'settings.biometric': 'Biometric Authentication',
    'settings.connectedDevices': 'Connected Devices',
    'settings.dataManagement': 'DATA MANAGEMENT',
    'settings.exportData': 'Export My Data',
    'settings.deleteData': 'Delete All Data',
    'settings.account': 'ACCOUNT',
    'settings.accountType': 'Account Type',
    'settings.logOut': 'Log Out',

    // Device Settings
    'device.title': 'Device Settings',
    'device.subtitle': 'Configure your wristband',
    'device.status': 'DEVICE STATUS',
    'device.connected': 'Connected',
    'device.battery': 'Battery Level',
    'device.firmware': 'Firmware Version',
    'device.lastSync': 'Last Synced',
    'device.autoIntervention': 'AUTOMATIC INTERVENTION',
    'device.autoInterventions': 'Auto-Interventions',
    'device.sensitivity': 'Detection Sensitivity',
    'device.low': 'Low',
    'device.medium': 'Medium',
    'device.high': 'High',
    'device.interventionPrefs': 'INTERVENTION PREFERENCES',
    'device.vibrationIntensity': 'Vibration Intensity',
    'device.pressureIntensity': 'Pressure Intensity',
    'device.hapticFeedback': 'Haptic Feedback',
    'device.calibration': 'SENSOR CALIBRATION',
    'device.advanced': 'ADVANCED',
    'device.interventionDuration': 'Intervention Duration',
    'device.recoveryPeriod': 'Recovery Period',
    'device.factoryReset': 'Factory Reset',

    // Appointments
    'appointments.title': 'Appointments',
    'appointments.subtitle': 'Therapy sessions & check-ins',
    'appointments.upcoming': 'Upcoming',
    'appointments.past': 'Past',
    'appointments.virtual': 'Virtual Session',
    'appointments.inPerson': 'In-Person',
    'appointments.sessionNotes': 'Session Notes',
    'appointments.reminder': 'Reminder set',
    'appointments.noReminder': 'No reminder set',
    'appointments.completed': 'Completed',
    'appointments.viewDetails': 'View Details',

    // Messages
    'messages.title': 'Messages',
    'messages.secure': 'Secure, private communication',
    'messages.encrypted': 'End-to-end encrypted',
    'messages.caregiver': 'Caregiver',
    'messages.therapist': 'Therapist',
    'messages.typeMessage': 'Type a message...',

    // Notifications
    'notifications.title': 'Notifications',
    'notifications.markAllRead': 'Mark all read',
    'notifications.all': 'All',
    'notifications.unread': 'Unread',
    'notifications.important': 'Important',
    'notifications.updates': 'Updates',
    'notifications.info': 'Info',

    // Common
    'common.back': 'Back',
    'common.next': 'Next',
    'common.done': 'Done',
    'common.cancel': 'Cancel',
    'common.save': 'Save',
    'common.delete': 'Delete',
    'common.edit': 'Edit',
    'common.close': 'Close',
    'common.loading': 'Loading...',
    'common.error': 'Error',
    'common.success': 'Success',
  },
  tr: {
    // Splash Screen
    'splash.name': 'Duyusal Bileklik',
    'splash.tagline': 'Düzenleme yolculuğunuzda yanınızdayız',

    // Language Selection
    'language.title': 'Dilinizi Seçin',
    'language.subtitle': 'Tercih ettiğiniz dili seçin',
    'language.english': 'English',
    'language.turkish': 'Türkçe',
    'language.continue': 'Devam Et',

    // Onboarding
    'onboarding.skip': 'Geç',
    'onboarding.continue': 'Devam',
    'onboarding.getStarted': 'Başla',
    'onboarding.welcome.title': 'Yolculuğunuza Hoş Geldiniz',
    'onboarding.welcome.desc': 'Gün boyunca kendinizi düzenli ve desteklenmiş hissetmenize yardımcı olmak için tasarlanmış giyilebilir bir cihaz.',
    'onboarding.monitoring.title': 'Anlık İzleme',
    'onboarding.monitoring.desc': 'EMG, kalp hızı ve hareket sensörleri ile fizyolojik paternlerinizi takip edin.',
    'onboarding.detection.title': 'Akıllı Algılama',
    'onboarding.detection.desc': 'Yapay zeka temel seviyenizi öğrenir ve kendinizi bunalmış hissetmeden önce düzensizlik paternlerini tespit eder.',
    'onboarding.support.title': 'Otomatik Destek',
    'onboarding.support.desc': 'En çok ihtiyaç duyduğunuz anlarda titreşim ve derin basınç yoluyla nazik müdahaleler alın.',

    // Auth
    'auth.signIn': 'Giriş Yap',
    'auth.signUp': 'Kayıt Ol',
    'auth.email': 'E-posta',
    'auth.password': 'Şifre',
    'auth.forgotPassword': 'Şifremi unuttum',
    'auth.orContinueWith': 'Veya şununla devam et',
    'auth.noAccount': 'Hesabınız yok mu?',
    'auth.haveAccount': 'Zaten hesabınız var mı?',
    'auth.userType': 'Ben bir',
    'auth.user': 'Kullanıcı',
    'auth.caregiver': 'Bakıcı',
    'auth.therapist': 'Terapist',

    // Dashboard
    'dashboard.title': 'Ana Sayfa',
    'dashboard.currentStatus': 'Mevcut Durum',
    'dashboard.stable': 'Stabil',
    'dashboard.alert': 'Uyarı',
    'dashboard.intervention': 'Müdahale',
    'dashboard.deviceStatus': 'Cihaz Durumu',
    'dashboard.connected': 'Bağlı',
    'dashboard.disconnected': 'Bağlı Değil',
    'dashboard.tapToConnect': 'Bağlanmak için dokun',
    'dashboard.latestIntervention': 'Son Müdahale',
    'dashboard.noInterventions': 'Bugün henüz müdahale yok',
    'dashboard.dailyOverview': 'Günlük Özet',
    'dashboard.wearTime': 'Kullanım Süresi',
    'dashboard.avgHeartRate': 'Ort. Kalp Hızı',
    'dashboard.alerts': 'Uyarılar',
    'dashboard.interventions': 'Müdahaleler',
    'dashboard.quickActions': 'Hızlı İşlemler',
    'dashboard.liveStatus': 'Canlı Durum',
    'dashboard.history': 'Geçmiş',
    'dashboard.progress': 'İlerleme',

    // Bottom Navigation
    'nav.dashboard': 'Ana Sayfa',
    'nav.history': 'Geçmiş',
    'nav.profile': 'Profil',

    // Manual Support
    'support.title': 'Manuel Destek',
    'support.subtitle': 'Sakinleştirici bir müdahale seçin',
    'support.calmingVibration': 'Sakinleştirici Titreşim',
    'support.pressureSupport': 'Basınç Desteği',
    'support.breathingGuide': 'Nefes Rehberi',
    'support.sensoryBreak': 'Duyusal Ara',
    'support.needHelp': 'Yardıma İhtiyacım Var',
    'support.stop': 'Durdur',
    'support.breatheIn': 'Nefes Al',
    'support.hold': 'Tut',
    'support.breatheOut': 'Nefes Ver',
    'support.reassurance': 'Harika gidiyorsun. İhtiyacın olan kadar zaman ayır.',

    // Safety Support
    'safety.title': 'Güvenlik ve Destek',
    'safety.subtitle': 'Yalnız değilsiniz—size yardım etmek için buradayız',
    'safety.youAreSafe': 'Güvendesiniz',
    'safety.safetyMessage': 'Bir şey doğru hissetmiyor veya yardıma ihtiyacınız varsa, aşağıdaki seçenekleri kullanın. Bakım ekibiniz sizi desteklemeye hazır.',
    'safety.immediateSupport': 'ACİL DESTEK',
    'safety.needHelpNow': 'Hemen Yardıma İhtiyacım Var',
    'safety.alertCareTeam': 'Bakım ekibinizi hemen uyarın',
    'safety.helpSent': 'Yardım İsteği Gönderildi',
    'safety.careTeamNotified': 'Bakım ekibiniz bilgilendirildi',
    'safety.contactCaregiver': 'Bakıcımla İletişime Geç',
    'safety.contactTherapist': 'Terapistimle İletişime Geç',
    'safety.deviceControl': 'CİHAZ KONTROLÜ',
    'safety.stopInterventions': 'Tüm Müdahaleleri Durdur',
    'safety.interventionsStopped': 'Tüm Müdahaleler Durduruldu',
    'safety.commonConcerns': 'SORU İŞARETLERİ',
    'safety.troubleshooting': 'SORUN GİDERME ADIMLARI',
    'safety.crisisResources': 'Kriz Kaynakları',
    'safety.emergency': 'Acil Servisler',
    'safety.crisisHelpline': 'Kriz Yardım Hattı',
    'safety.wellbeingMatters': 'İyiliğiniz önemlidir. Destek için tereddüt etmeyin.',

    // Settings
    'settings.title': 'Ayarlar',
    'settings.subtitle': 'Deneyiminizi özelleştirin',
    'settings.profile': 'PROFİL',
    'settings.personalInfo': 'Kişisel Bilgiler',
    'settings.email': 'E-posta',
    'settings.phone': 'Telefon Numarası',
    'settings.notifications': 'BİLDİRİMLER',
    'settings.pushNotifications': 'Anlık Bildirimler',
    'settings.interventionAlerts': 'Müdahale Uyarıları',
    'settings.deviceAlerts': 'Cihaz Uyarıları',
    'settings.therapistMessages': 'Terapist Mesajları',
    'settings.preferences': 'TERCİHLER',
    'settings.language': 'Dil',
    'settings.appearance': 'Görünüm',
    'settings.privacySecurity': 'GİZLİLİK VE GÜVENLİK',
    'settings.privacySettings': 'Gizlilik Ayarları',
    'settings.dataSharing': 'Veri Paylaşımı',
    'settings.changePassword': 'Şifre Değiştir',
    'settings.biometric': 'Biyometrik Kimlik Doğrulama',
    'settings.connectedDevices': 'Bağlı Cihazlar',
    'settings.dataManagement': 'VERİ YÖNETİMİ',
    'settings.exportData': 'Verilerimi Dışa Aktar',
    'settings.deleteData': 'Tüm Verileri Sil',
    'settings.account': 'HESAP',
    'settings.accountType': 'Hesap Türü',
    'settings.logOut': 'Çıkış Yap',

    // Device Settings
    'device.title': 'Cihaz Ayarları',
    'device.subtitle': 'Bileziğinizi yapılandırın',
    'device.status': 'CİHAZ DURUMU',
    'device.connected': 'Bağlı',
    'device.battery': 'Pil Seviyesi',
    'device.firmware': 'Yazılım Sürümü',
    'device.lastSync': 'Son Senkronizasyon',
    'device.autoIntervention': 'OTOMATİK MÜDAHALE',
    'device.autoInterventions': 'Otomatik Müdahaleler',
    'device.sensitivity': 'Algılama Hassasiyeti',
    'device.low': 'Düşük',
    'device.medium': 'Orta',
    'device.high': 'Yüksek',
    'device.interventionPrefs': 'MÜDAHALE TERCİHLERİ',
    'device.vibrationIntensity': 'Titreşim Yoğunluğu',
    'device.pressureIntensity': 'Basınç Yoğunluğu',
    'device.hapticFeedback': 'Dokunsal Geri Bildirim',
    'device.calibration': 'SENSÖR KALİBRASYONU',
    'device.advanced': 'GELİŞMİŞ',
    'device.interventionDuration': 'Müdahale Süresi',
    'device.recoveryPeriod': 'Toparlanma Süresi',
    'device.factoryReset': 'Fabrika Ayarlarına Sıfırla',

    // Appointments
    'appointments.title': 'Randevular',
    'appointments.subtitle': 'Terapi seansları ve kontroller',
    'appointments.upcoming': 'Yaklaşan',
    'appointments.past': 'Geçmiş',
    'appointments.virtual': 'Çevrimiçi Seans',
    'appointments.inPerson': 'Yüz Yüze',
    'appointments.sessionNotes': 'Seans Notları',
    'appointments.reminder': 'Hatırlatıcı ayarlandı',
    'appointments.noReminder': 'Hatırlatıcı yok',
    'appointments.completed': 'Tamamlandı',
    'appointments.viewDetails': 'Detayları Görüntüle',

    // Messages
    'messages.title': 'Mesajlar',
    'messages.secure': 'Güvenli, özel iletişim',
    'messages.encrypted': 'Uçtan uca şifreli',
    'messages.caregiver': 'Bakıcı',
    'messages.therapist': 'Terapist',
    'messages.typeMessage': 'Mesaj yazın...',

    // Notifications
    'notifications.title': 'Bildirimler',
    'notifications.markAllRead': 'Tümünü okundu işaretle',
    'notifications.all': 'Tümü',
    'notifications.unread': 'Okunmamış',
    'notifications.important': 'Önemli',
    'notifications.updates': 'Güncellemeler',
    'notifications.info': 'Bilgi',

    // Common
    'common.back': 'Geri',
    'common.next': 'İleri',
    'common.done': 'Tamam',
    'common.cancel': 'İptal',
    'common.save': 'Kaydet',
    'common.delete': 'Sil',
    'common.edit': 'Düzenle',
    'common.close': 'Kapat',
    'common.loading': 'Yükleniyor...',
    'common.error': 'Hata',
    'common.success': 'Başarılı',
  },
};
