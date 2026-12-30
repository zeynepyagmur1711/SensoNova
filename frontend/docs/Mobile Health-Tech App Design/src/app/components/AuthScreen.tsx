import { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { Waves, Mail, Lock, Eye, EyeOff, User, Heart, Stethoscope } from 'lucide-react';

interface AuthScreenProps {
  onComplete: () => void;
}

type AuthMode = 'signin' | 'signup';
type UserType = 'user' | 'caregiver' | 'therapist';

export function AuthScreen({ onComplete }: AuthScreenProps) {
  const [mode, setMode] = useState<AuthMode>('signin');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [userType, setUserType] = useState<UserType>('user');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    // Simulate authentication
    setTimeout(() => {
      onComplete();
    }, 500);
  };

  const userTypes = [
    {
      id: 'user' as const,
      label: 'User',
      icon: <User className="w-5 h-5" />,
      description: 'I use the wristband',
    },
    {
      id: 'caregiver' as const,
      label: 'Caregiver',
      icon: <Heart className="w-5 h-5" />,
      description: 'I support someone',
    },
    {
      id: 'therapist' as const,
      label: 'Therapist',
      icon: <Stethoscope className="w-5 h-5" />,
      description: 'Clinical guidance',
    },
  ];

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col">
      {/* Header with Logo */}
      <div className="pt-12 pb-8 px-6 flex flex-col items-center">
        <motion.div
          initial={{ scale: 0.8, opacity: 0 }}
          animate={{ scale: 1, opacity: 1 }}
          transition={{ duration: 0.5 }}
          className="w-16 h-16 rounded-2xl bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center mb-4 shadow-lg"
        >
          <Waves className="w-8 h-8 text-white" strokeWidth={2.5} />
        </motion.div>
        <h1 className="text-2xl text-foreground">Sensory Wristband</h1>
        <p className="text-sm text-muted-foreground mt-1">
          {mode === 'signin' ? 'Welcome back' : 'Create your account'}
        </p>
      </div>

      {/* Main Content */}
      <div className="flex-1 px-6 overflow-y-auto pb-6">
        <form onSubmit={handleSubmit} className="space-y-5">
          <AnimatePresence mode="wait">
            {mode === 'signup' && (
              <motion.div
                key="user-type"
                initial={{ opacity: 0, height: 0 }}
                animate={{ opacity: 1, height: 'auto' }}
                exit={{ opacity: 0, height: 0 }}
                transition={{ duration: 0.3 }}
                className="space-y-3"
              >
                <label className="text-sm text-foreground block">I am a</label>
                <div className="grid grid-cols-3 gap-2">
                  {userTypes.map((type) => (
                    <motion.button
                      key={type.id}
                      type="button"
                      whileTap={{ scale: 0.95 }}
                      onClick={() => setUserType(type.id)}
                      className={`p-3 rounded-xl border transition-all ${
                        userType === type.id
                          ? 'bg-primary border-primary text-primary-foreground shadow-md'
                          : 'bg-card border-border text-card-foreground'
                      }`}
                    >
                      <div className="flex flex-col items-center gap-1.5">
                        <div className={userType === type.id ? 'opacity-100' : 'opacity-60'}>
                          {type.icon}
                        </div>
                        <span className="text-xs">{type.label}</span>
                      </div>
                    </motion.button>
                  ))}
                </div>
                <p className="text-xs text-muted-foreground text-center">
                  {userTypes.find((t) => t.id === userType)?.description}
                </p>
              </motion.div>
            )}
          </AnimatePresence>

          {/* Email Input */}
          <div className="space-y-2">
            <label htmlFor="email" className="text-sm text-foreground block">
              Email
            </label>
            <div className="relative">
              <div className="absolute left-4 top-1/2 -translate-y-1/2 text-muted-foreground">
                <Mail className="w-5 h-5" />
              </div>
              <input
                id="email"
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="you@example.com"
                className="w-full pl-12 pr-4 py-3.5 bg-card border border-border rounded-xl text-card-foreground placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition-all"
                required
              />
            </div>
          </div>

          {/* Password Input */}
          <div className="space-y-2">
            <label htmlFor="password" className="text-sm text-foreground block">
              Password
            </label>
            <div className="relative">
              <div className="absolute left-4 top-1/2 -translate-y-1/2 text-muted-foreground">
                <Lock className="w-5 h-5" />
              </div>
              <input
                id="password"
                type={showPassword ? 'text' : 'password'}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Enter your password"
                className="w-full pl-12 pr-12 py-3.5 bg-card border border-border rounded-xl text-card-foreground placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition-all"
                required
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute right-4 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground transition-colors"
              >
                {showPassword ? (
                  <EyeOff className="w-5 h-5" />
                ) : (
                  <Eye className="w-5 h-5" />
                )}
              </button>
            </div>
          </div>

          {/* Forgot Password */}
          {mode === 'signin' && (
            <div className="flex justify-end">
              <button
                type="button"
                className="text-sm text-primary hover:underline"
              >
                Forgot password?
              </button>
            </div>
          )}

          {/* Submit Button */}
          <motion.button
            whileTap={{ scale: 0.98 }}
            type="submit"
            className="w-full py-4 px-6 bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-xl shadow-lg mt-6"
          >
            {mode === 'signin' ? 'Sign In' : 'Create Account'}
          </motion.button>

          {/* Divider */}
          <div className="relative flex items-center py-4">
            <div className="flex-1 border-t border-border" />
            <span className="px-4 text-xs text-muted-foreground bg-background">
              or continue with
            </span>
            <div className="flex-1 border-t border-border" />
          </div>

          {/* Social Login */}
          <div className="grid grid-cols-2 gap-3">
            <motion.button
              whileTap={{ scale: 0.95 }}
              type="button"
              className="py-3 px-4 bg-card border border-border rounded-xl text-card-foreground hover:bg-secondary transition-colors flex items-center justify-center gap-2"
            >
              <svg className="w-5 h-5" viewBox="0 0 24 24">
                <path
                  fill="currentColor"
                  d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z"
                />
                <path
                  fill="currentColor"
                  d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"
                />
                <path
                  fill="currentColor"
                  d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z"
                />
                <path
                  fill="currentColor"
                  d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z"
                />
              </svg>
              <span className="text-sm">Google</span>
            </motion.button>

            <motion.button
              whileTap={{ scale: 0.95 }}
              type="button"
              className="py-3 px-4 bg-card border border-border rounded-xl text-card-foreground hover:bg-secondary transition-colors flex items-center justify-center gap-2"
            >
              <svg className="w-5 h-5" viewBox="0 0 24 24" fill="currentColor">
                <path d="M16.365 1.43c0 1.14-.493 2.27-1.177 3.08-.744.9-1.99 1.57-2.987 1.57-.12 0-.23-.02-.3-.03-.01-.06-.04-.22-.04-.39 0-1.15.572-2.27 1.206-2.98.804-.94 2.142-1.64 3.248-1.68.03.13.05.28.05.43zm4.565 15.71c-.03.07-.463 1.58-1.518 3.12-.945 1.34-1.94 2.71-3.43 2.71-1.517 0-1.9-.88-3.63-.88-1.698 0-2.302.91-3.67.91-1.377 0-2.332-1.26-3.428-2.8-1.287-1.82-2.323-4.63-2.323-7.28 0-4.28 2.797-6.55 5.552-6.55 1.448 0 2.675.95 3.6.95.865 0 2.222-1.01 3.902-1.01.613 0 2.886.06 4.374 2.19-.13.09-2.383 1.37-2.383 4.19 0 3.26 2.854 4.42 2.957 4.45z" />
              </svg>
              <span className="text-sm">Apple</span>
            </motion.button>
          </div>

          {/* Toggle Sign In / Sign Up */}
          <div className="text-center pt-4">
            <p className="text-sm text-muted-foreground">
              {mode === 'signin' ? "Don't have an account? " : 'Already have an account? '}
              <button
                type="button"
                onClick={() => setMode(mode === 'signin' ? 'signup' : 'signin')}
                className="text-primary hover:underline"
              >
                {mode === 'signin' ? 'Sign up' : 'Sign in'}
              </button>
            </p>
          </div>
        </form>
      </div>

      {/* Footer */}
      <div className="px-6 py-4 text-center">
        <p className="text-xs text-muted-foreground">
          By continuing, you agree to our Terms of Service and Privacy Policy
        </p>
      </div>
    </div>
  );
}
