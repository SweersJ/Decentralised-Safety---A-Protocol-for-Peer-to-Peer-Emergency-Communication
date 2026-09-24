#!/usr/bin/env python3
"""GUI for converting Kroki Bytefield source files to SVG."""

from __future__ import annotations

import threading
import tkinter as tk
import re
from pathlib import Path
from tkinter import filedialog, messagebox, ttk
from tkinter.scrolledtext import ScrolledText
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen


DEFAULT_ENDPOINT = "https://kroki.io/bytefield/svg"
MINIMUM_BOX_WIDTH = 15
LABEL_CHARACTER_WIDTH = 9
LINE_HEIGHT = 30
MULTILINE_LABEL_DEFINITION = r'''(defn multiline-label [s]
    (let [lines (clojure.string/split s #"\n")]
        (fn [left top width height]
            (let [cx (+ left (/ width 2))
                        cy (+ top (/ height 2))
                        line-height 18
                        start-y (- cy
                                             (/ (* (dec (count lines))
                                                         line-height)
                                                    2))]
                (append-svg
                    (concat
                        [:text {:text-anchor "middle"}]
                        (map-indexed
                            (fn [i line]
                                [:tspan
                                 {:x cx
                                    :y (+ start-y (* i line-height))}
                                 line])
                            lines)))))))'''
BYTEFIELD_ENVIRONMENT_RE = re.compile(
    r"\\begin\{bytefield\}(?:\[[^]]*\])?\s*\{(\d+)\}(.*?)\\end\{bytefield\}",
    re.DOTALL,
)


def balanced_argument(text: str, start: int) -> tuple[str, int]:
    if start >= len(text) or text[start] != "{":
        raise ValueError("Expected a brace-delimited argument")
    depth = 0
    for index in range(start, len(text)):
        if text[index] == "{":
            depth += 1
        elif text[index] == "}":
            depth -= 1
            if depth == 0:
                return text[start + 1:index], index + 1
    raise ValueError("Unclosed brace-delimited argument")


def parse_optional(text: str, index: int) -> tuple[str | None, int]:
    while index < len(text) and text[index].isspace():
        index += 1
    if index >= len(text) or text[index] != "[":
        return None, index
    end = text.find("]", index + 1)
    if end < 0:
        raise ValueError("Unclosed optional command argument")
    return text[index + 1:end], end + 1


def clean_label(label: str) -> str:
    label = label.replace("\\\\", "\n")
    label = label.replace(r"\kibi\byte", "KiB")
    label = label.replace(r"\byte", "B")
    label = re.sub(r"\\texttt\{([^{}]*)\}", r"\1", label)
    label = re.sub(r"\\acrshort\{([^{}]*)\}", lambda match: match.group(1).upper(), label)
    label = re.sub(r"\\SIrange\{([^{}]*)\}\{([^{}]*)\}\{([^{}]*)\}", r"\1 \3 to \2 \3", label)
    label = re.sub(r"\\SI\{([^{}]*)\}\{([^{}]*)\}", r"\1 \2", label)
    label = re.sub(r"\\text\{([^{}]*)\}", r"\1", label)
    label = label.replace(r"\dots", "...")
    label = re.sub(r"\\footnotesize", "", label)
    label = label.replace(r"\,", " ")
    label = label.replace(r"$", " ")
    label = label.replace("{``", '"').replace("''}", '"')
    label = label.replace("``", '"').replace("''", '"')
    label = re.sub(r"\\([A-Za-z]+)", r"\1", label)
    label = label.replace("~", " ")
    return "\n".join(re.sub(r"[ \t]+", " ", line).strip() for line in label.splitlines()).strip()


def split_rows(body: str) -> list[str]:
    rows, start, depth, index = [], 0, 0, 0
    while index < len(body) - 1:
        if body[index] == "{":
            depth += 1
        elif body[index] == "}":
            depth -= 1
        elif body[index:index + 2] == "\\\\" and depth == 0:
            rows.append(body[start:index])
            start = index + 2
            index += 1
        index += 1
    rows.append(body[start:])
    return rows


