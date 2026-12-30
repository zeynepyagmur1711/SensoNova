import { useState, useEffect } from "react";
import {
  Activity,
  User,
  ChevronRight,
  TrendingUp,
  Heart,
  Bell,
  MessageSquare,
  Calendar,
  Settings,
  Smartphone,
  Shield,
} from "lucide-react";
import { motion } from "motion/react";
import {
  LanguageProvider,
  useLanguage,
} from "./contexts/LanguageContext";
import { BottomNav } from "./components/BottomNav";
import { SplashScreen } from "./components/SplashScreen";
import { OnboardingFlow } from "./components/OnboardingFlow";
import { AuthScreen } from "./components/AuthScreen";
import { ProfileSetupScreen } from "./components/ProfileSetupScreen";
import { BaselineCollectionScreen } from "./components/BaselineCollectionScreen";
import { DevicePairingScreen } from "./components/DevicePairingScreen";
import { DashboardView } from "./components/DashboardView";
import { LiveStatusScreen } from "./components/LiveStatusScreen";
import { SensorMonitoringScreen } from "./components/SensorMonitoringScreen";
import { InterventionHistoryScreen } from "./components/InterventionHistoryScreen";
import { ProgressTrackingScreen } from "./components/ProgressTrackingScreen";
import { EventDetailScreen } from "./components/EventDetailScreen";
import { ManualSupportScreen } from "./components/ManualSupportScreen";
import { NotificationsScreen } from "./components/NotificationsScreen";
import { MessagesListScreen } from "./components/MessagesListScreen";
import { ConversationScreen } from "./components/ConversationScreen";
import AppointmentsScreen from "./components/AppointmentsScreen";
import SettingsScreen from "./components/SettingsScreen";
import DeviceSettingsScreen from "./components/DeviceSettingsScreen";
import SafetySupportScreen from "./components/SafetySupportScreen";
import LanguageSelectionScreen from "./components/LanguageSelectionScreen";
// Turkish versions
import { DashboardViewTR } from "./components/tr/DashboardViewTR";
import { LiveStatusScreenTR } from "./components/tr/LiveStatusScreenTR";
import { ManualSupportScreenTR } from "./components/tr/ManualSupportScreenTR";
import SafetySupportScreenTR from "./components/tr/SafetySupportScreenTR";
import SettingsScreenTR from "./components/tr/SettingsScreenTR";
import { NotificationsScreenTR } from "./components/tr/NotificationsScreenTR";
// Refined clinical versions (English)
import { RefinedDashboard } from "./components/refined/RefinedDashboard";
import { RefinedLiveMonitoring } from "./components/refined/RefinedLiveMonitoring";
import { RefinedLiveMonitoringTR } from "./components/refined/RefinedLiveMonitoringTR";
import { RefinedInterventionHistory } from "./components/refined/RefinedInterventionHistory";
import { RefinedInterventionHistoryTR } from "./components/refined/RefinedInterventionHistoryTR";
import { ClinicalDashboard } from "./components/refined/ClinicalDashboard";
import { ClinicalDashboardTR } from "./components/refined/ClinicalDashboardTR";
import { BaselineCollectionScreen as RefinedBaselineCollection } from "./components/refined/BaselineCollectionScreen";
import { BaselineCollectionScreenTR as RefinedBaselineCollectionTR } from "./components/refined/BaselineCollectionScreenTR";
import { SensorMonitoringScreen as RefinedSensorMonitoring } from "./components/refined/SensorMonitoringScreen";
import { SensorMonitoringScreenTR as RefinedSensorMonitoringTR } from "./components/refined/SensorMonitoringScreenTR";
import { ProgressTrackingScreen as RefinedProgressTracking } from "./components/refined/ProgressTrackingScreen";
import { ProgressTrackingScreenTR as RefinedProgressTrackingTR } from "./components/refined/ProgressTrackingScreenTR";
import { SafetySupportScreen as RefinedSafetySupport } from "./components/refined/SafetySupportScreen";
import { SafetySupportScreenTR as RefinedSafetySupportTR } from "./components/refined/SafetySupportScreenTR";

