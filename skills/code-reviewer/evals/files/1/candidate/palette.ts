import type {Canvas} from "./canvas";

export async function erase(canvas: Canvas, layer: string) {
  await canvas.remove(layer);
  return canvas.read();
}
