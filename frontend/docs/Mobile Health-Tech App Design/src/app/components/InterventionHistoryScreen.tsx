import { useState } from 'react';
import { motion } from 'motion/react';
import { Waves, Vibrate, CheckCircle, TrendingUp, Clock, AlertCircle, Calendar, Filter } from 'lucide-react';

interface InterventionHistoryScreenProps {
  onBack?: () => void;
  onEventClick?: (eventId: string) => void;
}

type InterventionType = 'deep-pressure' | 'vibration' | 'combined';
type InterventionResult = 'effective' | 'partially-effective' | 'user-ended';

interface InterventionRecord {
  id: string;
  timestamp: Date;
  detectedIssue: string;
  type: InterventionType;
  duration: number; // in minutes
  result: InterventionResult;
  recoveryTime?: number; // minutes to return to baseline
  notes?: string;
}

export function InterventionHistoryScreen({ onBack, onEventClick }: InterventionHistoryScreenProps) {
  const [filterPeriod, setFilterPeriod] = useState<'today' | 'week' | 'month' | 'all'>('week');

  // Mock intervention history data
  const interventions: InterventionRecord[] = [
    {
      id: '1',
      timestamp: new Date('2026-04-11T14:30:00'),
      detectedIssue: 'Elevated muscle tension',
      type: 'deep-pressure',
      duration: 5,
      result: 'effective',
      recoveryTime: 8,
    },
    {
      id: '2',
      timestamp: new Date('2026-04-11T11:15:00'),
      detectedIssue: 'Repetitive movement pattern',
      type: 'vibration',
      duration: 3,
      result: 'effective',
      recoveryTime: 5,
    },
    {
      id: '3',
      timestamp: new Date('2026-04-10T16:45:00'),
      detectedIssue: 'Irregular heart rate variability',
      type: 'combined',
      duration: 7,
      result: 'partially-effective',
      recoveryTime: 12,
    },
    {
      id: '4',
      timestamp: new Date('2026-04-10T09:20:00'),
      detectedIssue: 'Increased EMG activity',
      type: 'deep-pressure',
      duration: 4,
      result: 'effective',
      recoveryTime: 6,
    },
    {
      id: '5',
      timestamp: new Date('2026-04-09T13:00:00'),
      detectedIssue: 'Tremor detected',
      type: 'vibration',
      duration: 2,
      result: 'user-ended',
      notes: 'User manually stopped intervention',
    },
    {
      id: '6',
      timestamp: new Date('2026-04-09T10:30:00'),
      detectedIssue: 'Stress indicators elevated',
      type: 'deep-pressure',
      duration: 6,
      result: 'effective',
      recoveryTime: 10,
    },
  ];

  const interventionTypeConfig = {
    'deep-pressure': {
      icon: <Waves className="w-5 h-5" />,
      label: 'Deep Pressure',
      color: 'text-[var(--chart-1)]',
      bg: 'bg-[var(--chart-1)]/10',
    },
    'vibration': {
      icon: <Vibrate className="w-5 h-5" />,
      label: 'Vibration',
      color: 'text-[var(--chart-3)]',
      bg: 'bg-[var(--chart-3)]/10',
    },
    'combined': {
      icon: <Waves className="w-5 h-5" />,
      label: 'Combined Support',
      color: 'text-[var(--chart-2)]',
      bg: 'bg-[var(--chart-2)]/10',
    },
  };

  const resultConfig = {
    'effective': {
      icon: <CheckCircle className="w-4 h-4" />,
      label: 'Effective',
      color: 'text-[var(--success)]',
      bg: 'bg-[var(--success)]/10',
    },
    'partially-effective': {
      icon: <TrendingUp className="w-4 h-4" />,
      label: 'Partially Effective',
      color: 'text-[var(--warning)]',
      bg: 'bg-[var(--warning)]/10',
    },
    'user-ended': {
      icon: <AlertCircle className="w-4 h-4" />,
      label: 'User Ended',
      color: 'text-[var(--info)]',
      bg: 'bg-[var(--info)]/10',
    },
  };

  const formatTime = (date: Date) => {
    return date.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });
  };

  const formatDate = (date: Date) => {
    const today = new Date();
    const yesterday = new Date(today);
    yesterday.setDate(yesterday.getDate() - 1);

    if (date.toDateString() === today.toDateString()) {
      return 'Today';
    } else if (date.toDateString() === yesterday.toDateString()) {
      return 'Yesterday';
    } else {
      return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
    }
  };

  const groupByDate = (interventions: InterventionRecord[]) => {
    const groups: { [key: string]: InterventionRecord[] } = {};

    interventions.forEach(intervention => {
      const dateKey = intervention.timestamp.toDateString();
      if (!groups[dateKey]) {
        groups[dateKey] = [];
      }
      groups[dateKey].push(intervention);
    });

    return groups;
  };

  const groupedInterventions = groupByDate(interventions);

  // Summary stats
  const totalInterventions = interventions.length;
  const effectiveCount = interventions.filter(i => i.result === 'effective').length;
  const avgDuration = interventions.reduce((acc, i) => acc + i.duration, 0) / interventions.length;
  const successRate = Math.round((effectiveCount / totalInterventions) * 100);

  return (
    <div className="h-screen w-full max-w-md mx-auto bg-background flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.4 }}
        >
          <h1 className="text-2xl text-foreground">Intervention History</h1>
          <p className="text-sm text-muted-foreground">Track support events and outcomes</p>
        </motion.div>
      </div>

      {/* Main Content */}
      <div className="flex-1 overflow-y-auto px-6 pb-6 space-y-4">
        {/* Summary Stats */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1, duration: 0.4 }}
          className="bg-gradient-to-br from-[#4a7c9e]/10 to-[#6bb6a0]/10 rounded-2xl p-5 border border-[var(--chart-1)]/20"
        >
          <h3 className="text-foreground mb-4">This Week</h3>
          <div className="grid grid-cols-3 gap-4">
            <div>
              <p className="text-xs text-muted-foreground mb-1">Total</p>
              <p className="text-2xl text-foreground">{totalInterventions}</p>
            </div>
            <div>
              <p className="text-xs text-muted-foreground mb-1">Success Rate</p>
              <p className="text-2xl text-[var(--success)]">{successRate}%</p>
            </div>
            <div>
              <p className="text-xs text-muted-foreground mb-1">Avg Duration</p>
              <p className="text-2xl text-foreground">{avgDuration.toFixed(1)}<span className="text-sm text-muted-foreground ml-0.5">min</span></p>
            </div>
          </div>
        </motion.div>

        {/* Filter Buttons */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2, duration: 0.4 }}
          className="flex items-center gap-2"
        >
          <Filter className="w-4 h-4 text-muted-foreground" />
          <div className="flex gap-2 flex-1 overflow-x-auto">
            {(['today', 'week', 'month', 'all'] as const).map((period) => (
              <button
                key={period}
                onClick={() => setFilterPeriod(period)}
                className={`px-3 py-1.5 rounded-lg text-sm whitespace-nowrap transition-all ${
                  filterPeriod === period
                    ? 'bg-primary text-primary-foreground'
                    : 'bg-secondary text-secondary-foreground'
                }`}
              >
                {period === 'today' ? 'Today' : period === 'week' ? 'This Week' : period === 'month' ? 'This Month' : 'All Time'}
              </button>
            ))}
          </div>
        </motion.div>

        {/* Timeline */}
        <div className="space-y-4">
          {Object.entries(groupedInterventions).map(([dateKey, dayInterventions], groupIdx) => (
            <motion.div
              key={dateKey}
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.3 + groupIdx * 0.1, duration: 0.4 }}
              className="space-y-3"
            >
              {/* Date Header */}
              <div className="flex items-center gap-2 sticky top-0 bg-background py-2">
                <Calendar className="w-4 h-4 text-muted-foreground" />
                <h4 className="text-sm font-medium text-foreground">{formatDate(dayInterventions[0].timestamp)}</h4>
                <div className="flex-1 h-px bg-border" />
              </div>

              {/* Intervention Cards */}
              <div className="space-y-3 pl-4 border-l-2 border-border">
                {dayInterventions.map((intervention, idx) => {
                  const typeConfig = interventionTypeConfig[intervention.type];
                  const resultCfg = resultConfig[intervention.result];

                  return (
                    <div key={intervention.id} className="relative">
                      {/* Timeline dot */}
                      <div className="absolute -left-[25px] top-5 w-4 h-4 rounded-full bg-background border-2 border-primary" />

                      {/* Card */}
                      <button
                        onClick={() => onEventClick?.(intervention.id)}
                        className="w-full bg-card rounded-2xl p-4 border border-border space-y-3 text-left hover:bg-secondary transition-colors"
                      >
                        {/* Header */}
                        <div className="flex items-start justify-between">
                          <div className="flex items-center gap-2">
                            <div className={`w-8 h-8 rounded-lg ${typeConfig.bg} ${typeConfig.color} flex items-center justify-center`}>
                              {typeConfig.icon}
                            </div>
                            <div>
                              <h5 className="text-card-foreground">{typeConfig.label}</h5>
                              <div className="flex items-center gap-1.5 text-xs text-muted-foreground">
                                <Clock className="w-3 h-3" />
                                <span>{formatTime(intervention.timestamp)}</span>
                              </div>
                            </div>
                          </div>
                          <div className={`flex items-center gap-1 px-2 py-1 rounded-full ${resultCfg.bg} ${resultCfg.color} text-xs`}>
                            {resultCfg.icon}
                            <span>{resultCfg.label}</span>
                          </div>
                        </div>

                        {/* Details */}
                        <div className="space-y-2 text-sm">
                          <div className="flex items-center justify-between">
                            <span className="text-muted-foreground">Detected issue</span>
                            <span className="text-foreground">{intervention.detectedIssue}</span>
                          </div>
                          <div className="flex items-center justify-between">
                            <span className="text-muted-foreground">Duration</span>
                            <span className="text-foreground">{intervention.duration} min</span>
                          </div>
                          {intervention.recoveryTime && (
                            <div className="flex items-center justify-between">
                              <span className="text-muted-foreground">Recovery time</span>
                              <span className="text-foreground">{intervention.recoveryTime} min</span>
                            </div>
                          )}
                        </div>

                        {/* Notes */}
                        {intervention.notes && (
                          <div className="pt-2 border-t border-border">
                            <p className="text-xs text-muted-foreground italic">{intervention.notes}</p>
                          </div>
                        )}

                        {/* Effectiveness Indicator */}
                        {intervention.result === 'effective' && intervention.recoveryTime && (
                          <div className="pt-2 border-t border-border">
                            <div className="flex items-center gap-2 text-xs text-[var(--success)]">
                              <CheckCircle className="w-3 h-3" />
                              <span>Returned to baseline successfully</span>
                            </div>
                          </div>
                        )}
                      </button>
                    </div>
                  );
                })}
              </div>
            </motion.div>
          ))}
        </div>

        {/* Empty State */}
        {interventions.length === 0 && (
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.3, duration: 0.4 }}
            className="bg-card rounded-2xl p-8 border border-border text-center"
          >
            <div className="w-16 h-16 rounded-full bg-muted mx-auto mb-4 flex items-center justify-center">
              <Clock className="w-8 h-8 text-muted-foreground" />
            </div>
            <h3 className="text-card-foreground mb-2">No Interventions Yet</h3>
            <p className="text-sm text-muted-foreground">
              Your intervention history will appear here as the system provides support.
            </p>
          </motion.div>
        )}
      </div>
    </div>
  );
}
