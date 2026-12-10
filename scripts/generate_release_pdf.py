import sys
from fpdf import FPDF

class PDF(FPDF):
    def header(self):
        self.set_font('Helvetica', 'B', 16)
        self.set_text_color(0, 168, 150) # Aqua Splash
        self.cell(0, 10, f"iclipboard — Release Notes (v{self.version_str})", 0, 1, 'L')
        self.set_font('Helvetica', '', 10)
        self.set_text_color(85, 85, 85)
        self.cell(0, 6, "macOS Menu-Bar Clipboard Manager • Developed by yashpaliwal", 0, 1, 'L')
        self.set_draw_color(0, 168, 150)
        self.set_line_width(0.8)
        self.line(10, 25, 200, 25)
        self.ln(10)

    def footer(self):
        self.set_y(-15)
        self.set_font('Helvetica', 'I', 8)
        self.set_text_color(150, 150, 150)
        self.cell(0, 10, f"Page {self.page_no()} • Open Source under MIT License", 0, 0, 'C')

def generate_pdf(version, output_path):
    pdf = PDF()
    pdf.version_str = version
    pdf.add_page()
    pdf.set_auto_page_break(auto=True, margin=15)

    # Overview
    pdf.set_font('Helvetica', 'B', 12)
    pdf.set_text_color(17, 17, 17)
    pdf.cell(0, 8, "Overview", 0, 1, 'L')

    pdf.set_font('Helvetica', '', 10)
    pdf.set_text_color(51, 51, 51)
    overview_text = (
        f"iclipboard v{version} is a professional, lightning-fast macOS menu-bar clipboard manager "
        "designed to outperform Windows 11 clipboard history with native macOS performance, "
        "gorgeous glass-style UI, rich media caching, pinning protection, and instant search filtering."
    )
    pdf.multi_cell(0, 6, overview_text)
    pdf.ln(4)

    # What's New
    pdf.set_font('Helvetica', 'B', 12)
    pdf.set_text_color(17, 17, 17)
    pdf.cell(0, 8, "What's New & Superior Features", 0, 1, 'L')

    features = [
        "Pinned Clips Protection: Pin your important clips so they never drop off the history limit.",
        "Instant Search Filtering: Instantly filter your clipboard history as you type right inside the HUD.",
        "Launch at Login: One-click toggle in the header to automatically start iclipboard on boot.",
        "In-App Update Checker: Automatically checks GitHub releases on launch and notifies you of new updates.",
        "Rich Media Caching: Automatically caches images, videos, and files with generated thumbnails."
    ]
    for feat in features:
        pdf.set_font('Helvetica', 'B', 10)
        pdf.cell(5, 6, "•", 0, 0)
        pdf.set_font('Helvetica', '', 10)
        pdf.multi_cell(0, 6, feat)
    pdf.ln(4)

    # Bug Fixes & Improvements
    pdf.set_font('Helvetica', 'B', 12)
    pdf.set_text_color(17, 17, 17)
    pdf.cell(0, 8, "Bug Fixes & Improvements", 0, 1, 'L')

    fixes = [
        "Upgraded CI release workflows to use robust native plutil and Python JSON processing.",
        "Custom Aqua Splash (Pantone 2027) minimalist app icon with thin white border.",
        "Optimized SwiftUI glass HUD blur rendering and keyboard shortcut performance.",
        "Enhanced security-scoped bookmark resolution for protected folders (Downloads, Documents, Desktop)."
    ]
    for fix in fixes:
        pdf.set_font('Helvetica', 'B', 10)
        pdf.cell(5, 6, "•", 0, 0)
        pdf.set_font('Helvetica', '', 10)
        pdf.multi_cell(0, 6, fix)

    pdf.output(output_path)
    print(f"Release notes PDF generated at {output_path}")

if __name__ == '__main__':
    version = sys.argv[1] if len(sys.argv) > 1 else "1.0.1"
    output = sys.argv[2] if len(sys.argv) > 2 else f"iclipboard-v{version}-release-notes.pdf"
    generate_pdf(version, output)