function AppContent() {
  const { language } = useLanguage();
  const [languageSelected, setLanguageSelected] =
    useState(false);
  const [showOnboarding, setShowOnboarding] = useState(true);
  const [showAuth, setShowAuth] = useState(false);
  const [showProfileSetup, setShowProfileSetup] =
    useState(false);
  const [showBaselineSetup, setShowBaselineSetup] =
    useState(false);
  const [showSplash, setShowSplash] = useState(false);
  const [showBaselineScreen, setShowBaselineScreen] =
    useState(false);
  const [showDevicePairing, setShowDevicePairing] =
    useState(false);
  const [showLiveStatus, setShowLiveStatus] = useState(false);
  const [showSensorMonitoring, setShowSensorMonitoring] =
    useState(false);
  const [showProgressTracking, setShowProgressTracking] =
    useState(false);
  const [showEventDetail, setShowEventDetail] = useState(false);
  const [showManualSupport, setShowManualSupport] =
    useState(false);
  const [showNotifications, setShowNotifications] =
    useState(false);
  const [showMessagesList, setShowMessagesList] =
    useState(false);
  const [showConversation, setShowConversation] =
    useState(false);
  const [showAppointments, setShowAppointments] =
    useState(false);
  const [showSettings, setShowSettings] = useState(false);
  const [showDeviceSettings, setShowDeviceSettings] =
    useState(false);
  const [showSafetySupport, setShowSafetySupport] =
    useState(false);
  const [activeView, setActiveView] = useState<
    "dashboard" | "history" | "profile"
  >("dashboard");
  const [deviceConnected, setDeviceConnected] = useState(true);
  const [currentStatus, setCurrentStatus] = useState<
    "stable" | "alert" | "intervention"
  >("stable");

  // Check if language was previously selected
  useEffect(() => {
    const savedLanguage = localStorage.getItem("app-language");
    if (savedLanguage) {
      setLanguageSelected(true);
    }
  }, []);

  // Handle language selection completion
  const handleLanguageSelection = (language: "en" | "tr") => {
    localStorage.setItem("app-language", language);
    setLanguageSelected(true);
  };

  // Handle onboarding completion
  const handleOnboardingComplete = () => {
    setShowOnboarding(false);
    setShowAuth(true);
  };

  // Handle auth completion
  const handleAuthComplete = () => {
    setShowAuth(false);
    setShowProfileSetup(true);
  };

  // Handle profile setup completion - goes to baseline setup
  const handleProfileSetupComplete = () => {
    setShowProfileSetup(false);
    setShowBaselineSetup(true);
  };

  // Handle baseline setup completion - goes to splash then dashboard
  const handleBaselineSetupComplete = () => {
    setShowBaselineSetup(false);
    setShowSplash(true);
  };

  // Handle navigation from dashboard quick actions
  const handleDashboardNavigate = (screen: string) => {
    switch (screen) {
      case "device-pairing":
        setShowDevicePairing(true);
        break;
      case "live":
        setShowLiveStatus(true);
        break;
      case "history":
        setActiveView("history");
        break;
      case "progress":
        setShowProgressTracking(true);
        break;
      case "alerts":
        setShowNotifications(true);
        break;
      case "settings":
        setActiveView("profile");
        break;
    }
  };

  // Hide splash screen after delay
  useEffect(() => {
    if (showSplash) {
      const timer = setTimeout(() => {
        setShowSplash(false);
      }, 3000);

      return () => clearTimeout(timer);
    }
  }, [showSplash]);

  // Show language selection (first time only)
  if (!languageSelected) {
    return (
      <LanguageSelectionScreen
        onComplete={handleLanguageSelection}
      />
    );
  }

  // Show onboarding flow
  if (showOnboarding) {
    return (
      <OnboardingFlow onComplete={handleOnboardingComplete} />
    );
  }

  // Show auth screen
  if (showAuth) {
    return <AuthScreen onComplete={handleAuthComplete} />;
  }

  // Show profile setup
  if (showProfileSetup) {
    return (
      <ProfileSetupScreen
        onComplete={handleProfileSetupComplete}
      />
    );
  }

  // Show baseline setup (initial setup flow after profile)
  if (showBaselineSetup) {
    return language === "tr" ? (
      <RefinedBaselineCollectionTR
        onComplete={handleBaselineSetupComplete}
      />
    ) : (
      <RefinedBaselineCollection
        onComplete={handleBaselineSetupComplete}
      />
    );
  }

  // Show splash screen
  if (showSplash) {
    return <SplashScreen />;
  }

  // Show baseline screen (accessed from profile view - with back button)
  if (showBaselineScreen) {
    return language === "tr" ? (
      <div className="h-screen w-full max-w-md mx-auto bg-background">
        <div className="absolute top-6 left-6 z-10">
          <button
            onClick={() => setShowBaselineScreen(false)}
            className="text-white/90 hover:text-white transition-colors"
          >
            ← Geri
          </button>
        </div>
        <RefinedBaselineCollectionTR />
      </div>
    ) : (
      <div className="h-screen w-full max-w-md mx-auto bg-background">
        <div className="absolute top-6 left-6 z-10">
          <button
            onClick={() => setShowBaselineScreen(false)}
            className="text-white/90 hover:text-white transition-colors"
          >
            ← Back
          </button>
        </div>
        <RefinedBaselineCollection />
      </div>
    );
  }

  // Show device pairing screen
  if (showDevicePairing) {
    return (
      <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
        <div className="px-4 pt-6 pb-2 flex items-center">
          <button
            onClick={() => setShowDevicePairing(false)}
            className="text-primary hover:text-primary/80 transition-colors"
          >
            ← Back
          </button>
        </div>
        <div className="flex-1 overflow-hidden">
          <DevicePairingScreen />
        </div>
      </div>
    );
  }

  // Show live status screen
  if (showLiveStatus) {
    return language === "tr" ? (
      <RefinedLiveMonitoringTR
        onBack={() => setShowLiveStatus(false)}
      />
    ) : (
      <RefinedLiveMonitoring
        onBack={() => setShowLiveStatus(false)}
      />
    );
  }

  // Show sensor monitoring screen
  if (showSensorMonitoring) {
    return language === "tr" ? (
      <div className="h-screen w-full max-w-md mx-auto bg-background">
        <div className="absolute top-6 left-6 z-10">
          <button
            onClick={() => setShowSensorMonitoring(false)}
            className="text-white/90 hover:text-white transition-colors"
          >
            ← Geri
          </button>
        </div>
        <RefinedSensorMonitoringTR />
      </div>
    ) : (
      <div className="h-screen w-full max-w-md mx-auto bg-background">
        <div className="absolute top-6 left-6 z-10">
          <button
            onClick={() => setShowSensorMonitoring(false)}
            className="text-white/90 hover:text-white transition-colors"
          >
            ← Back
          </button>
        </div>
        <RefinedSensorMonitoring />
      </div>
    );
  }

  // Show progress tracking screen
  if (showProgressTracking) {
    return language === "tr" ? (
      <div className="h-screen w-full max-w-md mx-auto bg-background">
        <div className="absolute top-6 left-6 z-10">
          <button
            onClick={() => setShowProgressTracking(false)}
            className="text-white/90 hover:text-white transition-colors"
          >
            ← Geri
          </button>
        </div>
        <RefinedProgressTrackingTR />
      </div>
    ) : (
      <div className="h-screen w-full max-w-md mx-auto bg-background">
        <div className="absolute top-6 left-6 z-10">
          <button
            onClick={() => setShowProgressTracking(false)}
            className="text-white/90 hover:text-white transition-colors"
          >
            ← Back
          </button>
        </div>
        <RefinedProgressTracking />
      </div>
    );
  }

  // Show event detail screen
  if (showEventDetail) {
    return (
      <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
        <div className="px-4 pt-6 pb-2 flex items-center">
          <button
            onClick={() => setShowEventDetail(false)}
            className="text-primary hover:text-primary/80 transition-colors"
          >
            ← Back
          </button>
        </div>
        <div className="flex-1 overflow-hidden">
          <EventDetailScreen />
        </div>
      </div>
    );
  }

  // Show manual support screen
  if (showManualSupport) {
    return language === "tr" ? (
      <ManualSupportScreenTR
        onBack={() => setShowManualSupport(false)}
      />
    ) : (
      <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
        <div className="px-4 pt-6 pb-2 flex items-center">
          <button
            onClick={() => setShowManualSupport(false)}
            className="text-primary hover:text-primary/80 transition-colors"
          >
            ← Back
          </button>
        </div>
        <div className="flex-1 overflow-hidden">
          <ManualSupportScreen />
        </div>
      </div>
    );
  }

  // Show notifications screen
  if (showNotifications) {
    return language === "tr" ? (
      <NotificationsScreenTR
        onBack={() => setShowNotifications(false)}
      />
    ) : (
      <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
        <div className="px-4 pt-6 pb-2 flex items-center">
          <button
            onClick={() => setShowNotifications(false)}
            className="text-primary hover:text-primary/80 transition-colors"
          >
            ← Back
          </button>
        </div>
        <div className="flex-1 overflow-hidden">
          <NotificationsScreen />
        </div>
      </div>
    );
  }

  // Show messages list
  if (showMessagesList) {
    return (
      <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
        <div className="px-4 pt-6 pb-2 flex items-center">
          <button
            onClick={() => setShowMessagesList(false)}
            className="text-primary hover:text-primary/80 transition-colors"
          >
            ← Back
          </button>
        </div>
        <div className="flex-1 overflow-hidden">
          <MessagesListScreen
            onConversationSelect={(id) => {
              setShowConversation(true);
              setShowMessagesList(false);
            }}
          />
        </div>
      </div>
    );
  }

  // Show conversation
  if (showConversation) {
    return (
      <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
        <div className="px-4 pt-6 pb-2 flex items-center">
          <button
            onClick={() => {
              setShowConversation(false);
              setShowMessagesList(true);
            }}
            className="text-primary hover:text-primary/80 transition-colors"
          >
            ← Back
          </button>
        </div>
        <div className="flex-1 overflow-hidden">
          <ConversationScreen />
        </div>
      </div>
    );
  }

  // Show appointments
  if (showAppointments) {
    return (
      <AppointmentsScreen
        onBack={() => setShowAppointments(false)}
      />
    );
  }

  // Show settings
  if (showSettings) {
    return language === "tr" ? (
      <SettingsScreenTR onBack={() => setShowSettings(false)} />
    ) : (
      <SettingsScreen onBack={() => setShowSettings(false)} />
    );
  }

  // Show device settings
  if (showDeviceSettings) {
    return (
      <DeviceSettingsScreen
        onBack={() => setShowDeviceSettings(false)}
      />
    );
  }

  // Show safety support
  if (showSafetySupport) {
    return language === "tr" ? (
      <div className="h-screen w-full max-w-md mx-auto bg-background">
        <div className="absolute top-6 left-6 z-10">
          <button
            onClick={() => setShowSafetySupport(false)}
            className="text-white/90 hover:text-white transition-colors"
          >
            ← Geri
          </button>
        </div>
        <RefinedSafetySupportTR />
      </div>
    ) : (
      <div className="h-screen w-full max-w-md mx-auto bg-background">
        <div className="absolute top-6 left-6 z-10">
          <button
            onClick={() => setShowSafetySupport(false)}
            className="text-white/90 hover:text-white transition-colors"
          >
            ← Back
          </button>
        </div>
        <RefinedSafetySupport />
      </div>
    );
  }

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-hidden">
      {/* Main Content Area with Safe Areas */}
      <div className="flex-1 overflow-y-auto pb-20">
        {activeView === "dashboard" &&
          (language === "tr" ? (
            <ClinicalDashboardTR
              onNavigate={handleDashboardNavigate}
            />
          ) : (
            <ClinicalDashboard
              onNavigate={handleDashboardNavigate}
            />
          ))}

        {activeView === "history" &&
          (language === "tr" ? (
            <RefinedInterventionHistoryTR
              onEventClick={(eventId) =>
                setShowEventDetail(true)
              }
            />
          ) : (
            <RefinedInterventionHistory
              onEventClick={(eventId) =>
                setShowEventDetail(true)
              }
            />
          ))}

        {activeView === "profile" && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ duration: 0.3 }}
            className="px-4 pt-6 pb-24 space-y-4"
          >
            <h1 className="text-foreground">Profile</h1>

            <div className="bg-card rounded-2xl p-5 border border-border space-y-4">
              <div className="flex items-center gap-4">
                <div className="w-16 h-16 rounded-full bg-secondary flex items-center justify-center">
                  <User className="w-8 h-8 text-primary" />
                </div>
                <div>
                  <h3 className="text-card-foreground">
                    User Profile
                  </h3>
                  <p className="text-sm text-muted-foreground">
                    Patient mode
                  </p>
                </div>
              </div>
            </div>

            <div className="space-y-3">
              <button
                onClick={() => setShowManualSupport(true)}
                className="w-full bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] rounded-2xl p-4 text-white shadow-lg"
              >
                <div className="flex items-center justify-between mb-2">
                  <h4 className="font-medium">
                    Request Support
                  </h4>
                  <ChevronRight className="w-5 h-5" />
                </div>
                <div className="flex items-center gap-2">
                  <Heart className="w-4 h-4" />
                  <span className="text-sm opacity-90">
                    Access manual interventions
                  </span>
                </div>
              </button>

              <button
                onClick={() => setShowSafetySupport(true)}
                className="w-full bg-gradient-to-r from-[#6bb6a0] to-[#4a7c9e] rounded-2xl p-4 text-white shadow-lg"
              >
                <div className="flex items-center justify-between mb-2">
                  <h4 className="font-medium">
                    Safety & Support
                  </h4>
                  <ChevronRight className="w-5 h-5" />
                </div>
                <div className="flex items-center gap-2">
                  <Shield className="w-4 h-4" />
                  <span className="text-sm opacity-90">
                    Get help or troubleshoot issues
                  </span>
                </div>
              </button>

              <button
                onClick={() => setShowNotifications(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Notifications
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="flex items-center gap-2">
                  <Bell className="w-4 h-4 text-[var(--info)]" />
                  <span className="text-sm text-muted-foreground">
                    3 unread updates
                  </span>
                </div>
              </button>

              <button
                onClick={() => setShowMessagesList(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Messages
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="flex items-center gap-2">
                  <MessageSquare className="w-4 h-4 text-[var(--chart-3)]" />
                  <span className="text-sm text-muted-foreground">
                    Secure care team chat
                  </span>
                </div>
              </button>

              <button
                onClick={() => setShowAppointments(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Appointments
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="flex items-center gap-2">
                  <Calendar className="w-4 h-4 text-[#9b89c9]" />
                  <span className="text-sm text-muted-foreground">
                    Next: Mon, Apr 14 at 2:00 PM
                  </span>
                </div>
              </button>

              <button
                onClick={() => setShowDevicePairing(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Device Connection
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="flex items-center gap-2">
                  <div className="w-2 h-2 rounded-full bg-[var(--success)]" />
                  <span className="text-sm text-muted-foreground">
                    Connected
                  </span>
                  <span className="text-sm text-foreground">
                    • Sensory Wristband
                  </span>
                </div>
              </button>

              <button
                onClick={() => setShowDeviceSettings(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Device Settings
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="flex items-center gap-2">
                  <Smartphone className="w-4 h-4 text-[#4a7c9e]" />
                  <span className="text-sm text-muted-foreground">
                    Calibration, interventions, sensors
                  </span>
                </div>
              </button>

              <button
                onClick={() => setShowSensorMonitoring(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Sensor Monitoring
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="flex items-center gap-2">
                  <Activity className="w-4 h-4 text-[var(--chart-1)]" />
                  <span className="text-sm text-muted-foreground">
                    View detailed sensor data
                  </span>
                </div>
              </button>

              <button
                onClick={() => setShowProgressTracking(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Progress Tracking
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="flex items-center gap-2">
                  <TrendingUp className="w-4 h-4 text-[var(--chart-2)]" />
                  <span className="text-sm text-muted-foreground">
                    View trends and insights
                  </span>
                </div>
              </button>

              <div className="bg-card rounded-2xl p-4 border border-border">
                <h4 className="text-card-foreground mb-3">
                  Device Settings
                </h4>
                <div className="space-y-3">
                  {[
                    {
                      label: "Auto interventions",
                      value: "On",
                    },
                    { label: "Sensitivity", value: "Medium" },
                    {
                      label: "Alert notifications",
                      value: "Enabled",
                    },
                  ].map((setting, idx) => (
                    <div
                      key={idx}
                      className="flex items-center justify-between"
                    >
                      <span className="text-sm text-muted-foreground">
                        {setting.label}
                      </span>
                      <span className="text-sm text-card-foreground">
                        {setting.value}
                      </span>
                    </div>
                  ))}
                </div>
              </div>

              <button
                onClick={() => setShowBaselineScreen(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Baseline Collection
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="space-y-2">
                  <div className="flex items-center justify-between">
                    <span className="text-sm text-muted-foreground">
                      Progress
                    </span>
                    <span className="text-sm text-card-foreground">
                      Day 2 of 3
                    </span>
                  </div>
                  <div className="h-2 bg-secondary rounded-full overflow-hidden">
                    <div
                      className="h-full bg-primary rounded-full"
                      style={{ width: "67%" }}
                    />
                  </div>
                </div>
              </button>

              <button
                onClick={() => setShowSettings(true)}
                className="w-full bg-card rounded-2xl p-4 border border-border text-left hover:bg-secondary transition-colors"
              >
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-card-foreground">
                    Settings
                  </h4>
                  <ChevronRight className="w-5 h-5 text-muted-foreground" />
                </div>
                <div className="flex items-center gap-2">
                  <Settings className="w-4 h-4 text-muted-foreground" />
                  <span className="text-sm text-muted-foreground">
                    Privacy, notifications, preferences
                  </span>
                </div>
              </button>

              <div className="bg-card rounded-2xl p-4 border border-border">
                <h4 className="text-card-foreground mb-3">
                  Caregiver Access
                </h4>
                <p className="text-sm text-muted-foreground">
                  Share real-time data with trusted caregivers
                </p>
                <button className="mt-3 w-full py-2 px-4 bg-secondary text-secondary-foreground rounded-xl">
                  Manage Access
                </button>
              </div>
            </div>
          </motion.div>
        )}
      </div>

      {/* Bottom Navigation */}
      <BottomNav
        activeView={activeView}
        onViewChange={setActiveView}
      />
    </div>
  );
}

export default function App() {
  return (
    <LanguageProvider>
      <AppContent />
    </LanguageProvider>
  );
}