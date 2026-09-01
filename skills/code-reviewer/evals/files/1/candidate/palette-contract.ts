import type {Canvas, Sheet} from "./canvas";

export type Eraser = (canvas: Canvas, layer: string) =>
  Promise<{ sheet: Sheet; detachedMasks: string[] }>;
