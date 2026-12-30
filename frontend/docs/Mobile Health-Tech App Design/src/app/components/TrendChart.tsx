import { LineChart, Line, XAxis, YAxis, ResponsiveContainer, Tooltip } from 'recharts';

const data = [
  { time: '10:00', emg: 35, hr: 72 },
  { time: '10:30', emg: 38, hr: 75 },
  { time: '11:00', emg: 42, hr: 78 },
  { time: '11:30', emg: 45, hr: 80 },
  { time: '12:00', emg: 40, hr: 76 },
  { time: '12:30', emg: 36, hr: 73 },
  { time: '13:00', emg: 38, hr: 74 },
  { time: '13:30', emg: 41, hr: 77 },
];

export function TrendChart() {
  return (
    <div className="h-40">
      <ResponsiveContainer width="100%" height="100%">
        <LineChart data={data} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
          <XAxis
            key="x-axis"
            dataKey="time"
            tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }}
            axisLine={{ stroke: 'var(--border)' }}
            tickLine={false}
          />
          <YAxis
            key="y-axis"
            tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }}
            axisLine={{ stroke: 'var(--border)' }}
            tickLine={false}
          />
          <Tooltip
            key="tooltip"
            contentStyle={{
              backgroundColor: 'var(--card)',
              border: '1px solid var(--border)',
              borderRadius: '0.75rem',
              padding: '8px 12px',
            }}
            labelStyle={{ color: 'var(--card-foreground)', fontSize: 12 }}
            itemStyle={{ fontSize: 12 }}
          />
          <Line
            key="emg-line"
            type="monotone"
            dataKey="emg"
            stroke="var(--chart-1)"
            strokeWidth={2}
            dot={false}
            name="EMG (µV)"
          />
          <Line
            key="hr-line"
            type="monotone"
            dataKey="hr"
            stroke="var(--chart-2)"
            strokeWidth={2}
            dot={false}
            name="HR (bpm)"
          />
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
}
