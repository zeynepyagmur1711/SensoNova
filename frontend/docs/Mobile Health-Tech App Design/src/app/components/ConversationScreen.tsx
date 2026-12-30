import { useState } from 'react';
import { motion } from 'motion/react';
import { User, Heart, Stethoscope, Send, Paperclip, MoreVertical, Lock } from 'lucide-react';

interface ConversationScreenProps {
  onBack?: () => void;
  conversationId?: string;
}

interface Message {
  id: string;
  text: string;
  timestamp: Date;
  isFromMe: boolean;
  hasAttachment?: boolean;
  attachmentName?: string;
}

export function ConversationScreen({ onBack, conversationId }: ConversationScreenProps) {
  const [messageText, setMessageText] = useState('');
  const [messages, setMessages] = useState<Message[]>([
    {
      id: '1',
      text: "Hi! I reviewed your data from this week. You're making excellent progress with your regulation patterns.",
      timestamp: new Date('2026-04-11T15:25:00'),
      isFromMe: false,
    },
    {
      id: '2',
      text: "Thank you! I've been feeling much better.",
      timestamp: new Date('2026-04-11T15:27:00'),
      isFromMe: true,
    },
    {
      id: '3',
      text: "That's wonderful to hear. I noticed your intervention frequency decreased by 20% this week. Keep up the great work!",
      timestamp: new Date('2026-04-11T15:28:00'),
      isFromMe: false,
    },
    {
      id: '4',
      text: "I have a question about the breathing exercises.",
      timestamp: new Date('2026-04-11T15:29:00'),
      isFromMe: true,
    },
    {
      id: '5',
      text: "Of course! What would you like to know?",
      timestamp: new Date('2026-04-11T15:30:00'),
      isFromMe: false,
    },
  ]);

  // Mock conversation data
  const conversation = {
    participant: {
      name: 'Dr. Sarah Chen',
      role: 'therapist' as const,
    },
  };

  const roleConfig = {
    caregiver: {
      icon: <Heart className="w-4 h-4" />,
      color: 'text-[var(--chart-2)]',
      bg: 'bg-[var(--chart-2)]/10',
    },
    therapist: {
      icon: <Stethoscope className="w-4 h-4" />,
      color: 'text-[var(--chart-3)]',
      bg: 'bg-[var(--chart-3)]/10',
    },
  };

  const config = roleConfig[conversation.participant.role];

  const formatTime = (date: Date) => {
    return date.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });
  };

  const handleSendMessage = () => {
    if (!messageText.trim()) return;

    const newMessage: Message = {
      id: Date.now().toString(),
      text: messageText,
      timestamp: new Date(),
      isFromMe: true,
    };

    setMessages([...messages, newMessage]);
    setMessageText('');
  };

  const handleKeyPress = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      handleSendMessage();
    }
  };

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-6 pt-12 pb-4 border-b border-border bg-card">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="relative">
              <div className={`w-10 h-10 rounded-full ${config.bg} ${config.color} flex items-center justify-center`}>
                <User className="w-5 h-5" />
              </div>
              <div className={`absolute -bottom-1 -right-1 w-4 h-4 rounded-full ${config.bg} ${config.color} flex items-center justify-center border-2 border-card`}>
                {config.icon}
              </div>
            </div>
            <div>
              <h2 className="text-foreground font-medium">{conversation.participant.name}</h2>
              <div className="flex items-center gap-1.5 text-xs text-muted-foreground">
                <Lock className="w-3 h-3 text-[var(--success)]" />
                <span>Secure conversation</span>
              </div>
            </div>
          </div>
          <button className="w-8 h-8 rounded-lg hover:bg-secondary flex items-center justify-center transition-colors">
            <MoreVertical className="w-5 h-5 text-muted-foreground" />
          </button>
        </div>
      </div>

      {/* Messages */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-4">
        {messages.map((message, idx) => (
          <motion.div
            key={message.id}
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: idx * 0.05, duration: 0.3 }}
            className={`flex ${message.isFromMe ? 'justify-end' : 'justify-start'}`}
          >
            <div className={`max-w-[75%] ${message.isFromMe ? 'items-end' : 'items-start'} flex flex-col gap-1`}>
              <div
                className={`rounded-2xl px-4 py-3 ${
                  message.isFromMe
                    ? 'bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white rounded-br-md'
                    : 'bg-card border border-border text-foreground rounded-bl-md'
                }`}
              >
                <p className="text-sm leading-relaxed">{message.text}</p>
                {message.hasAttachment && (
                  <div className="mt-2 pt-2 border-t border-white/20 flex items-center gap-2">
                    <Paperclip className="w-3 h-3" />
                    <span className="text-xs">{message.attachmentName}</span>
                  </div>
                )}
              </div>
              <span className="text-xs text-muted-foreground px-1">
                {formatTime(message.timestamp)}
              </span>
            </div>
          </motion.div>
        ))}
      </div>

      {/* Input Area */}
      <div className="px-6 py-4 border-t border-border bg-card">
        <div className="flex items-end gap-2">
          <button className="w-10 h-10 rounded-xl bg-secondary hover:bg-accent flex items-center justify-center transition-colors flex-shrink-0">
            <Paperclip className="w-5 h-5 text-secondary-foreground" />
          </button>

          <div className="flex-1 bg-secondary rounded-2xl border border-border focus-within:border-primary transition-colors">
            <textarea
              value={messageText}
              onChange={(e) => setMessageText(e.target.value)}
              onKeyPress={handleKeyPress}
              placeholder="Type a message..."
              className="w-full px-4 py-3 bg-transparent text-foreground placeholder:text-muted-foreground resize-none focus:outline-none max-h-32"
              rows={1}
            />
          </div>

          <motion.button
            whileTap={{ scale: 0.95 }}
            onClick={handleSendMessage}
            disabled={!messageText.trim()}
            className={`w-10 h-10 rounded-xl flex items-center justify-center flex-shrink-0 transition-all ${
              messageText.trim()
                ? 'bg-gradient-to-r from-[#4a7c9e] to-[#6bb6a0] text-white shadow-md'
                : 'bg-muted text-muted-foreground'
            }`}
          >
            <Send className="w-5 h-5" />
          </motion.button>
        </div>

        <p className="text-xs text-muted-foreground text-center mt-3 flex items-center justify-center gap-1">
          <Lock className="w-3 h-3" />
          End-to-end encrypted
        </p>
      </div>
    </div>
  );
}
