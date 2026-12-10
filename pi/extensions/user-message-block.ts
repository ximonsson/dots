import { UserMessageComponent, type ExtensionAPI } from "@earendil-works/pi-coding-agent";

const patchKey = Symbol.for("pi.user-message-block.render");
const zoneStart = "\x1b]133;A\x07";
type RenderState = { marker: () => string };

export default function (pi: ExtensionAPI) {
	const prototype = UserMessageComponent.prototype;
	let state = Reflect.get(prototype, patchKey) as RenderState | undefined;

	if (!state) {
		state = { marker: () => "\x1b[38;2;173;92;124m▌\x1b[39m" };
		const originalRender = prototype.render;
		prototype.render = function (width: number): string[] {
			if (width < 2) return originalRender.call(this, width);
			const marker = state!.marker();
			return originalRender.call(this, width - 1).map((line, index) => {
				if (index === 0 && line.startsWith(zoneStart)) {
					return zoneStart + marker + line.slice(zoneStart.length);
				}
				return marker + line;
			});
		};
		Reflect.set(prototype, patchKey, state);
	}

	pi.on("session_start", (_event, ctx) => {
		if (ctx.mode === "tui") {
			const marker = ctx.ui.theme.fg("borderAccent", " ▍");
			state!.marker = () => marker;
		}
	});
}
