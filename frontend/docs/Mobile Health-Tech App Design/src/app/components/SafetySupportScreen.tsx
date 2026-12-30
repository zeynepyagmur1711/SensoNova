import {
  Heart, MessageCircle, Phone, StopCircle, HelpCircle,
  User, Shield, Info, CheckCircle, AlertCircle
} from 'lucide-react';
import { useState } from 'react';
import { useLanguage } from '../contexts/LanguageContext';

interface SafetySupportScreenProps {
  onBack: () => void;
}

export default function SafetySupportScreen({ onBack }: SafetySupportScreenProps) {
  const { t } = useLanguage();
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
          ← {t('common.back')}
        </button>
        <div className="flex items-center gap-3 mb-2">
          <div className="w-12 h-12 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center">
            <Shield className="w-6 h-6" />
          </div>
          <div>
            <h1 className="text-2xl font-bold">{t('safety.title')}</h1>
            <p className="text-white/80 text-sm">{t('safety.subtitle')}</p>
          </div>
        </div>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* Reassurance Message */}
        <div className="bg-gradient-to-br from-[#6bb6a0]/10 to-[#4a7c9e]/10 border border-[#6bb6a0]/30 rounded-2xl p-5">
          <div className="flex items-start gap-3">
            <Heart className="w-6 h-6 text-[#6bb6a0] flex-shrink-0 mt-0.5" />
            <div>
              <h3 className="font-semibold text-foreground mb-1">{t('safety.youAreSafe')}</h3>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {t('safety.safetyMessage')}
              </p>
            </div>
          </div>
        </div>

        {/* Quick Actions */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-4 px-1">{t('safety.immediateSupport')}</h2>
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
                    <div className="text-lg font-semibold">{t('safety.helpSent')}</div>
                    <div className="text-sm text-white/80">{t('safety.careTeamNotified')}</div>
                  </div>
                </div>
              ) : (
                <div className="flex items-center gap-4">
                  <div className="w-14 h-14 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center flex-shrink-0">
                    <Heart className="w-7 h-7" />
                  </div>
                  <div className="text-left flex-1">
                    <div className="text-lg font-semibold mb-1">{t('safety.needHelpNow')}</div>
                    <div className="text-sm text-white/90">{t('safety.alertCareTeam')}</div>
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
                  <div className="font-semibold text-foreground mb-1">{t('safety.contactCaregiver')}</div>
                  <div className="text-sm text-muted-foreground">
                    {t('language.title').includes('Türkçe') ? 'Mesaj gönderin veya arayın' : 'Send a message or call'}
                  </div>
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
                  <div className="font-semibold text-foreground mb-1">{t('safety.contactTherapist')}</div>
                  <div className="text-sm text-muted-foreground">
                    {t('language.title').includes('Türkçe') ? 'Randevu alın veya acil mesaj gönderin' : 'Schedule or send urgent message'}
                  </div>
                </div>
                <Phone className="w-5 h-5 text-muted-foreground" />
              </div>
            </button>
          </div>
        </div>

        {/* Device Control */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-4 px-1">{t('safety.deviceControl')}</h2>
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
                  {deviceStopped ? t('safety.interventionsStopped') : t('safety.stopInterventions')}
                </div>
                <div className="text-sm text-muted-foreground">
                  {deviceStopped
                    ? (t('language.title').includes('Türkçe') ? 'Cihaz konforunuz için duraklatıldı' : 'Device paused for your comfort')
                    : (t('language.title').includes('Türkçe') ? 'Otomatik ve aktif müdahaleleri duraklat' : 'Pause automatic and active interventions')}
                </div>
              </div>
              {deviceStopped && <CheckCircle className="w-5 h-5 text-success" />}
            </div>
          </button>
        </div>

        {/* Common Issues */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-4 px-1">COMMON CONCERNS</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-start gap-3 text-left hover:bg-muted/30 transition-colors border-b border-border">
              <HelpCircle className="w-5 h-5 text-[#4a7c9e] flex-shrink-0 mt-0.5" />
              <div className="flex-1">
                <div className="font-medium text-foreground mb-1">Device feels uncomfortable</div>
                <div className="text-sm text-muted-foreground">
                  Try adjusting the band fit or reducing intervention intensity in Device Settings
                </div>
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-start gap-3 text-left hover:bg-muted/30 transition-colors border-b border-border">
              <HelpCircle className="w-5 h-5 text-[#4a7c9e] flex-shrink-0 mt-0.5" />
              <div className="flex-1">
                <div className="font-medium text-foreground mb-1">Interventions aren't helping</div>
                <div className="text-sm text-muted-foreground">
                  Contact your therapist to adjust settings or try manual support options
                </div>
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-start gap-3 text-left hover:bg-muted/30 transition-colors border-b border-border">
              <HelpCircle className="w-5 h-5 text-[#4a7c9e] flex-shrink-0 mt-0.5" />
              <div className="flex-1">
                <div className="font-medium text-foreground mb-1">Device keeps disconnecting</div>
                <div className="text-sm text-muted-foreground">
                  Check Bluetooth connection and battery level in Device Status
                </div>
              </div>
            </button>

            <button className="w-full px-5 py-4 flex items-start gap-3 text-left hover:bg-muted/30 transition-colors">
              <HelpCircle className="w-5 h-5 text-[#4a7c9e] flex-shrink-0 mt-0.5" />
              <div className="flex-1">
                <div className="font-medium text-foreground mb-1">Sensors showing incorrect readings</div>
                <div className="text-sm text-muted-foreground">
                  Recalibrate sensors in Device Settings or remove and reposition the band
                </div>
              </div>
            </button>
          </div>
        </div>

        {/* Troubleshooting Guide */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-4 px-1">TROUBLESHOOTING STEPS</h2>
          <div className="bg-card rounded-2xl border border-border p-5 space-y-4">
            <div className="flex items-start gap-3">
              <div className="w-6 h-6 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0 mt-0.5">
                <span className="text-xs font-bold text-primary">1</span>
              </div>
              <div className="flex-1">
                <div className="text-sm font-medium text-foreground mb-1">Check device connection</div>
                <div className="text-sm text-muted-foreground">
                  Ensure wristband is connected via Bluetooth and battery is above 20%
                </div>
              </div>
            </div>

            <div className="flex items-start gap-3">
              <div className="w-6 h-6 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0 mt-0.5">
                <span className="text-xs font-bold text-primary">2</span>
              </div>
              <div className="flex-1">
                <div className="text-sm font-medium text-foreground mb-1">Verify proper fit</div>
                <div className="text-sm text-muted-foreground">
                  Band should be snug but comfortable, with sensors touching your skin
                </div>
              </div>
            </div>

            <div className="flex items-start gap-3">
              <div className="w-6 h-6 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0 mt-0.5">
                <span className="text-xs font-bold text-primary">3</span>
              </div>
              <div className="flex-1">
                <div className="text-sm font-medium text-foreground mb-1">Restart the device</div>
                <div className="text-sm text-muted-foreground">
                  Power off the wristband, wait 10 seconds, then power it back on
                </div>
              </div>
            </div>

            <div className="flex items-start gap-3">
              <div className="w-6 h-6 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0 mt-0.5">
                <span className="text-xs font-bold text-primary">4</span>
              </div>
              <div className="flex-1">
                <div className="text-sm font-medium text-foreground mb-1">Contact support</div>
                <div className="text-sm text-muted-foreground">
                  If issues persist, reach out to your therapist or technical support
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
              <h3 className="font-semibold text-foreground mb-1">Crisis Resources</h3>
              <p className="text-sm text-muted-foreground">
                If you're in immediate danger or experiencing a mental health crisis:
              </p>
            </div>
          </div>
          <div className="space-y-2">
            <button className="w-full bg-background border border-border rounded-xl p-3 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="text-left">
                <div className="text-sm font-medium text-foreground">Emergency Services</div>
                <div className="text-xs text-muted-foreground">Immediate emergency help</div>
              </div>
              <div className="text-sm font-bold text-foreground">911</div>
            </button>
            <button className="w-full bg-background border border-border rounded-xl p-3 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="text-left">
                <div className="text-sm font-medium text-foreground">Crisis Helpline</div>
                <div className="text-xs text-muted-foreground">24/7 support & counseling</div>
              </div>
              <div className="text-sm font-bold text-foreground">988</div>
            </button>
          </div>
        </div>

        {/* Support Note */}
        <div className="text-center pt-2 pb-4">
          <p className="text-sm text-muted-foreground">
            Your wellbeing matters. Don't hesitate to reach out for support.
          </p>
        </div>
      </div>
    </div>
  );
}
