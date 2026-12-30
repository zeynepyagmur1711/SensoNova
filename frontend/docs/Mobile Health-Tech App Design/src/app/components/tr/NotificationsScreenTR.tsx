import { useState } from 'react';
import { Waves, WifiOff, Battery, AlertCircle, CheckCircle, MessageSquare, X } from 'lucide-react';

interface NotificationsScreenTRProps {
  onBack?: () => void;
}

type NotificationType = 'intervention' | 'device-disconnected' | 'low-battery' | 'data-quality' | 'baseline-complete' | 'therapist-update';
type Priority = 'high' | 'medium' | 'low';

interface Notification {
  id: string;
  type: NotificationType;
  title: string;
  message: string;
  time: string;
  unread: boolean;
  priority: Priority;
}

export function NotificationsScreenTR({ onBack }: NotificationsScreenTRProps) {
  const [filter, setFilter] = useState<'all' | 'unread'>('all');
  const [notifications, setNotifications] = useState<Notification[]>([
    {
      id: '1',
      type: 'intervention',
      title: 'Müdahale Tamamlandı',
      message: 'Sakinleştirici titreşim müdahalesi başarıyla tamamlandı. 7.2 dakikalık toparlanma süresi.',
      time: '5 dk önce',
      unread: true,
      priority: 'high',
    },
    {
      id: '2',
      type: 'device-disconnected',
      title: 'Cihaz Bağlantısı Kesildi',
      message: 'Duyusal bileziğiniz bağlantısını kaybetti. Lütfen Bluetooth bağlantısını kontrol edin.',
      time: '1 sa önce',
      unread: true,
      priority: 'high',
    },
    {
      id: '3',
      type: 'therapist-update',
      title: 'Dr. Sarah Chen\'den Mesaj',
      message: 'Yarınki seansınız için notlar güncellendi. İyi ilerlemeler kaydediyorsunuz!',
      time: '2 sa önce',
      unread: true,
      priority: 'medium',
    },
    {
      id: '4',
      type: 'low-battery',
      title: 'Düşük Pil Seviyesi',
      message: 'Cihazınızın pili %15 seviyesine düştü. Şarj etmeyi düşünün.',
      time: '3 sa önce',
      unread: false,
      priority: 'medium',
    },
    {
      id: '5',
      type: 'baseline-complete',
      title: 'Temel Seviye Toplama Tamamlandı',
      message: '3 günlük temel seviye veri toplamanız başarıyla tamamlandı.',
      time: 'Dün',
      unread: false,
      priority: 'low',
    },
    {
      id: '6',
      type: 'data-quality',
      title: 'Veri Kalitesi Uyarısı',
      message: 'EMG sensörü son 30 dakikadır düşük kaliteli okumalar veriyor.',
      time: 'Dün',
      unread: false,
      priority: 'medium',
    },
  ]);

  const unreadCount = notifications.filter(n => n.unread).length;
  const filteredNotifications = filter === 'unread'
    ? notifications.filter(n => n.unread)
    : notifications;

  const priorityGroups = {
    high: filteredNotifications.filter(n => n.priority === 'high'),
    medium: filteredNotifications.filter(n => n.priority === 'medium'),
    low: filteredNotifications.filter(n => n.priority === 'low'),
  };

  const getNotificationIcon = (type: NotificationType) => {
    switch (type) {
      case 'intervention': return Waves;
      case 'device-disconnected': return WifiOff;
      case 'low-battery': return Battery;
      case 'data-quality': return AlertCircle;
      case 'baseline-complete': return CheckCircle;
      case 'therapist-update': return MessageSquare;
      default: return AlertCircle;
    }
  };

  const getNotificationColor = (type: NotificationType) => {
    switch (type) {
      case 'intervention': return 'text-[#9b89c9]';
      case 'device-disconnected': return 'text-destructive';
      case 'low-battery': return 'text-warning';
      case 'data-quality': return 'text-warning';
      case 'baseline-complete': return 'text-success';
      case 'therapist-update': return 'text-[#4a7c9e]';
      default: return 'text-muted-foreground';
    }
  };

  const markAsRead = (id: string) => {
    setNotifications(notifications.map(n =>
      n.id === id ? { ...n, unread: false } : n
    ));
  };

  const markAllAsRead = () => {
    setNotifications(notifications.map(n => ({ ...n, unread: false })));
  };

  const dismissNotification = (id: string) => {
    setNotifications(notifications.filter(n => n.id !== id));
  };

  const renderNotificationGroup = (title: string, items: Notification[]) => {
    if (items.length === 0) return null;

    return (
      <div className="mb-6">
        <h3 className="text-sm font-semibold text-muted-foreground mb-3 px-1">{title}</h3>
        <div className="space-y-2">
          {items.map((notification) => {
            const Icon = getNotificationIcon(notification.type);
            const iconColor = getNotificationColor(notification.type);

            return (
              <div
                key={notification.id}
                onClick={() => markAsRead(notification.id)}
                className={`bg-card rounded-2xl p-4 border transition-colors cursor-pointer ${
                  notification.unread
                    ? 'border-primary/30 hover:border-primary/50'
                    : 'border-border hover:bg-muted/30'
                }`}
              >
                <div className="flex items-start gap-3">
                  <div className={`w-10 h-10 rounded-xl bg-muted flex items-center justify-center flex-shrink-0 ${
                    notification.unread ? 'ring-2 ring-primary ring-offset-2' : ''
                  }`}>
                    <Icon className={`w-5 h-5 ${iconColor}`} />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="flex items-start justify-between gap-2 mb-1">
                      <h4 className={`font-semibold ${notification.unread ? 'text-foreground' : 'text-muted-foreground'}`}>
                        {notification.title}
                      </h4>
                      {notification.unread && (
                        <div className="w-2 h-2 rounded-full bg-primary flex-shrink-0 mt-1.5" />
                      )}
                    </div>
                    <p className="text-sm text-muted-foreground mb-2 line-clamp-2">
                      {notification.message}
                    </p>
                    <div className="flex items-center justify-between">
                      <span className="text-xs text-muted-foreground">{notification.time}</span>
                      <button
                        onClick={(e) => {
                          e.stopPropagation();
                          dismissNotification(notification.id);
                        }}
                        className="p-1 hover:bg-muted rounded-lg transition-colors"
                      >
                        <X className="w-4 h-4 text-muted-foreground" />
                      </button>
                    </div>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    );
  };

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-6 pt-12 pb-4 bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white">
        <div className="flex items-center justify-between mb-4">
          <div>
            <h1 className="text-2xl font-bold mb-1">Bildirimler</h1>
            {unreadCount > 0 && (
              <p className="text-white/80 text-sm">{unreadCount} okunmamış</p>
            )}
          </div>
          {unreadCount > 0 && (
            <button
              onClick={markAllAsRead}
              className="px-3 py-1.5 bg-white/20 backdrop-blur-sm rounded-lg text-sm font-medium hover:bg-white/30 transition-colors"
            >
              Tümünü okundu işaretle
            </button>
          )}
        </div>

        {/* Filter */}
        <div className="flex gap-2 bg-white/10 backdrop-blur-sm rounded-xl p-1">
          <button
            onClick={() => setFilter('all')}
            className={`flex-1 py-2 px-4 rounded-lg font-medium transition-colors ${
              filter === 'all'
                ? 'bg-white text-[#4a7c9e]'
                : 'text-white/80 hover:text-white'
            }`}
          >
            Tümü
          </button>
          <button
            onClick={() => setFilter('unread')}
            className={`flex-1 py-2 px-4 rounded-lg font-medium transition-colors ${
              filter === 'unread'
                ? 'bg-white text-[#4a7c9e]'
                : 'text-white/80 hover:text-white'
            }`}
          >
            Okunmamış
          </button>
        </div>
      </div>

      {/* Notifications List */}
      <div className="flex-1 overflow-y-auto px-6 py-6 pb-24">
        {filteredNotifications.length === 0 ? (
          <div className="flex flex-col items-center justify-center h-full text-center px-6">
            <div className="w-16 h-16 rounded-full bg-muted flex items-center justify-center mb-4">
              <CheckCircle className="w-8 h-8 text-muted-foreground" />
            </div>
            <h3 className="text-lg font-semibold text-foreground mb-2">
              {filter === 'unread' ? 'Okunmamış Bildirim Yok' : 'Bildirim Yok'}
            </h3>
            <p className="text-sm text-muted-foreground">
              {filter === 'unread'
                ? 'Tüm bildirimleriniz okundu'
                : 'Şu anda bildiriminiz yok'}
            </p>
          </div>
        ) : (
          <>
            {renderNotificationGroup('Önemli', priorityGroups.high)}
            {renderNotificationGroup('Güncellemeler', priorityGroups.medium)}
            {renderNotificationGroup('Bilgi', priorityGroups.low)}
          </>
        )}
      </div>
    </div>
  );
}
