import { motion } from 'motion/react';
import { Activity, History, User } from 'lucide-react';
import { useLanguage } from '../contexts/LanguageContext';

interface BottomNavProps {
  activeView: 'dashboard' | 'history' | 'profile';
  onViewChange: (view: 'dashboard' | 'history' | 'profile') => void;
}

export function BottomNav({ activeView, onViewChange }: BottomNavProps) {
  const { t } = useLanguage();

  const navItems = [
    { id: 'dashboard' as const, icon: Activity, label: t('nav.dashboard') },
    { id: 'history' as const, icon: History, label: t('nav.history') },
    { id: 'profile' as const, icon: User, label: t('nav.profile') },
  ];

  return (
    <div className="fixed bottom-0 left-0 right-0 bg-card border-t border-border safe-area-bottom z-50">
      <div className="max-w-md mx-auto flex items-center justify-around px-4 py-3">
        {navItems.map((item) => {
          const Icon = item.icon;
          const isActive = activeView === item.id;

          return (
            <motion.button
              key={item.id}
              whileTap={{ scale: 0.95 }}
              onClick={() => onViewChange(item.id)}
              className="flex flex-col items-center gap-1 px-4 py-2 rounded-xl transition-colors relative"
            >
              {isActive && (
                <motion.div
                  layoutId="activeTab"
                  className="absolute inset-0 bg-secondary rounded-xl"
                  transition={{ type: 'spring', stiffness: 300, damping: 30 }}
                />
              )}
              <div className="relative z-10">
                <Icon
                  className={`w-5 h-5 transition-colors ${
                    isActive ? 'text-primary' : 'text-muted-foreground'
                  }`}
                />
              </div>
              <span
                className={`relative z-10 text-xs transition-colors ${
                  isActive ? 'text-primary' : 'text-muted-foreground'
                }`}
              >
                {item.label}
              </span>
            </motion.button>
          );
        })}
      </div>
    </div>
  );
}
