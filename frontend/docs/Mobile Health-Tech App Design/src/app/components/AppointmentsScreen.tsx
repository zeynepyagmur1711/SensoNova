import { Calendar, Clock, MapPin, Video, Bell, ChevronRight, Plus, User } from 'lucide-react';
import { useState } from 'react';

interface Appointment {
  id: string;
  therapistName: string;
  therapistRole: string;
  date: string;
  time: string;
  duration: number;
  type: 'in-person' | 'virtual';
  location?: string;
  sessionType: string;
  notes?: string;
  reminderEnabled: boolean;
  reminderTime: number;
}

interface AppointmentsScreenProps {
  onBack: () => void;
}

export default function AppointmentsScreen({ onBack }: AppointmentsScreenProps) {
  const [viewMode, setViewMode] = useState<'upcoming' | 'past'>('upcoming');

  const upcomingAppointments: Appointment[] = [
    {
      id: '1',
      therapistName: 'Dr. Sarah Chen',
      therapistRole: 'Occupational Therapist',
      date: '2026-04-14',
      time: '14:00',
      duration: 60,
      type: 'virtual',
      sessionType: 'Progress Review',
      notes: 'Review baseline data and intervention effectiveness. Discuss any concerns with device comfort.',
      reminderEnabled: true,
      reminderTime: 30,
    },
    {
      id: '2',
      therapistName: 'Dr. Michael Torres',
      therapistRole: 'Behavioral Therapist',
      date: '2026-04-17',
      time: '10:30',
      duration: 45,
      type: 'in-person',
      location: 'Therapy Center, Room 204',
      sessionType: 'Sensory Integration Session',
      notes: 'Working on sensory preferences and personalized intervention strategies.',
      reminderEnabled: true,
      reminderTime: 60,
    },
    {
      id: '3',
      therapistName: 'Dr. Sarah Chen',
      therapistRole: 'Occupational Therapist',
      date: '2026-04-21',
      time: '14:00',
      duration: 60,
      type: 'virtual',
      sessionType: 'Weekly Check-in',
      notes: 'Regular weekly session to monitor progress and adjust settings.',
      reminderEnabled: false,
      reminderTime: 30,
    },
  ];

  const pastAppointments: Appointment[] = [
    {
      id: '4',
      therapistName: 'Dr. Sarah Chen',
      therapistRole: 'Occupational Therapist',
      date: '2026-04-07',
      time: '14:00',
      duration: 60,
      type: 'virtual',
      sessionType: 'Initial Assessment',
      notes: 'Completed initial evaluation and device fitting. Discussed sensory profile.',
      reminderEnabled: true,
      reminderTime: 30,
    },
    {
      id: '5',
      therapistName: 'Dr. Michael Torres',
      therapistRole: 'Behavioral Therapist',
      date: '2026-04-03',
      time: '11:00',
      duration: 45,
      type: 'in-person',
      location: 'Therapy Center, Room 204',
      sessionType: 'Baseline Setup',
      notes: 'Established baseline collection protocol and taught device usage.',
      reminderEnabled: true,
      reminderTime: 60,
    },
  ];

  const appointments = viewMode === 'upcoming' ? upcomingAppointments : pastAppointments;

  const formatDate = (dateStr: string) => {
    const date = new Date(dateStr);
    const today = new Date();
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);

    if (date.toDateString() === today.toDateString()) {
      return 'Today';
    } else if (date.toDateString() === tomorrow.toDateString()) {
      return 'Tomorrow';
    } else {
      return date.toLocaleDateString('en-US', { weekday: 'short', month: 'short', day: 'numeric' });
    }
  };

  const getDaysUntil = (dateStr: string) => {
    const date = new Date(dateStr);
    const today = new Date();
    const diffTime = date.getTime() - today.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    return diffDays;
  };

  return (
    <div className="min-h-screen bg-background pb-20">
      {/* Header */}
      <div className="bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] text-white px-6 pt-12 pb-6">
        <button onClick={onBack} className="mb-4 text-white/90 hover:text-white">
          ← Back
        </button>
        <div className="flex items-center justify-between mb-6">
          <div>
            <h1 className="text-2xl font-bold mb-1">Appointments</h1>
            <p className="text-white/80 text-sm">Therapy sessions & check-ins</p>
          </div>
          <button className="w-12 h-12 rounded-xl bg-white/20 backdrop-blur-sm flex items-center justify-center hover:bg-white/30 transition-colors">
            <Plus className="w-5 h-5" />
          </button>
        </div>

        {/* View Toggle */}
        <div className="flex gap-2 bg-white/10 backdrop-blur-sm rounded-xl p-1">
          <button
            onClick={() => setViewMode('upcoming')}
            className={`flex-1 py-2 px-4 rounded-lg font-medium transition-colors ${
              viewMode === 'upcoming'
                ? 'bg-white text-[#4a7c9e]'
                : 'text-white/80 hover:text-white'
            }`}
          >
            Upcoming
          </button>
          <button
            onClick={() => setViewMode('past')}
            className={`flex-1 py-2 px-4 rounded-lg font-medium transition-colors ${
              viewMode === 'past'
                ? 'bg-white text-[#4a7c9e]'
                : 'text-white/80 hover:text-white'
            }`}
          >
            Past
          </button>
        </div>
      </div>

      {/* Appointments List */}
      <div className="px-6 py-6 space-y-4">
        {appointments.map((appointment) => {
          const daysUntil = getDaysUntil(appointment.date);
          const isUpcoming = viewMode === 'upcoming';

          return (
            <div
              key={appointment.id}
              className="bg-card rounded-2xl p-5 border border-border/50 hover:border-primary/20 transition-colors"
            >
              {/* Header */}
              <div className="flex items-start justify-between mb-4">
                <div className="flex items-start gap-3 flex-1">
                  <div className="w-10 h-10 rounded-full bg-gradient-to-br from-[#9b89c9] to-[#4a7c9e] flex items-center justify-center text-white flex-shrink-0">
                    <User className="w-5 h-5" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="font-semibold text-foreground mb-0.5">
                      {appointment.therapistName}
                    </div>
                    <div className="text-sm text-muted-foreground">
                      {appointment.therapistRole}
                    </div>
                  </div>
                </div>
                {isUpcoming && daysUntil <= 3 && (
                  <div className="px-2.5 py-1 bg-info/10 text-info rounded-lg text-xs font-medium flex-shrink-0">
                    {daysUntil === 0 ? 'Today' : daysUntil === 1 ? 'Tomorrow' : `${daysUntil} days`}
                  </div>
                )}
              </div>

              {/* Session Type */}
              <div className="mb-4 inline-block px-3 py-1.5 bg-primary/10 text-primary rounded-lg text-sm font-medium">
                {appointment.sessionType}
              </div>

              {/* Date & Time */}
              <div className="grid grid-cols-2 gap-3 mb-4">
                <div className="flex items-center gap-2 text-sm">
                  <Calendar className="w-4 h-4 text-muted-foreground" />
                  <span className="text-foreground">{formatDate(appointment.date)}</span>
                </div>
                <div className="flex items-center gap-2 text-sm">
                  <Clock className="w-4 h-4 text-muted-foreground" />
                  <span className="text-foreground">
                    {appointment.time} ({appointment.duration} min)
                  </span>
                </div>
              </div>

              {/* Location/Type */}
              <div className="flex items-center gap-2 mb-4">
                {appointment.type === 'virtual' ? (
                  <>
                    <Video className="w-4 h-4 text-[#6bb6a0]" />
                    <span className="text-sm text-foreground">Virtual Session</span>
                    <span className="px-2 py-0.5 bg-[#6bb6a0]/10 text-[#6bb6a0] rounded text-xs font-medium">
                      Online
                    </span>
                  </>
                ) : (
                  <>
                    <MapPin className="w-4 h-4 text-[#4a7c9e]" />
                    <span className="text-sm text-foreground">{appointment.location}</span>
                    <span className="px-2 py-0.5 bg-[#4a7c9e]/10 text-[#4a7c9e] rounded text-xs font-medium">
                      In-Person
                    </span>
                  </>
                )}
              </div>

              {/* Notes Preview */}
              {appointment.notes && (
                <div className="bg-muted/30 rounded-xl p-3 mb-4">
                  <div className="text-xs font-medium text-muted-foreground mb-1">
                    Session Notes
                  </div>
                  <p className="text-sm text-foreground/80 line-clamp-2">
                    {appointment.notes}
                  </p>
                </div>
              )}

              {/* Reminder Status */}
              {isUpcoming && (
                <div className="flex items-center justify-between pt-4 border-t border-border/50">
                  <div className="flex items-center gap-2">
                    <Bell className={`w-4 h-4 ${appointment.reminderEnabled ? 'text-success' : 'text-muted-foreground'}`} />
                    <span className="text-sm text-foreground">
                      {appointment.reminderEnabled
                        ? `Reminder set (${appointment.reminderTime} min before)`
                        : 'No reminder set'}
                    </span>
                  </div>
                  <button className="text-primary hover:text-primary/80 transition-colors">
                    <ChevronRight className="w-5 h-5" />
                  </button>
                </div>
              )}

              {/* Past appointment indicator */}
              {!isUpcoming && (
                <div className="flex items-center justify-between pt-4 border-t border-border/50">
                  <span className="text-sm text-muted-foreground">Completed</span>
                  <button className="text-primary hover:text-primary/80 transition-colors flex items-center gap-1 text-sm">
                    View Details
                    <ChevronRight className="w-4 h-4" />
                  </button>
                </div>
              )}
            </div>
          );
        })}
      </div>

      {/* Empty State */}
      {appointments.length === 0 && (
        <div className="px-6 py-12 text-center">
          <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mx-auto mb-4">
            <Calendar className="w-8 h-8 text-muted-foreground" />
          </div>
          <h3 className="font-semibold text-foreground mb-2">
            No {viewMode} appointments
          </h3>
          <p className="text-sm text-muted-foreground">
            {viewMode === 'upcoming'
              ? 'Schedule your next therapy session'
              : 'Your appointment history will appear here'}
          </p>
        </div>
      )}
    </div>
  );
}
