import { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { Waves, Vibrate, Wind, Coffee, AlertCircle } from 'lucide-react';

interface ManualSupportScreenTRProps {
  onBack?: () => void;
}

type SupportType = 'vibration' | 'pressure' | 'breathing' | 'break' | 'help';

export function ManualSupportScreenTR({ onBack }: ManualSupportScreenTRProps) {
  const [activeSupport, setActiveSupport] = useState<SupportType | null>(null);
  const [breathingPhase, setBreathingPhase] = useState<'inhale' | 'hold' | 'exhale'>('inhale');

  const supportOptions = [
    {
      id: 'vibration' as const,
      icon: <Vibrate className="w-8 h-8" />,
      label: 'Sakinleştirici Titreşim',
      description: '3 dakika',
      color: 'from-[#9b89c9] to-[#a8c5da]',
    },
    {
      id: 'pressure' as const,
      icon: <Waves className="w-8 h-8" />,
      label: 'Basınç Desteği',
      description: '5 dakika',
      color: 'from-[#4a7c9e] to-[#6bb6a0]',
    },
    {
      id: 'breathing' as const,
      icon: <Wind className="w-8 h-8" />,
      label: 'Nefes Rehberi',
      description: '5 tur',
      color: 'from-[#6bb6a0] to-[#7fa3bc]',
    },
    {
      id: 'break' as const,
      icon: <Coffee className="w-8 h-8" />,
      label: 'Duyusal Ara',
      description: 'Ara vermek için',
      color: 'from-[#7fa3bc] to-[#9b89c9]',
    },
  ];

  const handleSupportSelect = (type: SupportType) => {
    if (type === 'help') {
      return;
    }
    setActiveSupport(type);
  };

  const handleStop = () => {
    setActiveSupport(null);
  };

  const breathingText = {
    inhale: 'Nefes Al',
    hold: 'Tut',
    exhale: 'Nefes Ver',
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
          <h1 className="text-2xl text-foreground">Manuel Destek</h1>
          <p className="text-sm text-muted-foreground">Sakinleştirici bir müdahale seçin</p>
        </motion.div>
      </div>

      <AnimatePresence mode="wait">
        {!activeSupport ? (
          <motion.div
            key="options"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="flex-1 px-6 pb-24 space-y-3 overflow-y-auto"
          >
            {supportOptions.map((option) => (
              <motion.button
                key={option.id}
                whileTap={{ scale: 0.98 }}
                onClick={() => handleSupportSelect(option.id)}
                className={`w-full bg-gradient-to-r ${option.color} rounded-2xl p-6 text-white shadow-lg hover:shadow-xl transition-all text-left`}
              >
                <div className="flex items-center gap-4">
                  <div className="w-16 h-16 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center flex-shrink-0">
                    {option.icon}
                  </div>
                  <div className="flex-1">
                    <h3 className="text-lg font-semibold mb-1">{option.label}</h3>
                    <p className="text-sm text-white/80">{option.description}</p>
                  </div>
                </div>
              </motion.button>
            ))}

            {/* Emergency Help */}
            <button
              onClick={() => handleSupportSelect('help')}
              className="w-full bg-gradient-to-r from-[#e8956f] to-[#d97757] rounded-2xl p-6 text-white shadow-lg hover:shadow-xl transition-all text-left"
            >
              <div className="flex items-center gap-4">
                <div className="w-16 h-16 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center flex-shrink-0">
                  <AlertCircle className="w-8 h-8" />
                </div>
                <div className="flex-1">
                  <h3 className="text-lg font-semibold mb-1">Yardıma İhtiyacım Var</h3>
                  <p className="text-sm text-white/80">Bakım ekibinizi uyarın</p>
                </div>
              </div>
            </button>

            {/* Reassurance */}
            <div className="pt-4 text-center">
              <p className="text-sm text-muted-foreground">
                Harika gidiyorsun. İhtiyacın olan kadar zaman ayır.
              </p>
            </div>
          </motion.div>
        ) : activeSupport === 'vibration' ? (
          <motion.div
            key="vibration"
            initial={{ opacity: 0, scale: 0.9 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.9 }}
            className="flex-1 flex flex-col items-center justify-center px-6 pb-24"
          >
            <motion.div
              animate={{ scale: [1, 1.1, 1] }}
              transition={{ duration: 2, repeat: Infinity }}
              className="w-32 h-32 rounded-full bg-gradient-to-br from-[#9b89c9] to-[#a8c5da] flex items-center justify-center mb-8 shadow-2xl"
            >
              <Vibrate className="w-16 h-16 text-white" />
            </motion.div>
            <h2 className="text-2xl font-bold text-foreground mb-2">Sakinleştirici Titreşim</h2>
            <p className="text-muted-foreground mb-8">Aktif - 3 dakika</p>
            <button
              onClick={handleStop}
              className="px-8 py-3 bg-destructive text-destructive-foreground rounded-xl font-semibold hover:opacity-90 transition-opacity"
            >
              Durdur
            </button>
          </motion.div>
        ) : activeSupport === 'pressure' ? (
          <motion.div
            key="pressure"
            initial={{ opacity: 0, scale: 0.9 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.9 }}
            className="flex-1 flex flex-col items-center justify-center px-6 pb-24"
          >
            <motion.div
              animate={{ scale: [1, 1.05, 1] }}
              transition={{ duration: 3, repeat: Infinity }}
              className="w-32 h-32 rounded-full bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center mb-8 shadow-2xl"
            >
              <Waves className="w-16 h-16 text-white" />
            </motion.div>
            <h2 className="text-2xl font-bold text-foreground mb-2">Basınç Desteği</h2>
            <p className="text-muted-foreground mb-8">Aktif - 5 dakika</p>
            <button
              onClick={handleStop}
              className="px-8 py-3 bg-destructive text-destructive-foreground rounded-xl font-semibold hover:opacity-90 transition-opacity"
            >
              Durdur
            </button>
          </motion.div>
        ) : activeSupport === 'breathing' ? (
          <motion.div
            key="breathing"
            initial={{ opacity: 0, scale: 0.9 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.9 }}
            className="flex-1 flex flex-col items-center justify-center px-6 pb-24"
          >
            <motion.div
              animate={{ scale: breathingPhase === 'hold' ? 1.2 : 1 }}
              transition={{ duration: 4 }}
              className="w-40 h-40 rounded-full bg-gradient-to-br from-[#6bb6a0] to-[#7fa3bc] flex items-center justify-center mb-8 shadow-2xl"
            >
              <Wind className="w-20 h-20 text-white" />
            </motion.div>
            <h2 className="text-3xl font-bold text-foreground mb-2">{breathingText[breathingPhase]}</h2>
            <p className="text-muted-foreground mb-8">Tur 1 / 5</p>
            <button
              onClick={handleStop}
              className="px-8 py-3 bg-destructive text-destructive-foreground rounded-xl font-semibold hover:opacity-90 transition-opacity"
            >
              Durdur
            </button>
          </motion.div>
        ) : activeSupport === 'break' ? (
          <motion.div
            key="break"
            initial={{ opacity: 0, scale: 0.9 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.9 }}
            className="flex-1 px-6 pb-24 overflow-y-auto"
          >
            <div className="bg-gradient-to-br from-[#7fa3bc] to-[#9b89c9] rounded-2xl p-6 text-white mb-6">
              <div className="flex items-center gap-3 mb-4">
                <Coffee className="w-8 h-8" />
                <h2 className="text-xl font-bold">Duyusal Ara</h2>
              </div>
              <p className="text-white/90 text-sm">Bir adım geri çekilin ve duygularınızı kontrol edin</p>
            </div>

            <div className="bg-card rounded-2xl p-5 border border-border mb-4">
              <h3 className="font-semibold text-foreground mb-4">Kontrol Listesi</h3>
              <div className="space-y-3">
                {[
                  'Rahat bir yer bulun',
                  'Birkaç derin nefes alın',
                  'Beş şeyi fark edin (görebilir, duyabilir, hissedebilirsiniz)',
                  'Vücudunuzu nazikçe gerin',
                  'Hazır hissettiğinizde devam edin',
                ].map((step, idx) => (
                  <div key={idx} className="flex items-start gap-3">
                    <div className="w-6 h-6 rounded-full border-2 border-muted flex items-center justify-center flex-shrink-0 mt-0.5" />
                    <span className="text-sm text-foreground">{step}</span>
                  </div>
                ))}
              </div>
            </div>

            <button
              onClick={handleStop}
              className="w-full px-8 py-3 bg-primary text-primary-foreground rounded-xl font-semibold hover:opacity-90 transition-opacity"
            >
              Tamamlandı
            </button>
          </motion.div>
        ) : null}
      </AnimatePresence>
    </div>
  );
}
