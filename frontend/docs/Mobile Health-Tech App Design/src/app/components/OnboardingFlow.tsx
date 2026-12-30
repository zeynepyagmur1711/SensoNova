import { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { Waves, Activity, Brain, Sparkles } from 'lucide-react';

interface OnboardingFlowProps {
  onComplete: () => void;
}

export function OnboardingFlow({ onComplete }: OnboardingFlowProps) {
  const [currentStep, setCurrentStep] = useState(0);

  const screens = [
    {
      icon: <Waves className="w-16 h-16" strokeWidth={1.5} />,
      iconBg: 'from-[#4a7c9e] to-[#6bb6a0]',
      title: 'Welcome to Sensory Wristband',
      description: 'Your personal sensory regulation companion, designed with care by occupational therapy experts.',
    },
    {
      icon: <Activity className="w-16 h-16" strokeWidth={1.5} />,
      iconBg: 'from-[#6bb6a0] to-[#7fa3bc]',
      title: 'Continuous Monitoring',
      description: 'Your wristband tracks muscle activity, heart rate, and movement patterns throughout the day to learn your unique baseline.',
    },
    {
      icon: <Brain className="w-16 h-16" strokeWidth={1.5} />,
      iconBg: 'from-[#9b89c9] to-[#a8c5da]',
      title: 'Smart Detection',
      description: 'We recognize patterns like repetitive movements, tremors, or signs of dysregulation—and alert you when support may help.',
    },
    {
      icon: <Sparkles className="w-16 h-16" strokeWidth={1.5} />,
      iconBg: 'from-[#7fa3bc] to-[#4a7c9e]',
      title: 'Personalized Support',
      description: 'Receive gentle interventions like deep pressure or calming vibration, automatically adapted to your needs.',
    },
  ];

  const handleNext = () => {
    if (currentStep < screens.length - 1) {
      setCurrentStep(currentStep + 1);
    } else {
      onComplete();
    }
  };

  const handleSkip = () => {
    onComplete();
  };

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-gradient-to-b from-[#f8f9fb] to-[#e8f1f8] flex flex-col">
      {/* Skip Button */}
      <div className="flex justify-end p-4">
        <button
          onClick={handleSkip}
          className="text-sm text-muted-foreground px-4 py-2 rounded-lg hover:bg-white/50 transition-colors"
        >
          Skip
        </button>
      </div>

      {/* Content Area */}
      <div className="flex-1 flex flex-col items-center justify-center px-8 pb-8">
        <AnimatePresence mode="wait">
          <motion.div
            key={currentStep}
            initial={{ opacity: 0, x: 20 }}
            animate={{ opacity: 1, x: 0 }}
            exit={{ opacity: 0, x: -20 }}
            transition={{ duration: 0.4, ease: 'easeInOut' }}
            className="flex flex-col items-center text-center"
          >
            {/* Illustration */}
            <motion.div
              initial={{ scale: 0.8, opacity: 0 }}
              animate={{ scale: 1, opacity: 1 }}
              transition={{ delay: 0.1, duration: 0.5 }}
              className="mb-12"
            >
              <div
                className={`relative w-32 h-32 rounded-3xl bg-gradient-to-br ${screens[currentStep].iconBg} flex items-center justify-center shadow-lg`}
              >
                <div className="text-white">
                  {screens[currentStep].icon}
                </div>

                {/* Decorative Rings */}
                <motion.div
                  initial={{ scale: 0.9, opacity: 0 }}
                  animate={{ scale: 1, opacity: 1 }}
                  transition={{ delay: 0.2, duration: 0.5 }}
                  className="absolute inset-0 rounded-3xl border-4 border-white/20"
                />

                <motion.div
                  animate={{
                    scale: [1, 1.1, 1],
                    opacity: [0.2, 0, 0.2],
                  }}
                  transition={{
                    duration: 2,
                    repeat: Infinity,
                    ease: 'easeInOut',
                  }}
                  className="absolute inset-0 -m-4 rounded-3xl bg-white/30"
                />
              </div>
            </motion.div>

            {/* Title */}
            <motion.h2
              initial={{ y: 10, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 0.2, duration: 0.5 }}
              className="text-2xl text-[#1a1d2e] mb-4 px-4"
            >
              {screens[currentStep].title}
            </motion.h2>

            {/* Description */}
            <motion.p
              initial={{ y: 10, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 0.3, duration: 0.5 }}
              className="text-[#6b7280] leading-relaxed max-w-sm px-4"
            >
              {screens[currentStep].description}
            </motion.p>
          </motion.div>
        </AnimatePresence>
      </div>

      {/* Bottom Section */}
      <div className="px-8 pb-12 space-y-6">
        {/* Progress Indicators */}
        <div className="flex justify-center gap-2">
          {screens.map((_, index) => (
            <motion.div
              key={index}
              initial={false}
              animate={{
                width: currentStep === index ? 32 : 8,
                backgroundColor:
                  currentStep === index
                    ? 'var(--chart-1)'
                    : currentStep > index
                    ? 'var(--chart-2)'
                    : 'var(--border)',
              }}
              transition={{ duration: 0.3 }}
              className="h-2 rounded-full"
            />
          ))}
        </div>

        {/* Next Button */}
        <motion.button
          whileTap={{ scale: 0.98 }}
          onClick={handleNext}
          className="w-full py-4 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-2xl shadow-lg"
        >
          {currentStep < screens.length - 1 ? 'Continue' : 'Get Started'}
        </motion.button>
      </div>
    </div>
  );
}
