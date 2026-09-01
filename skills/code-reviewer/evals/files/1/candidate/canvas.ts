export type Paper = "square" | "portrait" | "panorama";
export type Sheet = { title: string; layers: string[] };
export interface Canvas {
  remove(layer: string): Promise<string[]>;
  rename(title: string): Promise<void>;
  read(): Promise<Sheet>;
}
export const validTitle = (title: string) => title.length <= 72;
