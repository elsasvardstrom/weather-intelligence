export type Variable = 'temperature' | 'wind';
export type Metric = 'MAE' | 'RMSE' | 'Bias' | 'Hit';
export type Source = 'observed' | 'smhi' | 'yr';
export type Triplet = [number | null, number | null, number | null];
export type Station = {
  id: number; name: string; environment: string; lat: number; lon: number; elevation: number;
};
export type Result = {
  id: number; variable: Variable; n?: number;
  dm1: number; p1: number; dm2: number; p2: number;
  delta: number | null; mde: number | null;
} & Record<`${'smhi' | 'yr'}${Metric}`, number>;

export type Study = {
  hours: string[]; stations: Station[];
  series: Record<string, Record<Variable, Triplet[]>>;
  results: Result[]; reference: Result[];
};

export const names: Record<Source, string> = { observed: 'Observed', smhi: 'SMHI', yr: 'Yr / MET Norway' };
export const colors: Record<Source, string> = { observed: '#181b36', smhi: '#3255dd', yr: '#d36b39' };
export const environments: Record<string, string> = {
  'Mountain & alpine': '#3255dd', 'Coastal & archipelago': '#167f79',
  'Maritime outposts': '#a34f91', Urban: '#b25629',
};
export const metrics: Record<Metric, string> = {
  MAE: 'Mean absolute error', RMSE: 'Root mean squared error',
  Bias: 'Mean signed error', Hit: 'Hit rate',
};
export const variableNames: Record<Variable, string> = { temperature: 'Temperature', wind: 'Wind speed' };
export const fmt = (value: number | null | undefined, precision = 3) =>
  value == null ? '—' : value.toFixed(precision);

export function downloadCsv(filename: string, rows: (string | number | null)[][]) {
  const csv = rows.map(row => row.map(value =>
    typeof value === 'string' ? '"' + value.replaceAll('"', '""') + '"' : value ?? '',
  ).join(',')).join('\n');
  const url = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8' }));
  const link = document.createElement('a');
  link.href = url;
  link.download = filename;
  link.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}
