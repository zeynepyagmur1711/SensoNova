import { useState } from 'react';
import { motion } from 'motion/react';
import { MessageSquare, User, Heart, Stethoscope, Lock, ChevronRight, Circle } from 'lucide-react';

interface MessagesListScreenProps {
  onBack?: () => void;
  onConversationSelect?: (conversationId: string) => void;
}

interface Conversation {
  id: string;
  participant: {
    name: string;
    role: 'caregiver' | 'therapist';
    avatar?: string;
  };
  lastMessage: {
    text: string;
    timestamp: Date;
    isFromMe: boolean;
  };
  unreadCount: number;
}

export function MessagesListScreen({ onBack, onConversationSelect }: MessagesListScreenProps) {
  const [conversations] = useState<Conversation[]>([
    {
      id: '1',
      participant: {
        name: 'Dr. Sarah Chen',
        role: 'therapist',
      },
      lastMessage: {
        text: "Great progress this week! Let's review your data during our session.",
        timestamp: new Date('2026-04-11T15:30:00'),
        isFromMe: false,
      },
      unreadCount: 2,
    },
    {
      id: '2',
      participant: {
        name: 'Mom',
        role: 'caregiver',
      },
      lastMessage: {
        text: "How are you feeling today? Don't forget to wear your wristband.",
        timestamp: new Date('2026-04-11T09:15:00'),
        isFromMe: false,
      },
      unreadCount: 1,
    },
  ]);

  const roleConfig = {
    caregiver: {
      icon: <Heart className="w-4 h-4" />,
      color: 'text-[var(--chart-2)]',
      bg: 'bg-[var(--chart-2)]/10',
      label: 'Caregiver',
    },
    therapist: {
      icon: <Stethoscope className="w-4 h-4" />,
      color: 'text-[var(--chart-3)]',
      bg: 'bg-[var(--chart-3)]/10',
      label: 'Therapist',
    },
  };

  const formatTimestamp = (date: Date) => {
    const now = new Date();
    const diffMs = now.getTime() - date.getTime();
    const diffMins = Math.floor(diffMs / 60000);
    const diffHours = Math.floor(diffMs / 3600000);

    if (diffMins < 1) {
      return 'Just now';
    } else if (diffMins < 60) {
      return `${diffMins}m`;
    } else if (diffHours < 24) {
      return `${diffHours}h`;
    } else {
      return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
    }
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
          <h1 className="text-2xl text-foreground">Messages</h1>
          <div className="flex items-center gap-2 mt-1">
            <Lock className="w-3 h-3 text-[var(--success)]" />
            <p className="text-sm text-muted-foreground">Secure, private communication</p>
          </div>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-3">
        {conversations.length === 0 ? (
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.4 }}
            className="bg-card rounded-2xl p-8 border border-border text-center"
          >
            <div className="w-16 h-16 rounded-full bg-muted mx-auto mb-4 flex items-center justify-center">
              <MessageSquare className="w-8 h-8 text-muted-foreground" />
            </div>
            <h3 className="text-card-foreground mb-2">No conversations yet</h3>
            <p className="text-sm text-muted-foreground">
              Your care team will be able to message you here
            </p>
          </motion.div>
        ) : (
          conversations.map((conversation, idx) => {
            const config = roleConfig[conversation.participant.role];
            return (
              <motion.button
                key={conversation.id}
                initial={{ opacity: 0, x: -10 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ delay: idx * 0.1, duration: 0.4 }}
                whileTap={{ scale: 0.98 }}
                onClick={() => onConversationSelect?.(conversation.id)}
                className="w-full bg-card rounded-2xl p-4 border border-border hover:bg-secondary transition-colors text-left"
              >
                <div className="flex gap-3">
                  {/* Avatar */}
                  <div className="relative flex-shrink-0">
                    <div className={`w-12 h-12 rounded-full ${config.bg} ${config.color} flex items-center justify-center`}>
                      <User className="w-6 h-6" />
                    </div>
                    <div className={`absolute -bottom-1 -right-1 w-5 h-5 rounded-full ${config.bg} ${config.color} flex items-center justify-center border-2 border-card`}>
                      {config.icon}
                    </div>
                  </div>

                  {/* Content */}
                  <div className="flex-1 min-w-0">
                    <div className="flex items-start justify-between mb-1">
                      <div className="flex items-center gap-2">
                        <h4 className="text-foreground font-medium">{conversation.participant.name}</h4>
                        {conversation.unreadCount > 0 && (
                          <div className="w-2 h-2 rounded-full bg-primary" />
                        )}
                      </div>
                      <span className="text-xs text-muted-foreground">
                        {formatTimestamp(conversation.lastMessage.timestamp)}
                      </span>
                    </div>
                    <p className={`text-sm line-clamp-1 ${
                      conversation.unreadCount > 0 ? 'text-foreground font-medium' : 'text-muted-foreground'
                    }`}>
                      {conversation.lastMessage.text}
                    </p>
                  </div>

                  {/* Unread Badge & Chevron */}
                  <div className="flex flex-col items-end justify-between">
                    {conversation.unreadCount > 0 && (
                      <div className="px-2 py-0.5 bg-primary text-primary-foreground rounded-full text-xs min-w-[20px] text-center">
                        {conversation.unreadCount}
                      </div>
                    )}
                    <ChevronRight className="w-4 h-4 text-muted-foreground" />
                  </div>
                </div>
              </motion.button>
            );
          })
        )}
      </div>

      {/* Info Footer */}
      <div className="px-6 pb-6">
        <div className="bg-gradient-to-br from-[#4a7c9e]/10 to-[#6bb6a0]/10 rounded-2xl p-4 border border-[var(--chart-1)]/20">
          <div className="flex items-start gap-3">
            <Lock className="w-5 h-5 text-[var(--chart-1)] flex-shrink-0 mt-0.5" />
            <div>
              <h4 className="text-sm text-foreground mb-1">Privacy & Security</h4>
              <p className="text-xs text-muted-foreground leading-relaxed">
                All messages are encrypted and only visible to you and your care team. Your conversations are private and secure.
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
