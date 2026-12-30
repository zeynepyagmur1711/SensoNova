import { useState } from 'react';
import { motion } from 'motion/react';
import { Phone, User, UserCheck, Power, HelpCircle, AlertCircle, CheckCircle, Shield } from 'lucide-react';

interface SafetySupportScreenProps {
  onBack?: () => void;
}

export function SafetySupportScreen({ onBack }: SafetySupportScreenProps) {
  const [showTroubleshooting, setShowTroubleshooting] = useState(false);

  const troubleshootingTips = [
    {
      issue: 'Device not responding',
      solution: 'Press and hold the power button for 5 seconds to restart the device.',
    },
    {
      issue: 'Sensors not reading',
      solution: 'Ensure the device is worn correctly and the sensors are in contact with your skin.',
    },
    {
      issue: 'Vibration not working',
      solution: 'Check the device battery level and intensity settings in the app.',
    },
    {
      issue: 'App not connecting',
      solution: 'Enable Bluetooth on your phone and ensure the device is powered on.',
    },
  ];

  return (
    <div className="min-h-screen bg-background pb-24">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <div className="flex items-center gap-3 mb-2">
          <Shield className="w-8 h-8" />
          <h1 className="text-2xl font-bold">Safety & Support</h1>
        </div>
        <p className="text-white/80 text-sm">You're not alone—help is available</p>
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
              <h3 className="font-semibold text-foreground mb-1">You're Safe</h3>
              <p className="text-sm text-foreground/80 leading-relaxed">
                If something doesn't feel right or you need support, use the options below to reach out. Your wellbeing matters.
              </p>
            </div>
          </div>
        </motion.div>

        {/* Emergency Contact Options */}
        <div className="space-y-3">
          <h3 className="font-semibold text-foreground">Get Help</h3>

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
                <h4 className="text-lg font-bold mb-1">I Need Help Right Now</h4>
                <p className="text-sm text-white/80">Contact emergency services</p>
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
                <h4 className="text-lg font-bold text-foreground mb-1">Notify My Caregiver</h4>
                <p className="text-sm text-muted-foreground">Send alert to your designated caregiver</p>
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
                <h4 className="text-lg font-bold text-foreground mb-1">Contact My Therapist</h4>
                <p className="text-sm text-muted-foreground">Request a check-in or appointment</p>
              </div>
            </div>
          </motion.button>
        </div>

        {/* Device Controls */}
        <div className="space-y-3 pt-4">
          <h3 className="font-semibold text-foreground">Device Controls</h3>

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
                <h4 className="text-lg font-bold text-foreground mb-1">Stop All Interventions</h4>
                <p className="text-sm text-muted-foreground">Immediately halt all device activity</p>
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
                <h4 className="text-lg font-bold text-foreground mb-1">Troubleshooting Tips</h4>
                <p className="text-sm text-muted-foreground">Common issues and solutions</p>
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
          <h3 className="font-semibold text-foreground mb-3">Crisis Resources</h3>
          <div className="space-y-3 text-sm">
            <div>
              <div className="font-medium text-foreground mb-1">National Crisis Hotline</div>
              <a href="tel:988" className="text-primary hover:underline">988 - Available 24/7</a>
            </div>
            <div>
              <div className="font-medium text-foreground mb-1">Crisis Text Line</div>
              <div className="text-muted-foreground">Text HOME to <span className="text-primary">741741</span></div>
            </div>
            <div>
              <div className="font-medium text-foreground mb-1">Emergency Services</div>
              <a href="tel:911" className="text-primary hover:underline">911</a>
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
            Your wellbeing matters. Don't hesitate to reach out—support is always available, and you deserve to feel safe and cared for.
          </p>
        </motion.div>
      </div>
    </div>
  );
}
