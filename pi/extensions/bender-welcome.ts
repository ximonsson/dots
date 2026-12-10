import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

const assetPaths = [fileURLToPath(new URL("../bender-smoking.ansi", import.meta.url)), join(process.cwd(), ".dots", "pi", "bender-smoking.ansi")];
const artPath = assetPaths.find((path) => existsSync(path));
if (!artPath) throw new Error("Missing .dots/pi/bender-smoking.ansi");
const art = readFileSync(artPath, "utf8").trimEnd().split("\n");
const artWidth = 64;
const bubbleWidth = 52;
const panelHeight = art.length;

function renderPanel(): string[] {
	const panel = Array(panelHeight).fill(" ");
	panel[0] = ".-----------------------------.";
	panel[1] = "| Hello, meatbag.             |";
	panel[2] = "| What are we breaking today? |";
	panel[3] = "'------.----------------------'";
	panel[4] = "      /";
	panel[5] = "     /";
	return panel;
}

function setHeader(ctx: ExtensionContext): void {
	const panel = renderPanel();
	ctx.ui.setHeader((_tui, theme) => ({
		render(width: number): string[] {
			// shortcut: hide side panel below 118 columns; add resized art if narrow terminals matter.
			if (width < artWidth + bubbleWidth + 2) return art.map((row) => truncateToWidth(row, width, ""));
			return art.map((row, i) => row + " ".repeat(Math.max(0, artWidth - visibleWidth(row))) + "  " + theme.fg("text", panel[i]));
		},
		invalidate() {},
	}));
}

export default function (pi: ExtensionAPI) {
	pi.on("session_start", (_event, ctx) => {
		if (ctx.mode === "tui") setHeader(ctx);
	});
}
