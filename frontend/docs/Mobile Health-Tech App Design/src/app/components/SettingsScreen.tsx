import {
  User, Bell, Globe, Palette, Shield, Lock,
  ChevronRight, LogOut, Trash2, Download,
  Eye, Fingerprint, Smartphone, Mail, Phone, Check
} from 'lucide-react';
import { useState } from 'react';
import { useLanguage } from '../contexts/LanguageContext';

interface SettingsScreenProps {
  onBack: () => void;
}

export default function SettingsScreen({ onBack }: SettingsScreenProps) {
  const { t, language, setLanguage } = useLanguage();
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
          ← {t('common.back')}
        </button>
        <h1 className="text-2xl font-bold mb-1">{t('settings.title')}</h1>
        <p className="text-white/80 text-sm">{t('settings.subtitle')}</p>
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* Profile Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">{t('settings.profile')}</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-full bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center text-white">
                  <User className="w-5 h-5" />
                </div>
                <div className="text-left">
                  <div className="font-medium text-foreground">Personal Information</div>
                  <div className="text-sm text-muted-foreground">Name, age, preferences</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Mail className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Email</div>
                  <div className="text-sm text-muted-foreground">user@example.com</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="flex items-center gap-3">
                <Phone className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Phone Number</div>
                  <div className="text-sm text-muted-foreground">Not set</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Notifications Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">NOTIFICATIONS</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <div className="px-5 py-4 flex items-center justify-between border-b border-border">
              <div className="flex items-center gap-3">
                <Bell className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Push Notifications</div>
                  <div className="text-sm text-muted-foreground">Enable all notifications</div>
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
                <div className="font-medium text-foreground">Intervention Alerts</div>
                <div className="text-sm text-muted-foreground">When device detects dysregulation</div>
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
                <div className="font-medium text-foreground">Device Alerts</div>
                <div className="text-sm text-muted-foreground">Battery, connection issues</div>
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
                <div className="font-medium text-foreground">Therapist Messages</div>
                <div className="text-sm text-muted-foreground">New messages from care team</div>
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
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">{t('settings.preferences')}</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button
              onClick={() => setShowLanguageSelector(!showLanguageSelector)}
              className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border"
            >
              <div className="flex items-center gap-3">
                <Globe className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">{t('settings.language')}</div>
                  <div className="text-sm text-muted-foreground">
                    {language === 'en' ? 'English (US)' : 'Türkçe'}
                  </div>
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
                    className={`w-full p-3 rounded-xl flex items-center justify-between transition-colors ${
                      language === 'en'
                        ? 'bg-primary text-primary-foreground'
                        : 'bg-background hover:bg-muted'
                    }`}
                  >
                    <span className="font-medium">English</span>
                    {language === 'en' && <Check className="w-5 h-5" />}
                  </button>
                  <button
                    onClick={() => {
                      setLanguage('tr');
                      setShowLanguageSelector(false);
                    }}
                    className={`w-full p-3 rounded-xl flex items-center justify-between transition-colors ${
                      language === 'tr'
                        ? 'bg-primary text-primary-foreground'
                        : 'bg-background hover:bg-muted'
                    }`}
                  >
                    <span className="font-medium">Türkçe</span>
                    {language === 'tr' && <Check className="w-5 h-5" />}
                  </button>
                </div>
              </div>
            )}

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="flex items-center gap-3">
                <Palette className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Appearance</div>
                  <div className="text-sm text-muted-foreground">Light mode</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Privacy & Security Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">PRIVACY & SECURITY</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Shield className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Privacy Settings</div>
                  <div className="text-sm text-muted-foreground">Data sharing, permissions</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <div className="px-5 py-4 flex items-center justify-between border-b border-border">
              <div className="flex items-center gap-3">
                <Eye className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Data Sharing</div>
                  <div className="text-sm text-muted-foreground">Share with therapists</div>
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
                  <div className="font-medium text-foreground">Change Password</div>
                  <div className="text-sm text-muted-foreground">Update your password</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <div className="px-5 py-4 flex items-center justify-between border-b border-border">
              <div className="flex items-center gap-3">
                <Fingerprint className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Biometric Authentication</div>
                  <div className="text-sm text-muted-foreground">Use Face ID or fingerprint</div>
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
                  <div className="font-medium text-foreground">Connected Devices</div>
                  <div className="text-sm text-muted-foreground">Manage trusted devices</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Data Management Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">DATA MANAGEMENT</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <Download className="w-5 h-5 text-[#4a7c9e]" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Export My Data</div>
                  <div className="text-sm text-muted-foreground">Download all your health data</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors">
              <div className="flex items-center gap-3">
                <Trash2 className="w-5 h-5 text-destructive" />
                <div className="text-left">
                  <div className="font-medium text-destructive">Delete All Data</div>
                  <div className="text-sm text-muted-foreground">Permanently remove your data</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        {/* Account Section */}
        <div>
          <h2 className="text-sm font-semibold text-muted-foreground mb-3 px-1">ACCOUNT</h2>
          <div className="bg-card rounded-2xl border border-border overflow-hidden">
            <button className="w-full px-5 py-4 flex items-center justify-between hover:bg-muted/30 transition-colors border-b border-border">
              <div className="flex items-center gap-3">
                <User className="w-5 h-5 text-muted-foreground" />
                <div className="text-left">
                  <div className="font-medium text-foreground">Account Type</div>
                  <div className="text-sm text-muted-foreground">Patient</div>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>

            <button className="w-full px-5 py-4 flex items-center gap-3 hover:bg-destructive/5 transition-colors">
              <LogOut className="w-5 h-5 text-destructive" />
              <div className="font-medium text-destructive">Log Out</div>
            </button>
          </div>
        </div>

        {/* App Info */}
        <div className="pt-4 pb-2">
          <div className="text-center space-y-1">
            <p className="text-sm text-muted-foreground">Sensory Wristband App</p>
            <p className="text-xs text-muted-foreground">Version 1.2.0</p>
            <div className="flex items-center justify-center gap-4 pt-2">
              <button className="text-xs text-primary hover:underline">Privacy Policy</button>
              <span className="text-muted-foreground">•</span>
              <button className="text-xs text-primary hover:underline">Terms of Service</button>
              <span className="text-muted-foreground">•</span>
              <button className="text-xs text-primary hover:underline">Help</button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
