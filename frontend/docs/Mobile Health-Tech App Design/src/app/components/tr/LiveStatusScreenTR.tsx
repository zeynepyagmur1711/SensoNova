import { Heart, Activity, Gauge, CheckCircle, AlertTriangle, TrendingUp } from 'lucide-react';
import { LineChart, Line, XAxis, YAxis, ResponsiveContainer, CartesianGrid } from 'recharts';
import { useState } from 'react';

interface LiveStatusScreenTRProps {
  onRequestSupport: () => void;
}

export function LiveStatusScreenTR({ onRequestSupport }: LiveStatusScreenTRProps) {
  const [selectedMood, setSelectedMood] = useState<string | null>(null);

  const riskLevel: 'low' | 'moderate' | 'elevated' = 'low';

  const riskConfig = {
    low: {
      label: 'Düşük',
      color: 'from-[#6bb6a0] to-[#7fa3bc]',
      icon: CheckCircle,
      message: 'Tüm metrikler normal aralıkta',
    },
    moderate: {
      label: 'Orta',
      color: 'from-[#f2a154] to-[#e8956f]',
      icon: AlertTriangle,
      message: 'Bazı metrikler yükseliyor',
    },
    elevated: {
      label: 'Yüksek',
      color: 'from-[#e8956f] to-[#d97757]',
      icon: TrendingUp,
      message: 'Müdahale önerilebilir',
    },
  };

  const risk = riskConfig[riskLevel];
  const RiskIcon = risk.icon;

  const trendData = [
    { time: '10 dk', value: 68 },
    { time: '8 dk', value: 70 },
    { time: '6 dk', value: 72 },
    { time: '4 dk', value: 71 },
    { time: '2 dk', value: 73 },
    { time: 'Şimdi', value: 72 },
  ];

  const moods = [
    { id: 'calm', label: 'Sakin', emoji: '😌' },
    { id: 'neutral', label: 'Nötr', emoji: '😐' },
    { id: 'uncomfortable', label: 'Rahatsız', emoji: '😟' },
    { id: 'stressed', label: 'Stresli', emoji: '😰' },
    { id: 'need-support', label: 'Destek Gerek', emoji: '🆘' },
  ];

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-y-auto pb-20">
      {/* Header */}
      <div className="px-6 pt-12 pb-6 bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white">
        <h1 className="text-2xl font-bold mb-1">Canlı Durum</h1>
        <p className="text-white/80 text-sm">Anlık izleme</p>
      </div>

      <div className="px-6 py-6 space-y-4">
        {/* Risk Level */}
        <div className={`bg-gradient-to-r ${risk.color} rounded-2xl p-6 text-white shadow-lg`}>
          <div className="flex items-center justify-between mb-3">
            <div>
              <p className="text-white/80 text-sm mb-1">Risk Seviyesi</p>
              <h2 className="text-2xl font-bold">{risk.label}</h2>
            </div>
            <div className="w-14 h-14 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center">
              <RiskIcon className="w-7 h-7" />
            </div>
          </div>
          <p className="text-white/90 text-sm">{risk.message}</p>
        </div>

        {/* Current Metrics */}
        <div className="bg-card rounded-2xl p-5 border border-border">
          <h3 className="font-semibold text-foreground mb-4">Mevcut Metrikler</h3>
          <div className="space-y-3">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                <Heart className="w-5 h-5 text-[#f2a154]" />
                <span className="text-sm text-muted-foreground">Kalp Hızı</span>
              </div>
              <span className="font-semibold text-foreground">72 bpm</span>
            </div>
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                <Activity className="w-5 h-5 text-[#4a7c9e]" />
                <span className="text-sm text-muted-foreground">EMG Seviyesi</span>
              </div>
              <span className="font-semibold text-foreground">32 µV</span>
            </div>
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                <Gauge className="w-5 h-5 text-[#6bb6a0]" />
                <span className="text-sm text-muted-foreground">Hareket</span>
              </div>
              <span className="font-semibold text-foreground">Düşük</span>
            </div>
          </div>
        </div>

        {/* 10-Minute Trend */}
        <div className="bg-card rounded-2xl p-5 border border-border">
          <h3 className="font-semibold text-foreground mb-4">10 Dakikalık Eğilim</h3>
          <ResponsiveContainer width="100%" height={150}>
            <LineChart data={trendData}>
              <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" />
              <XAxis
                dataKey="time"
                stroke="var(--muted-foreground)"
                fontSize={12}
                tickLine={false}
              />
              <YAxis
                stroke="var(--muted-foreground)"
                fontSize={12}
                tickLine={false}
                domain={[60, 80]}
              />
              <Line
                type="monotone"
                dataKey="value"
                stroke="var(--primary)"
                strokeWidth={2}
                dot={{ fill: 'var(--primary)', r: 4 }}
              />
            </LineChart>
          </ResponsiveContainer>
        </div>

        {/* System Status */}
        <div className="bg-card rounded-2xl p-5 border border-border">
          <h3 className="font-semibold text-foreground mb-4">Sistem Durumu</h3>
          <div className="space-y-2">
            <div className="flex items-center justify-between">
              <span className="text-sm text-muted-foreground">Otomatik müdahale</span>
              <span className="text-sm font-medium text-success">Aktif</span>
            </div>
            <div className="flex items-center justify-between">
              <span className="text-sm text-muted-foreground">Pil seviyesi</span>
              <span className="text-sm font-medium text-foreground">78%</span>
            </div>
            <div className="flex items-center justify-between">
              <span className="text-sm text-muted-foreground">Sinyal gücü</span>
              <span className="text-sm font-medium text-success">Mükemmel</span>
            </div>
          </div>
        </div>

        {/* Self-Report Mood */}
        <div className="bg-card rounded-2xl p-5 border border-border">
          <h3 className="font-semibold text-foreground mb-4">Kendinizi Nasıl Hissediyorsunuz?</h3>
          <div className="grid grid-cols-5 gap-2">
            {moods.map((mood) => (
              <button
                key={mood.id}
                onClick={() => setSelectedMood(mood.id)}
                className={`flex flex-col items-center gap-1 p-2 rounded-xl transition-colors ${
                  selectedMood === mood.id
                    ? 'bg-primary text-primary-foreground'
                    : 'bg-muted hover:bg-muted/80'
                }`}
              >
                <span className="text-2xl">{mood.emoji}</span>
                <span className="text-[10px] text-center leading-tight">{mood.label}</span>
              </button>
            ))}
          </div>
        </div>

        {/* Request Support Button */}
        <button
          onClick={onRequestSupport}
          className="w-full bg-gradient-to-r from-[#6bb6a0] to-[#4a7c9e] text-white font-semibold py-4 px-6 rounded-2xl shadow-lg hover:shadow-xl transition-all active:scale-95"
        >
          Destek İste
        </button>
      </div>
    </div>
  );
}
