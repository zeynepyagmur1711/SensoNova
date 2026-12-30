import { useState } from 'react';
import { motion } from 'motion/react';
import { User, Camera, ChevronRight, Users, Stethoscope, Check } from 'lucide-react';

interface ProfileSetupScreenProps {
  onComplete: () => void;
}

export function ProfileSetupScreen({ onComplete }: ProfileSetupScreenProps) {
  const [name, setName] = useState('');
  const [ageGroup, setAgeGroup] = useState('');
  const [usageGoal, setUsageGoal] = useState('');
  const [sensoryPreferences, setSensoryPreferences] = useState<string[]>([]);
  const [caregiverConnected, setCaregiverConnected] = useState(false);
  const [therapistLinked, setTherapistLinked] = useState(false);

  const ageGroups = ['Child (5-12)', 'Teen (13-17)', 'Adult (18-64)', 'Senior (65+)'];

  const goals = [
    'Anxiety management',
    'Focus and attention',
    'Sensory processing',
    'Sleep support',
    'Emotional regulation',
    'Daily routine support',
  ];

  const preferences = [
    { id: 'deep-pressure', label: 'Deep Pressure' },
    { id: 'vibration', label: 'Vibration' },
    { id: 'gentle-alerts', label: 'Gentle Alerts' },
    { id: 'visual-cues', label: 'Visual Cues' },
  ];

  const togglePreference = (id: string) => {
    setSensoryPreferences((prev) =>
      prev.includes(id) ? prev.filter((p) => p !== id) : [...prev, id]
    );
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onComplete();
  };

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.4 }}
        >
          <h1 className="text-2xl text-foreground">Set Up Your Profile</h1>
          <p className="text-sm text-muted-foreground mt-1">
            Help us personalize your experience
          </p>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-24">
        <form onSubmit={handleSubmit} className="space-y-4">
          {/* Profile Photo */}
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.1, duration: 0.4 }}
            className="bg-card rounded-2xl p-5 border border-border"
          >
            <div className="flex items-center gap-4">
              <div className="relative">
                <div className="w-20 h-20 rounded-full bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center">
                  <User className="w-10 h-10 text-white" />
                </div>
                <button
                  type="button"
                  className="absolute bottom-0 right-0 w-7 h-7 rounded-full bg-primary text-primary-foreground flex items-center justify-center shadow-md"
                >
                  <Camera className="w-4 h-4" />
                </button>
              </div>
              <div className="flex-1">
                <h3 className="text-card-foreground">Profile Photo</h3>
                <p className="text-sm text-muted-foreground">Add a photo</p>
              </div>
            </div>
          </motion.div>

          {/* Basic Information */}
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.2, duration: 0.4 }}
            className="bg-card rounded-2xl p-5 border border-border space-y-4"
          >
            <h3 className="text-card-foreground">Basic Information</h3>

            {/* Name */}
            <div className="space-y-2">
              <label htmlFor="name" className="text-sm text-muted-foreground block">
                Name
              </label>
              <input
                id="name"
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Enter your name"
                className="w-full px-4 py-3 bg-secondary border border-border rounded-xl text-foreground placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition-all"
                required
              />
            </div>

            {/* Age Group */}
            <div className="space-y-2">
              <label className="text-sm text-muted-foreground block">Age Group</label>
              <div className="grid grid-cols-2 gap-2">
                {ageGroups.map((group) => (
                  <button
                    key={group}
                    type="button"
                    onClick={() => setAgeGroup(group)}
                    className={`px-4 py-3 rounded-xl border text-sm transition-all ${
                      ageGroup === group
                        ? 'bg-primary border-primary text-primary-foreground'
                        : 'bg-secondary border-border text-secondary-foreground'
                    }`}
                  >
                    {group}
                  </button>
                ))}
              </div>
            </div>
          </motion.div>

          {/* Usage Goals */}
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.3, duration: 0.4 }}
            className="bg-card rounded-2xl p-5 border border-border space-y-4"
          >
            <h3 className="text-card-foreground">Primary Goal</h3>
            <div className="space-y-2">
              {goals.map((goal) => (
                <button
                  key={goal}
                  type="button"
                  onClick={() => setUsageGoal(goal)}
                  className={`w-full px-4 py-3 rounded-xl border text-sm text-left flex items-center justify-between transition-all ${
                    usageGoal === goal
                      ? 'bg-primary border-primary text-primary-foreground'
                      : 'bg-secondary border-border text-secondary-foreground'
                  }`}
                >
                  <span>{goal}</span>
                  {usageGoal === goal && <Check className="w-4 h-4" />}
                </button>
              ))}
            </div>
          </motion.div>

          {/* Sensory Preferences */}
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.4, duration: 0.4 }}
            className="bg-card rounded-2xl p-5 border border-border space-y-4"
          >
            <h3 className="text-card-foreground">Sensory Support Preferences</h3>
            <p className="text-sm text-muted-foreground">Select all that apply</p>
            <div className="grid grid-cols-2 gap-2">
              {preferences.map((pref) => (
                <button
                  key={pref.id}
                  type="button"
                  onClick={() => togglePreference(pref.id)}
                  className={`px-4 py-3 rounded-xl border text-sm flex items-center justify-between transition-all ${
                    sensoryPreferences.includes(pref.id)
                      ? 'bg-primary border-primary text-primary-foreground'
                      : 'bg-secondary border-border text-secondary-foreground'
                  }`}
                >
                  <span>{pref.label}</span>
                  {sensoryPreferences.includes(pref.id) && (
                    <Check className="w-4 h-4" />
                  )}
                </button>
              ))}
            </div>
          </motion.div>

          {/* Caregiver Connection */}
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.5, duration: 0.4 }}
            className="bg-card rounded-2xl p-5 border border-border"
          >
            <button
              type="button"
              onClick={() => setCaregiverConnected(!caregiverConnected)}
              className="w-full flex items-center justify-between"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-xl bg-[var(--chart-2)]/10 text-[var(--chart-2)] flex items-center justify-center">
                  <Users className="w-5 h-5" />
                </div>
                <div className="text-left">
                  <h4 className="text-card-foreground">Connect with Caregiver</h4>
                  <p className="text-sm text-muted-foreground">
                    Share data with a trusted caregiver
                  </p>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </motion.div>

          {/* Therapist Link */}
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.6, duration: 0.4 }}
            className="bg-card rounded-2xl p-5 border border-border"
          >
            <button
              type="button"
              onClick={() => setTherapistLinked(!therapistLinked)}
              className="w-full flex items-center justify-between"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-xl bg-[var(--chart-3)]/10 text-[var(--chart-3)] flex items-center justify-center">
                  <Stethoscope className="w-5 h-5" />
                </div>
                <div className="text-left">
                  <h4 className="text-card-foreground">Link Therapist Account</h4>
                  <p className="text-sm text-muted-foreground">
                    Enable clinical guidance and monitoring
                  </p>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </motion.div>
        </form>
      </div>

      {/* Fixed Bottom Button */}
      <div className="absolute bottom-0 left-0 right-0 p-6 bg-gradient-to-t from-background via-background to-transparent">
        <motion.button
          whileTap={{ scale: 0.98 }}
          onClick={handleSubmit}
          className="w-full py-4 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-xl shadow-lg"
        >
          Continue
        </motion.button>
      </div>
    </div>
  );
}
