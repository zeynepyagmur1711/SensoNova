import { useState } from 'react';
import { motion } from 'motion/react';
import {
  Bell,
  Wifi,
  Battery,
  AlertCircle,
  CheckCircle,
  MessageSquare,
  Waves,
  TrendingUp,
  X,
  Filter
} from 'lucide-react';

interface NotificationsScreenProps {
  onBack?: () => void;
}

type NotificationType =
  | 'intervention'
  | 'device-disconnected'
  | 'low-battery'
  | 'data-quality'
  | 'baseline-complete'
  | 'therapist-update'
  | 'system-update';

type NotificationPriority = 'high' | 'medium' | 'low';

interface Notification {
  id: string;
  type: NotificationType;
  priority: NotificationPriority;
  title: string;
  message: string;
  timestamp: Date;
  read: boolean;
}

export function NotificationsScreen({ onBack }: NotificationsScreenProps) {
  const [filter, setFilter] = useState<'all' | 'unread'>('all');
  const [notifications, setNotifications] = useState<Notification[]>([
    {
      id: '1',
      type: 'intervention',
      priority: 'medium',
      title: 'Intervention Delivered',
      message: 'Deep pressure support was activated at 2:30 PM for 5 minutes',
      timestamp: new Date('2026-04-11T14:30:00'),
      read: false,
    },
    {
      id: '2',
      type: 'low-battery',
      priority: 'high',
      title: 'Low Battery',
      message: 'Your wristband battery is at 15%. Please charge soon.',
      timestamp: new Date('2026-04-11T13:45:00'),
      read: false,
    },
    {
      id: '3',
      type: 'baseline-complete',
      priority: 'low',
      title: 'Baseline Collection Complete',
      message: '3-day baseline collection finished successfully. Your personalized profile is ready.',
      timestamp: new Date('2026-04-11T09:00:00'),
      read: true,
    },
    {
      id: '4',
      type: 'therapist-update',
      priority: 'medium',
      title: 'Therapist Update',
      message: 'Dr. Sarah reviewed your weekly progress. Tap to view notes.',
      timestamp: new Date('2026-04-10T16:20:00'),
      read: false,
    },
    {
      id: '5',
      type: 'data-quality',
      priority: 'medium',
      title: 'Data Quality Alert',
      message: 'EMG sensor readings were inconsistent for 10 minutes. Please ensure proper fit.',
      timestamp: new Date('2026-04-10T11:15:00'),
      read: true,
    },
    {
      id: '6',
      type: 'device-disconnected',
      priority: 'high',
      title: 'Device Disconnected',
      message: 'Your wristband lost connection. Automatically reconnected after 2 minutes.',
      timestamp: new Date('2026-04-10T08:30:00'),
      read: true,
    },
    {
      id: '7',
      type: 'intervention',
      priority: 'medium',
      title: 'Intervention Delivered',
      message: 'Vibration support activated at 11:15 AM for 3 minutes',
      timestamp: new Date('2026-04-10T11:15:00'),
      read: true,
    },
  ]);

  const notificationConfig = {
    intervention: {
      icon: <Waves className="w-5 h-5" />,
      color: 'text-[var(--chart-1)]',
      bg: 'bg-[var(--chart-1)]/10',
    },
    'device-disconnected': {
      icon: <Wifi className="w-5 h-5" />,
      color: 'text-[var(--destructive)]',
      bg: 'bg-[var(--destructive)]/10',
    },
    'low-battery': {
      icon: <Battery className="w-5 h-5" />,
      color: 'text-[var(--warning)]',
      bg: 'bg-[var(--warning)]/10',
    },
    'data-quality': {
      icon: <AlertCircle className="w-5 h-5" />,
      color: 'text-[var(--warning)]',
      bg: 'bg-[var(--warning)]/10',
    },
    'baseline-complete': {
      icon: <CheckCircle className="w-5 h-5" />,
      color: 'text-[var(--success)]',
      bg: 'bg-[var(--success)]/10',
    },
    'therapist-update': {
      icon: <MessageSquare className="w-5 h-5" />,
      color: 'text-[var(--info)]',
      bg: 'bg-[var(--info)]/10',
    },
    'system-update': {
      icon: <TrendingUp className="w-5 h-5" />,
      color: 'text-[var(--chart-2)]',
      bg: 'bg-[var(--chart-2)]/10',
    },
  };

  const formatTimestamp = (date: Date) => {
    const now = new Date();
    const diffMs = now.getTime() - date.getTime();
    const diffMins = Math.floor(diffMs / 60000);
    const diffHours = Math.floor(diffMs / 3600000);
    const diffDays = Math.floor(diffMs / 86400000);

    if (diffMins < 60) {
      return `${diffMins} min ago`;
    } else if (diffHours < 24) {
      return `${diffHours} hour${diffHours > 1 ? 's' : ''} ago`;
    } else if (diffDays === 1) {
      return 'Yesterday';
    } else if (diffDays < 7) {
      return `${diffDays} days ago`;
    } else {
      return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
    }
  };

  const markAsRead = (id: string) => {
    setNotifications(prev =>
      prev.map(notif => (notif.id === id ? { ...notif, read: true } : notif))
    );
  };

  const dismissNotification = (id: string) => {
    setNotifications(prev => prev.filter(notif => notif.id !== id));
  };

  const markAllAsRead = () => {
    setNotifications(prev => prev.map(notif => ({ ...notif, read: true })));
  };

  const filteredNotifications = notifications.filter(notif =>
    filter === 'all' ? true : !notif.read
  );

  const unreadCount = notifications.filter(n => !n.read).length;

  // Group notifications by priority
  const highPriority = filteredNotifications.filter(n => n.priority === 'high');
  const mediumPriority = filteredNotifications.filter(n => n.priority === 'medium');
  const lowPriority = filteredNotifications.filter(n => n.priority === 'low');

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.4 }}
        >
          <div className="flex items-center justify-between mb-1">
            <div className="flex items-center gap-3">
              <h1 className="text-2xl text-foreground">Notifications</h1>
              {unreadCount > 0 && (
                <div className="px-2 py-0.5 bg-primary text-primary-foreground rounded-full text-xs">
                  {unreadCount}
                </div>
              )}
            </div>
            {unreadCount > 0 && (
              <button
                onClick={markAllAsRead}
                className="text-sm text-primary hover:underline"
              >
                Mark all read
              </button>
            )}
          </div>
          <p className="text-sm text-muted-foreground">Stay updated on your care</p>
        </motion.div>
      </div>

      {/* Filter */}
      <div className="px-6 pb-4">
        <div className="flex items-center gap-2">
          <Filter className="w-4 h-4 text-muted-foreground" />
          <div className="flex gap-2">
            <button
              onClick={() => setFilter('all')}
              className={`px-3 py-1.5 rounded-lg text-sm transition-all ${
                filter === 'all'
                  ? 'bg-primary text-primary-foreground'
                  : 'bg-secondary text-secondary-foreground'
              }`}
            >
              All
            </button>
            <button
              onClick={() => setFilter('unread')}
              className={`px-3 py-1.5 rounded-lg text-sm transition-all ${
                filter === 'unread'
                  ? 'bg-primary text-primary-foreground'
                  : 'bg-secondary text-secondary-foreground'
              }`}
            >
              Unread {unreadCount > 0 && `(${unreadCount})`}
            </button>
          </div>
        </div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-4">
        {/* High Priority */}
        {highPriority.length > 0 && (
          <div className="space-y-3">
            <h3 className="text-sm font-medium text-foreground flex items-center gap-2">
              <div className="w-2 h-2 rounded-full bg-[var(--destructive)]" />
              Important
            </h3>
            {highPriority.map((notification, idx) => {
              const config = notificationConfig[notification.type];
              return (
                <motion.div
                  key={notification.id}
                  initial={{ opacity: 0, x: -10 }}
                  animate={{ opacity: 1, x: 0 }}
                  transition={{ delay: idx * 0.05, duration: 0.3 }}
                  onClick={() => markAsRead(notification.id)}
                  className={`bg-card rounded-2xl p-4 border transition-all cursor-pointer ${
                    notification.read
                      ? 'border-border opacity-70'
                      : 'border-primary shadow-sm'
                  }`}
                >
                  <div className="flex gap-3">
                    <div className={`w-10 h-10 rounded-xl ${config.bg} ${config.color} flex items-center justify-center flex-shrink-0`}>
                      {config.icon}
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-start justify-between gap-2 mb-1">
                        <h4 className="text-sm font-medium text-foreground">{notification.title}</h4>
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            dismissNotification(notification.id);
                          }}
                          className="text-muted-foreground hover:text-foreground transition-colors"
                        >
                          <X className="w-4 h-4" />
                        </button>
                      </div>
                      <p className="text-sm text-muted-foreground mb-2">{notification.message}</p>
                      <div className="flex items-center gap-2">
                        <span className="text-xs text-muted-foreground">
                          {formatTimestamp(notification.timestamp)}
                        </span>
                        {!notification.read && (
                          <div className="w-2 h-2 rounded-full bg-primary" />
                        )}
                      </div>
                    </div>
                  </div>
                </motion.div>
              );
            })}
          </div>
        )}

        {/* Medium Priority */}
        {mediumPriority.length > 0 && (
          <div className="space-y-3">
            {highPriority.length > 0 && (
              <h3 className="text-sm font-medium text-foreground flex items-center gap-2">
                <div className="w-2 h-2 rounded-full bg-[var(--chart-1)]" />
                Updates
              </h3>
            )}
            {mediumPriority.map((notification, idx) => {
              const config = notificationConfig[notification.type];
              return (
                <motion.div
                  key={notification.id}
                  initial={{ opacity: 0, x: -10 }}
                  animate={{ opacity: 1, x: 0 }}
                  transition={{ delay: (highPriority.length + idx) * 0.05, duration: 0.3 }}
                  onClick={() => markAsRead(notification.id)}
                  className={`bg-card rounded-2xl p-4 border transition-all cursor-pointer ${
                    notification.read
                      ? 'border-border opacity-70'
                      : 'border-border hover:border-primary/50'
                  }`}
                >
                  <div className="flex gap-3">
                    <div className={`w-10 h-10 rounded-xl ${config.bg} ${config.color} flex items-center justify-center flex-shrink-0`}>
                      {config.icon}
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-start justify-between gap-2 mb-1">
                        <h4 className="text-sm font-medium text-foreground">{notification.title}</h4>
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            dismissNotification(notification.id);
                          }}
                          className="text-muted-foreground hover:text-foreground transition-colors"
                        >
                          <X className="w-4 h-4" />
                        </button>
                      </div>
                      <p className="text-sm text-muted-foreground mb-2">{notification.message}</p>
                      <div className="flex items-center gap-2">
                        <span className="text-xs text-muted-foreground">
                          {formatTimestamp(notification.timestamp)}
                        </span>
                        {!notification.read && (
                          <div className="w-2 h-2 rounded-full bg-primary" />
                        )}
                      </div>
                    </div>
                  </div>
                </motion.div>
              );
            })}
          </div>
        )}

        {/* Low Priority */}
        {lowPriority.length > 0 && (
          <div className="space-y-3">
            {(highPriority.length > 0 || mediumPriority.length > 0) && (
              <h3 className="text-sm font-medium text-foreground flex items-center gap-2">
                <div className="w-2 h-2 rounded-full bg-muted-foreground" />
                Info
              </h3>
            )}
            {lowPriority.map((notification, idx) => {
              const config = notificationConfig[notification.type];
              return (
                <motion.div
                  key={notification.id}
                  initial={{ opacity: 0, x: -10 }}
                  animate={{ opacity: 1, x: 0 }}
                  transition={{ delay: (highPriority.length + mediumPriority.length + idx) * 0.05, duration: 0.3 }}
                  onClick={() => markAsRead(notification.id)}
                  className={`bg-card rounded-2xl p-4 border transition-all cursor-pointer ${
                    notification.read
                      ? 'border-border opacity-70'
                      : 'border-border hover:border-primary/50'
                  }`}
                >
                  <div className="flex gap-3">
                    <div className={`w-10 h-10 rounded-xl ${config.bg} ${config.color} flex items-center justify-center flex-shrink-0`}>
                      {config.icon}
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-start justify-between gap-2 mb-1">
                        <h4 className="text-sm font-medium text-foreground">{notification.title}</h4>
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            dismissNotification(notification.id);
                          }}
                          className="text-muted-foreground hover:text-foreground transition-colors"
                        >
                          <X className="w-4 h-4" />
                        </button>
                      </div>
                      <p className="text-sm text-muted-foreground mb-2">{notification.message}</p>
                      <div className="flex items-center gap-2">
                        <span className="text-xs text-muted-foreground">
                          {formatTimestamp(notification.timestamp)}
                        </span>
                        {!notification.read && (
                          <div className="w-2 h-2 rounded-full bg-primary" />
                        )}
                      </div>
                    </div>
                  </div>
                </motion.div>
              );
            })}
          </div>
        )}

        {/* Empty State */}
        {filteredNotifications.length === 0 && (
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.4 }}
            className="bg-card rounded-2xl p-8 border border-border text-center"
          >
            <div className="w-16 h-16 rounded-full bg-muted mx-auto mb-4 flex items-center justify-center">
              <Bell className="w-8 h-8 text-muted-foreground" />
            </div>
            <h3 className="text-card-foreground mb-2">
              {filter === 'unread' ? 'All caught up!' : 'No notifications yet'}
            </h3>
            <p className="text-sm text-muted-foreground">
              {filter === 'unread'
                ? "You've read all your notifications"
                : "You'll see updates about your care here"}
            </p>
          </motion.div>
        )}
      </div>
    </div>
  );
}