def split_cells(row: str) -> list[str]:
    cells, start, depth = [], 0, 0
    for index, char in enumerate(row):
        if char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
        elif char == "&" and depth == 0:
            cells.append(row[start:index])
            start = index + 1
    cells.append(row[start:])
    return cells


def bytefield_attributes(optional: str | None) -> list[str]:
    if not optional:
        return []
    attributes = []
    if "lrt" in optional:
        attributes.append(":box-above")
    elif "lrb" in optional:
        attributes.append(":box-below")
    return attributes


def bytefield_label_expression(label: str, span: int) -> str:
    escaped_label = label.replace("\n", r"\n").replace('"', '\\"')
    if "\n" not in label:
        return f'(text "{escaped_label}")'
    return f'(multiline-label "{escaped_label}")'


def latex_to_bytefield(source: str) -> tuple[str, list[str]]:
    environments = list(BYTEFIELD_ENVIRONMENT_RE.finditer(source))
    if not environments:
        raise ValueError("No LaTeX bytefield environment was found")
    warnings: list[str] = []
    widths_in_bits = [int(match.group(1)) for match in environments]
    if len(widths_in_bits) == 1:
        boxes_per_row = (widths_in_bits[0] + 7) // 8
    else:
        # Multiple LaTeX environments are combined into one source, while
        # bytefield-svg has one global row width and sixteen default labels.
        boxes_per_row = 16
    output: list[str] = [
        "; Generated from LaTeX bytefield syntax.",
        "; Note: Bytefield spans convert LaTeX bit-column widths to bytes.",
        '(def svg-attrs {:style "background-color:white"})',
        f"(def column-labels (mapv #(number-as-hex % 2) (range {boxes_per_row})))",
        f"(def boxes-per-row {boxes_per_row})",
        "",
    ]
    box_width = MINIMUM_BOX_WIDTH
    box_height = 0
    multiline_label_needed = False
    output.append("(draw-column-headers)")
    for environment_number, match in enumerate(environments, start=1):
        body = re.sub(r"(?<!\\)%[^\n]*", "", match.group(2))
        body = re.sub(r"\\begin\{rightwordgroup\}\{[^{}]*\}|\\end\{rightwordgroup\}", "", body)
        body = re.sub(r"\\bitheader\s*\{[^{}]*\}", "", body)
        for row in split_rows(body):
            row_output: list[str] = []
            for cell in split_cells(row):
                index = 0
                while index < len(cell):
                    if cell[index] != "\\":
                        index += 1
                        continue
                    command_match = re.match(r"\\(bitbox|wordbox)", cell[index:])
                    if not command_match:
                        index += 1
                        continue
                    command = command_match.group(1)
                    cursor = index + command_match.end()
                    optional, cursor = parse_optional(cell, cursor)
                    while cursor < len(cell) and cell[cursor].isspace():
                        cursor += 1
                    width_text, cursor = balanced_argument(cell, cursor)
                    trailing_optional, cursor = parse_optional(cell, cursor)
                    optional = trailing_optional or optional
                    while cursor < len(cell) and cell[cursor].isspace():
                        cursor += 1
                    label, index = balanced_argument(cell, cursor)
                    width = int(width_text)
                    bits = width * (32 if command == "wordbox" else 1)
                    span = max(1, (bits + 7) // 8)
                    cleaned_label = clean_label(label)
                    label_lines = cleaned_label.splitlines()
                    label_width = max((len(line) for line in label_lines), default=0)
                    box_height = max(box_height, len(label_lines) * LINE_HEIGHT)
                    multiline_label_needed |= len(label_lines) > 1
                    cleaned = cleaned_label.replace("\n", r"\n").replace('"', '\\"')
                    if command == "wordbox":
                        if cleaned:
                            row_output.append(
                                f'(draw-gap "{cleaned}" {{:min-label-columns {boxes_per_row}}})'
                            )
                        continue
                    box_width = max(
                        box_width,
                        (label_width * LABEL_CHARACTER_WIDTH + span - 1) // span,
                    )
                    attrs = bytefield_attributes(optional)
                    span_attributes = [f"{{:span {span}}}"] if span > 1 else []
                    attr_expression = " [" + " ".join(span_attributes + attrs) + "]"
                    label_expression = (
                        bytefield_label_expression(cleaned_label, span) if cleaned_label else "nil"
                    )
                    row_output.append(f"(draw-box {label_expression}{attr_expression})")
            if row_output:
                output.extend(row_output)
                if not any(line.startswith("(draw-gap ") for line in row_output):
                    output.append("(next-row)")
    if output[-1] == "(next-row)":
        output.pop()
    output[5] = f"(def box-width {box_width})"
    output.insert(6, f"(def row-height {box_height})")
    if multiline_label_needed:
        output.insert(7, MULTILINE_LABEL_DEFINITION)
    output.append("(draw-bottom)")
    return "\n".join(output) + "\n", warnings


def render_svg_source(source: bytes, output_path: Path, endpoint: str) -> None:
    request = Request(
        endpoint,
        data=source,
        headers={
            "Accept": "image/svg+xml",
            "Content-Type": "text/plain; charset=utf-8",
            "User-Agent": "bytefield-runner/1.0",
        },
        method="POST",
    )
    with urlopen(request, timeout=60) as response:
        svg = response.read()
    if b"<svg" not in svg:
        raise ValueError("Kroki returned a response that does not contain SVG")
    output_path.write_bytes(svg)


def render_svg(source_path: Path, output_path: Path, endpoint: str) -> None:
    render_svg_source(source_path.read_bytes(), output_path, endpoint)


class BytefieldApp(tk.Tk):
    def __init__(self) -> None:
        super().__init__()
        self.title("Bytefield runner")
        self.state("zoomed")
        self.minsize(620, 400)
        self.files: list[Path] = []
        self.output_dir = tk.StringVar(value=str(Path.cwd()))
        self.endpoint = tk.StringVar(value=DEFAULT_ENDPOINT)
        self._build_ui()

    def _build_ui(self) -> None:
        self.columnconfigure(0, weight=1)
        self.rowconfigure(4, weight=1)

        latex_frame = ttk.LabelFrame(self, text="Convert LaTeX bytefield")
        latex_frame.grid(row=0, column=0, padx=12, pady=6, sticky="nsew")
        latex_frame.columnconfigure(0, weight=1)
        latex_frame.rowconfigure(0, weight=1)
        self.latex_input = ScrolledText(latex_frame, height=7, wrap="none")
        self.latex_input.grid(row=0, column=0, columnspan=3, padx=8, pady=8, sticky="nsew")
        latex_buttons = ttk.Frame(latex_frame)
        latex_buttons.grid(row=1, column=0, columnspan=3, padx=8, pady=(0, 8), sticky="w")
        ttk.Button(latex_buttons, text="Load .tex", command=self.load_latex).pack(side="left", padx=(0, 6))
        ttk.Button(latex_buttons, text="Convert to .bytefield", command=self.convert_latex).pack(side="left", padx=(0, 6))
        ttk.Button(latex_buttons, text="Convert and export SVG", command=self.convert_latex_and_export).pack(side="left")

        files_frame = ttk.LabelFrame(self, text="Bytefield files")
        files_frame.grid(row=1, column=0, padx=12, pady=(12, 6), sticky="nsew")
        files_frame.columnconfigure(0, weight=1)
        files_frame.rowconfigure(0, weight=1)

        self.file_list = tk.Listbox(files_frame, height=7, selectmode=tk.EXTENDED)
        self.file_list.grid(row=0, column=0, padx=8, pady=8, sticky="nsew")
        file_scroll = ttk.Scrollbar(files_frame, orient="vertical", command=self.file_list.yview)
        file_scroll.grid(row=0, column=1, pady=8, sticky="ns")
        self.file_list.configure(yscrollcommand=file_scroll.set)

        file_buttons = ttk.Frame(files_frame)
        file_buttons.grid(row=1, column=0, columnspan=2, padx=8, pady=(0, 8), sticky="w")
        ttk.Button(file_buttons, text="Add .bytefield files", command=self.add_files).pack(side="left", padx=(0, 6))
        ttk.Button(file_buttons, text="Add folder", command=self.add_folder).pack(side="left", padx=(0, 6))
        ttk.Button(file_buttons, text="Remove selected", command=self.remove_selected).pack(side="left")

        options = ttk.LabelFrame(self, text="Export options")
        options.grid(row=2, column=0, padx=12, pady=6, sticky="ew")
        options.columnconfigure(1, weight=1)
        ttk.Label(options, text="Output folder:").grid(row=0, column=0, padx=8, pady=8, sticky="w")
        ttk.Entry(options, textvariable=self.output_dir).grid(row=0, column=1, padx=8, pady=8, sticky="ew")
        ttk.Button(options, text="Browse", command=self.choose_output_dir).grid(row=0, column=2, padx=(0, 8), pady=8)
        ttk.Label(options, text="Kroki endpoint:").grid(row=1, column=0, padx=8, pady=(0, 8), sticky="w")
        ttk.Entry(options, textvariable=self.endpoint).grid(row=1, column=1, columnspan=2, padx=8, pady=(0, 8), sticky="ew")

        actions = ttk.Frame(self)
        actions.grid(row=3, column=0, padx=12, pady=6, sticky="ew")
        self.export_button = ttk.Button(actions, text="Export SVG", command=self.start_export)
        self.export_button.pack(side="left")
        self.progress = ttk.Progressbar(actions, mode="indeterminate")
        self.progress.pack(side="left", fill="x", expand=True, padx=(12, 0))

        log_frame = ttk.LabelFrame(self, text="Output")
        log_frame.grid(row=4, column=0, padx=12, pady=(6, 12), sticky="nsew")
        log_frame.columnconfigure(0, weight=1)
        log_frame.rowconfigure(0, weight=1)
        self.log = tk.Text(log_frame, state="disabled", wrap="word")
        self.log.grid(row=0, column=0, padx=8, pady=8, sticky="nsew")

    def load_latex(self) -> None:
        selected = filedialog.askopenfilename(
            title="Select LaTeX file",
            filetypes=[("LaTeX files", "*.tex"), ("All files", "*.*")],
        )
        if not selected:
            return
        try:
            text = Path(selected).read_text(encoding="utf-8")
        except OSError as error:
            self.show_error("Could not load LaTeX", error)
            return
        self.latex_input.delete("1.0", tk.END)
        self.latex_input.insert("1.0", text)
        self.write_log(f"Loaded LaTeX file: {selected}")

    def convert_latex(self) -> None:
        source = self.latex_input.get("1.0", tk.END)
        try:
            bytefield_source, warnings = latex_to_bytefield(source)
        except (ValueError, OSError) as error:
            self.show_error("Could not convert LaTeX", error)
            return
        output_path = filedialog.asksaveasfilename(
            title="Save Bytefield source",
            defaultextension=".bytefield",
            filetypes=[("Bytefield files", "*.bytefield"), ("EDN files", "*.edn"), ("All files", "*.*")],
        )
        if not output_path:
            return
        try:
            Path(output_path).write_text(bytefield_source, encoding="utf-8")
        except OSError as error:
            self.show_error("Could not save Bytefield source", error)
            return
        self.write_log(f"Converted LaTeX to: {output_path}")
        for warning in warnings:
            self.write_log(f"Warning: {warning}")
        if messagebox.askyesno("Bytefield source created", "Add the new .bytefield file to the export list?"):
            self._add_paths([Path(output_path)])

    def convert_latex_and_export(self) -> None:
        source = self.latex_input.get("1.0", tk.END)
        try:
            bytefield_source, warnings = latex_to_bytefield(source)
        except ValueError as error:
            self.show_error("Could not convert LaTeX", error)
            return
        if not self.endpoint.get().strip():
            self.show_warning("Missing endpoint", "Enter a Kroki Bytefield SVG endpoint.")
            return
        output_path = filedialog.asksaveasfilename(
            title="Save SVG",
            defaultextension=".svg",
            filetypes=[("SVG files", "*.svg"), ("All files", "*.*")],
            initialdir=self.output_dir.get(),
        )
        if not output_path:
            return
        for warning in warnings:
            self.write_log(f"Warning: {warning}")
        self.start_export_task(
            self.export_sources,
            [(bytefield_source.encode("utf-8"), Path(output_path), "converted LaTeX")],
            self.endpoint.get().strip(),
        )

    def start_export_task(self, target: object, *args: object) -> None:
        self.export_button.configure(state="disabled")
        self.progress.start(10)
        threading.Thread(
            target=self.run_export_task,
            args=(target, args),
            daemon=True,
        ).start()

    def run_export_task(self, target: object, args: tuple[object, ...]) -> None:
        try:
            target(*args)  # type: ignore[operator]
        except Exception as error:
            self.after(0, self.show_error, "Export failed", error)
            self.after(0, self.export_finished, 1)

    def export_sources(
        self,
        sources: list[tuple[bytes | Path, Path, str]],
        endpoint: str,
    ) -> None:
        failures = 0
        for source, output_path, description in sources:
            try:
                if isinstance(source, Path):
                    render_svg(source, output_path, endpoint)
                else:
                    render_svg_source(source, output_path, endpoint)
                self.after(0, self.write_log, f"Exported {output_path}")
            except (HTTPError, URLError, OSError, ValueError) as error:
                failures += 1
                self.after(0, self.write_log, f"Failed {description}: {error}")
        self.after(0, self.export_finished, failures)

    def add_files(self) -> None:
        selected = filedialog.askopenfilenames(
            title="Select Bytefield files",
            filetypes=[("Bytefield files", "*.bytefield"), ("All files", "*.*")],
        )
        self._add_paths(Path(path) for path in selected)

    def add_folder(self) -> None:
        folder = filedialog.askdirectory(title="Select folder containing Bytefield files")
        if folder:
            self._add_paths(Path(path) for path in sorted(Path(folder).glob("*.bytefield")))

    def _add_paths(self, paths: object) -> None:
        for path in paths:  # type: ignore[union-attr]
            if path.suffix.lower() == ".bytefield" and path not in self.files:  # type: ignore[union-attr]
                self.files.append(path)  # type: ignore[arg-type]
                self.file_list.insert(tk.END, str(path))

    def remove_selected(self) -> None:
        selected = list(self.file_list.curselection())
        for index in reversed(selected):
            self.file_list.delete(index)
            del self.files[index]

    def choose_output_dir(self) -> None:
        folder = filedialog.askdirectory(title="Select SVG output folder")
        if folder:
            self.output_dir.set(folder)

    def write_log(self, message: str) -> None:
        self.log.configure(state="normal")
        self.log.insert(tk.END, message + "\n")
        self.log.see(tk.END)
        self.log.configure(state="disabled")

    def show_error(self, title: str, error: Exception) -> None:
        message = str(error)
        self.write_log(f"ERROR: {title}: {message}")
        messagebox.showerror(title, message)

    def show_warning(self, title: str, message: str) -> None:
        self.write_log(f"WARNING: {title}: {message}")
        messagebox.showwarning(title, message)

    def start_export(self) -> None:
        if not self.files:
            self.show_warning("No files selected", "Add at least one .bytefield file first.")
            return
        output_dir = Path(self.output_dir.get()).expanduser()
        if not self.endpoint.get().strip():
            self.show_warning("Missing endpoint", "Enter a Kroki Bytefield SVG endpoint.")
            return
        try:
            output_dir.mkdir(parents=True, exist_ok=True)
        except OSError as error:
            self.show_error("Could not create output folder", error)
            return
        self.start_export_task(self.export_files, output_dir, self.endpoint.get().strip())

    def export_files(self, output_dir: Path, endpoint: str) -> None:
        sources = [
            (source_path, output_dir / f"{source_path.stem}.svg", str(source_path))
            for source_path in self.files
        ]
        self.export_sources(sources, endpoint)

    def export_finished(self, failures: int) -> None:
        self.progress.stop()
        self.export_button.configure(state="normal")
        if failures:
            messagebox.showerror("Export finished with errors", f"{failures} file(s) failed. See the output log.")
        else:
            messagebox.showinfo("Export complete", "All Bytefield files were exported to SVG.")


if __name__ == "__main__":
    BytefieldApp().mainloop()
