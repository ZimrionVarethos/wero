export const ACTIVE_CLAIMS = ['OFFERED','ACCEPTED','EN_ROUTE','ARRIVED'];
export function canRespond(from: string, to: string): boolean {
  return ({ OFFERED:['ACCEPTED','DECLINED'], ACCEPTED:['EN_ROUTE','RELEASED'], EN_ROUTE:['ARRIVED','RELEASED'], ARRIVED:['RELEASED'] } as Record<string,string[]>)[from]?.includes(to) ?? false;
}
