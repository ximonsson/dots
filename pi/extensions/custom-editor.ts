import {
	CustomEditor,
	type ExtensionAPI,
	type KeybindingsManager,
} from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth, type EditorTheme, type TUI } from "@earendil-works/pi-tui";

function isHorizontalBorder(line: string): boolean {
	const plain = line.replace(/\x1b(?:\[[0-?]*[ -/]*[@-~]|\][^\x07]*(?:\x07|\x1b\\))/g, "");
	return plain.trim().length > 0 && /^[─↑↓0-9 ]+$/.test(plain.trim());
}

class PromptEditor extends CustomEditor {
	private readonly rocket: string;
	private readonly continuation: string;

	constructor(
		tui: TUI,
		theme: EditorTheme,
		keybindings: KeybindingsManager,
		rocket: string,
		continuation: string,
	) {
		super(tui, theme, keybindings, { paddingX: 1 });
		this.rocket = rocket;
		this.continuation = continuation;
	}

	render(width: number): string[] {
		const editorWidth = Math.max(1, width);
		const lines = super
			.render(editorWidth)
			.filter((line) => !isHorizontalBorder(line))
			.map((line) => truncateToWidth(line, editorWidth, ""));

		while (lines.length < 2) {
			lines.push(" ".repeat(editorWidth));
		}

		return lines.map((line, index) => {
			const prefix = index === 0 ? this.rocket : this.continuation;
			return prefix + truncateToWidth(line, Math.max(0, editorWidth - visibleWidth(prefix)), "");
		});
	}
}

export default function(pi: ExtensionAPI) {
	pi.on("session_start", (_event, ctx) => {
		ctx.ui.setEditorComponent((tui, theme, keybindings) =>
			new PromptEditor(
				tui,
				theme,
				keybindings,
				ctx.ui.theme.fg("mdLink", " ") + " ",
				ctx.ui.theme.fg("mdLink", " ⋮") + " ",
			),
		);
	});
}
