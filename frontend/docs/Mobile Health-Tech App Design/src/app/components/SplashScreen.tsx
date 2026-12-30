import { motion } from 'motion/react';
import { Waves, Activity, Heart } from 'lucide-react';

export function SplashScreen() {
  return (
    <div className="h-screen w-full bg-gradient-to-b from-[#f8f9fb] to-[#e8f1f8] flex flex-col items-center justify-center px-8">
      {/* Animated Logo */}
      <motion.div
        initial={{ scale: 0.8, opacity: 0 }}
        animate={{ scale: 1, opacity: 1 }}
        transition={{ duration: 0.6, ease: 'easeOut' }}
        className="relative mb-8"
      >
        {/* Logo Container */}
        <div className="relative w-24 h-24 rounded-3xl bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center shadow-lg">
          {/* Animated Ring */}
          <motion.div
            initial={{ scale: 0.9, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            transition={{ delay: 0.2, duration: 0.5 }}
            className="absolute inset-0 rounded-3xl border-4 border-white/30"
          />

          {/* Icon Elements */}
          <div className="relative">
            <motion.div
              initial={{ y: 10, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 0.3, duration: 0.5 }}
            >
              <Waves className="w-10 h-10 text-white" strokeWidth={2.5} />
            </motion.div>

            {/* Orbiting Sensors */}
            <motion.div
              initial={{ scale: 0 }}
              animate={{ scale: 1 }}
              transition={{ delay: 0.5, duration: 0.4 }}
              className="absolute -top-3 -right-3 w-6 h-6 rounded-full bg-white flex items-center justify-center shadow-md"
            >
              <Activity className="w-3.5 h-3.5 text-[#4a7c9e]" strokeWidth={2.5} />
            </motion.div>

            <motion.div
              initial={{ scale: 0 }}
              animate={{ scale: 1 }}
              transition={{ delay: 0.6, duration: 0.4 }}
              className="absolute -bottom-2 -left-2 w-5 h-5 rounded-full bg-white flex items-center justify-center shadow-md"
            >
              <Heart className="w-3 h-3 text-[#6bb6a0]" strokeWidth={2.5} />
            </motion.div>
          </div>
        </div>

        {/* Pulse Effect */}
        <motion.div
          initial={{ scale: 1, opacity: 0.3 }}
          animate={{ scale: [1, 1.3, 1], opacity: [0.3, 0, 0.3] }}
          transition={{ duration: 2, repeat: Infinity, ease: 'easeInOut' }}
          className="absolute inset-0 rounded-3xl bg-[#4a7c9e]"
        />
      </motion.div>

      {/* App Name */}
      <motion.div
        initial={{ y: 20, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        transition={{ delay: 0.4, duration: 0.6 }}
        className="text-center mb-3"
      >
        <h1 className="text-3xl text-[#1a1d2e] tracking-tight">
          Sensory Wristband
        </h1>
      </motion.div>

      {/* Tagline */}
      <motion.div
        initial={{ y: 20, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        transition={{ delay: 0.6, duration: 0.6 }}
        className="text-center max-w-xs mb-16"
      >
        <p className="text-[#6b7280] text-sm leading-relaxed">
          Real-time sensory regulation support<br />powered by clinical innovation
        </p>
      </motion.div>

      {/* Loading Indicator */}
      <motion.div
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        transition={{ delay: 0.8, duration: 0.5 }}
        className="flex gap-1.5"
      >
        {[0, 1, 2].map((i) => (
          <motion.div
            key={i}
            animate={{
              scale: [1, 1.2, 1],
              opacity: [0.3, 1, 0.3],
            }}
            transition={{
              duration: 1.5,
              repeat: Infinity,
              delay: i * 0.2,
              ease: 'easeInOut',
            }}
            className="w-2 h-2 rounded-full bg-[#4a7c9e]"
          />
        ))}
      </motion.div>
    </div>
  );
}
