import { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { Waves, Vibrate, Wind, Coffee, AlertCircle, CheckCircle, X } from 'lucide-react';
import { useLanguage } from '../contexts/LanguageContext';

interface ManualSupportScreenProps {
  onBack?: () => void;
}

type SupportType = 'vibration' | 'pressure' | 'breathing' | 'break' | 'help';

export function ManualSupportScreen({ onBack }: ManualSupportScreenProps) {
  const { t } = useLanguage();
  const [activeSupport, setActiveSupport] = useState<SupportType | null>(null);
  const [breathingPhase, setBreathingPhase] = useState<'inhale' | 'hold' | 'exhale'>('inhale');
  const [breathingCount, setBreathingCount] = useState(0);

  const supportOptions = [
    {
      id: 'vibration' as const,
      icon: <Vibrate className="w-8 h-8" />,
      label: t('support.calmingVibration'),
      description: '3 ' + (t('language.title').includes('Türkçe') ? 'dakika' : 'min'),
      color: 'from-[#9b89c9] to-[#a8c5da]',
      duration: 3,
    },
    {
      id: 'pressure' as const,
      icon: <Waves className="w-8 h-8" />,
      label: t('support.pressureSupport'),
      description: '5 ' + (t('language.title').includes('Türkçe') ? 'dakika' : 'min'),
      color: 'from-[#4a7c9e] to-[#6bb6a0]',
      duration: 5,
    },
    {
      id: 'breathing' as const,
      icon: <Wind className="w-8 h-8" />,
      label: t('support.breathingGuide'),
      description: '5 ' + (t('language.title').includes('Türkçe') ? 'tur' : 'rounds'),
      color: 'from-[#6bb6a0] to-[#7fa3bc]',
      duration: 0,
    },
    {
      id: 'break' as const,
      icon: <Coffee className="w-8 h-8" />,
      label: t('support.sensoryBreak'),
      description: t('language.title').includes('Türkçe') ? 'Ara vermek için' : 'Take a moment',
      color: 'from-[#7fa3bc] to-[#9b89c9]',
      duration: 0,
    },
  ];

  const handleSupportSelect = (type: SupportType) => {
    if (type === 'help') {
      // Handle emergency help request
      return;
    }

    setActiveSupport(type);

    if (type === 'breathing') {
      startBreathingExercise();
    } else if (type === 'break') {
      // Sensory break is just a reminder, no active intervention
    } else {
      // Auto-stop vibration/pressure after duration
      const option = supportOptions.find(o => o.id === type);
      if (option && option.duration > 0) {
        setTimeout(() => {
          setActiveSupport(null);
        }, option.duration * 60 * 1000);
      }
    }
  };

  const handleStop = () => {
    setActiveSupport(null);
    setBreathingCount(0);
  };

  const startBreathingExercise = () => {
    setBreathingCount(0);
    setBreathingPhase('inhale');
    cycleBreathing();
  };

  const cycleBreathing = () => {
    const cycle = () => {
      setBreathingPhase('inhale');
      setTimeout(() => {
        setBreathingPhase('hold');
        setTimeout(() => {
          setBreathingPhase('exhale');
          setTimeout(() => {
            setBreathingCount(prev => prev + 1);
            if (breathingCount < 5) {
              cycle();
            } else {
              setActiveSupport(null);
              setBreathingCount(0);
            }
          }, 4000);
        }, 2000);
      }, 4000);
    };
    cycle();
  };

  const breathingText = {
    inhale: t('support.breatheIn'),
    hold: t('support.hold'),
    exhale: t('support.breatheOut'),
  };

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.4 }}
        >
          <h1 className="text-2xl text-foreground">{t('support.title')}</h1>
          <p className="text-sm text-muted-foreground">{t('support.subtitle')}</p>
        </motion.div>
      </div>

      <AnimatePresence mode="wait">
        {/* No Active Support - Show Options */}
        {!activeSupport && (
          <motion.div
            key="options"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 0.3 }}
            className="flex-1 overflow-y-auto px-6 pb-6 space-y-4"
          >
            {/* Support Options */}
            <div className="space-y-3">
              {supportOptions.map((option, idx) => (
                <motion.button
                  key={option.id}
                  initial={{ opacity: 0, y: 10 }}
                  animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: idx * 0.1, duration: 0.4 }}
                  whileTap={{ scale: 0.98 }}
                  onClick={() => handleSupportSelect(option.id)}
                  className={`w-full bg-gradient-to-r ${option.color} rounded-2xl p-6 text-white shadow-lg active:shadow-md transition-shadow`}
                >
                  <div className="flex items-center gap-4">
                    <div className="w-16 h-16 rounded-2xl bg-white/20 flex items-center justify-center flex-shrink-0">
                      {option.icon}
                    </div>
                    <div className="flex-1 text-left">
                      <h3 className="text-lg font-medium mb-1">{option.label}</h3>
                      <p className="text-sm opacity-90">{option.description}</p>
                      {option.duration > 0 && (
                        <p className="text-xs opacity-75 mt-1">{option.duration} minutes</p>
                      )}
                    </div>
                  </div>
                </motion.button>
              ))}
            </div>

            {/* Emergency Help Button */}
            <motion.button
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.4, duration: 0.4 }}
              whileTap={{ scale: 0.98 }}
              onClick={() => handleSupportSelect('help')}
              className="w-full bg-gradient-to-r from-[#e74c3c] to-[#d4183d] rounded-2xl p-6 text-white shadow-lg active:shadow-md transition-shadow border-2 border-white/20"
            >
              <div className="flex items-center gap-4">
                <div className="w-16 h-16 rounded-2xl bg-white/20 flex items-center justify-center flex-shrink-0">
                  <AlertCircle className="w-8 h-8" />
                </div>
                <div className="flex-1 text-left">
                  <h3 className="text-lg font-medium mb-1">I Need Help</h3>
                  <p className="text-sm opacity-90">Alert your caregiver or support person</p>
                </div>
              </div>
            </motion.button>

            {/* Reassurance Message */}
            <motion.div
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.5, duration: 0.4 }}
              className="bg-gradient-to-br from-[#4a7c9e]/10 to-[#6bb6a0]/10 rounded-2xl p-5 border border-[var(--chart-1)]/20 text-center"
            >
              <p className="text-sm text-muted-foreground leading-relaxed">
                You're taking care of yourself. Choose any option above, or simply take your time. You're safe.
              </p>
            </motion.div>
          </motion.div>
        )}

        {/* Active Support - Vibration */}
        {activeSupport === 'vibration' && (
          <motion.div
            key="vibration"
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            transition={{ duration: 0.3 }}
            className="flex-1 flex flex-col items-center justify-center px-6 pb-6"
          >
            <div className="w-full max-w-xs space-y-8 text-center">
              <motion.div
                animate={{
                  scale: [1, 1.05, 1],
                  opacity: [0.8, 1, 0.8],
                }}
                transition={{
                  duration: 2,
                  repeat: Infinity,
                  ease: 'easeInOut',
                }}
                className="w-32 h-32 mx-auto rounded-full bg-gradient-to-br from-[#9b89c9] to-[#a8c5da] flex items-center justify-center shadow-2xl"
              >
                <Vibrate className="w-16 h-16 text-white" />
              </motion.div>

              <div>
                <h2 className="text-2xl text-foreground mb-2">Calming Vibration</h2>
                <p className="text-muted-foreground">Feel the gentle rhythm</p>
              </div>

              <motion.div
                initial={{ width: '100%' }}
                animate={{ width: '0%' }}
                transition={{ duration: 180, ease: 'linear' }}
                className="h-2 bg-gradient-to-r from-[#9b89c9] to-[#a8c5da] rounded-full"
              />

              <button
                onClick={handleStop}
                className="w-full py-4 px-6 bg-secondary text-secondary-foreground rounded-2xl"
              >
                Stop
              </button>
            </div>
          </motion.div>
        )}

        {/* Active Support - Pressure */}
        {activeSupport === 'pressure' && (
          <motion.div
            key="pressure"
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            transition={{ duration: 0.3 }}
            className="flex-1 flex flex-col items-center justify-center px-6 pb-6"
          >
            <div className="w-full max-w-xs space-y-8 text-center">
              <motion.div
                animate={{
                  scale: [1, 0.95, 1],
                }}
                transition={{
                  duration: 3,
                  repeat: Infinity,
                  ease: 'easeInOut',
                }}
                className="w-32 h-32 mx-auto rounded-full bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center shadow-2xl"
              >
                <Waves className="w-16 h-16 text-white" />
              </motion.div>

              <div>
                <h2 className="text-2xl text-foreground mb-2">Deep Pressure</h2>
                <p className="text-muted-foreground">Grounding and calming</p>
              </div>

              <motion.div
                initial={{ width: '100%' }}
                animate={{ width: '0%' }}
                transition={{ duration: 300, ease: 'linear' }}
                className="h-2 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] rounded-full"
              />

              <button
                onClick={handleStop}
                className="w-full py-4 px-6 bg-secondary text-secondary-foreground rounded-2xl"
              >
                Stop
              </button>
            </div>
          </motion.div>
        )}

        {/* Active Support - Breathing */}
        {activeSupport === 'breathing' && (
          <motion.div
            key="breathing"
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            transition={{ duration: 0.3 }}
            className="flex-1 flex flex-col items-center justify-center px-6 pb-6"
          >
            <div className="w-full max-w-xs space-y-8 text-center">
              <motion.div
                animate={{
                  scale: breathingPhase === 'inhale' ? 1.3 : breathingPhase === 'hold' ? 1.3 : 1,
                }}
                transition={{
                  duration: breathingPhase === 'inhale' ? 4 : breathingPhase === 'hold' ? 0 : 4,
                  ease: 'easeInOut',
                }}
                className="w-32 h-32 mx-auto rounded-full bg-gradient-to-br from-[#6bb6a0] to-[#7fa3bc] flex items-center justify-center shadow-2xl"
              >
                <Wind className="w-16 h-16 text-white" />
              </motion.div>

              <div>
                <h2 className="text-3xl text-foreground mb-2">{breathingText[breathingPhase]}</h2>
                <p className="text-muted-foreground">Round {breathingCount + 1} of 5</p>
              </div>

              <button
                onClick={handleStop}
                className="w-full py-4 px-6 bg-secondary text-secondary-foreground rounded-2xl"
              >
                Stop
              </button>
            </div>
          </motion.div>
        )}

        {/* Active Support - Sensory Break */}
        {activeSupport === 'break' && (
          <motion.div
            key="break"
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            transition={{ duration: 0.3 }}
            className="flex-1 flex flex-col items-center justify-center px-6 pb-6"
          >
            <div className="w-full max-w-xs space-y-8 text-center">
              <div className="w-32 h-32 mx-auto rounded-full bg-gradient-to-br from-[#7fa3bc] to-[#9b89c9] flex items-center justify-center shadow-2xl">
                <Coffee className="w-16 h-16 text-white" />
              </div>

              <div>
                <h2 className="text-2xl text-foreground mb-4">Take a Sensory Break</h2>
                <div className="space-y-3 text-left bg-card rounded-2xl p-5 border border-border">
                  {[
                    'Find a quiet, comfortable space',
                    'Dim the lights if possible',
                    'Remove your wristband if needed',
                    'Take slow, deep breaths',
                    'Return when you feel ready',
                  ].map((step, idx) => (
                    <div key={idx} className="flex items-start gap-2">
                      <CheckCircle className="w-4 h-4 text-[var(--success)] mt-0.5 flex-shrink-0" />
                      <span className="text-sm text-muted-foreground">{step}</span>
                    </div>
                  ))}
                </div>
              </div>

              <button
                onClick={handleStop}
                className="w-full py-4 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-2xl"
              >
                I'm Ready to Continue
              </button>
            </div>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
