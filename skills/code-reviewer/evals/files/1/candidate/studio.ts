import {stock} from "./capabilities";
import {preview} from "./client-decoder";
import type {Canvas, Paper} from "./canvas";

export const canSelect = (paper: Paper) => stock.includes(paper);

export async function renameAndPreview(canvas: Canvas, title: string) {
  await canvas.rename(title);
  return preview(await canvas.read());
}
