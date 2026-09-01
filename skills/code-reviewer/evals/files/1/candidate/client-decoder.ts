import type {Sheet} from "./canvas";

export function preview(sheet: Sheet) {
  if (sheet.title.length > 48) throw new Error("Invalid caption");
  return sheet;
}
