import os
import sys
from reportlab.lib.pagesizes import letter
from reportlab.lib import colors
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, HRFlowable
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle

def generate_pdf(version, output_path):
    doc = SimpleDocTemplate(
        output_path,
        pagesize=letter,
        rightMargin=54, leftMargin=54,
        topMargin=54, bottomMargin=54
    )

    styles = getSampleStyleSheet()

    title_style = ParagraphStyle(
        'DocTitle',
        parent=styles['Heading1'],
        fontName='Helvetica-Bold',
        fontSize=24,
        leading=28,
        textColor=colors.HexColor('#00A896')
    )

    subtitle_style = ParagraphStyle(
        'DocSubtitle',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=12,
        leading=16,
        textColor=colors.HexColor('#555555')
    )

    heading_style = ParagraphStyle(
        'SectionHeading',
        parent=styles['Heading2'],
        fontName='Helvetica-Bold',
        fontSize=14,
        leading=18,
        textColor=colors.HexColor('#111111'),
        spaceBefore=14,
        spaceAfter=6
    )

    body_style = ParagraphStyle(
        'BodyDark',
        parent=styles['BodyText'],
        fontName='Helvetica',
        fontSize=10,
        leading=15,
        textColor=colors.HexColor('#333333'),
        spaceAfter=8
    )

    story = []

    # Header
    story.append(Paragraph(f"iclipboard — Release Notes (v{version})", title_style))
    story.append(Spacer(1, 4))
    story.append(Paragraph("macOS Menu-Bar Clipboard Manager • Developed by yashpaliwal", subtitle_style))
    story.append(Spacer(1, 10))
    story.append(HRFlowable(width="100%", thickness=1.5, color=colors.HexColor('#00A896'), spaceAfter=14))

    # Overview
    story.append(Paragraph("Overview", heading_style))
    story.append(Paragraph(
        f"<b>iclipboard v{version}</b> is a professional, lightning-fast macOS menu-bar clipboard manager designed to outperform Windows 11 clipboard history with native macOS performance, gorgeous glass-style UI, rich media caching, pinning protection, and instant search filtering.",
        body_style
    ))

    # What's New & Superior Features
    story.append(Paragraph("What's New & Key Features", heading_style))
    features = [
        "<b>Pinned Clips Protection:</b> Pin your most important clips so they never drop off the FIFO history limit.",
        "<b>Instant Search Filtering:</b> Instantly filter your clipboard history as you type right inside the HUD.",
        "<b>Launch at Login:</b> One-click toggle in the header to automatically start iclipboard when your Mac boots up.",
        "<b>In-App Update Checker:</b> Automatically checks GitHub releases on launch and notifies you when a newer version is ready.",
        "<b>Rich Media Caching:</b> Automatically caches images, videos, and files with generated thumbnails using security-scoped bookmarks.",
        "<b>One-Click Uninstaller:</b> Cleanly unregisters hotkeys and moves the app to Trash directly from the menu bar."
    ]
    for feat in features:
        story.append(Paragraph(f"• {feat}", body_style))

    # Bug Fixes & Improvements
    story.append(Paragraph("Bug Fixes & Improvements", heading_style))
    fixes = [
        "Upgraded CI release workflows to use robust native plutil and Python JSON processing.",
        "Custom Aqua Splash (Pantone 2027) minimalist app icon with thin white border.",
        "Optimized SwiftUI glass HUD blur rendering and keyboard shortcut performance.",
        "Enhanced security-scoped bookmark resolution for protected folders (Downloads, Documents, Desktop)."
    ]
    for fix in fixes:
        story.append(Paragraph(f"• {fix}", body_style))

    story.append(Spacer(1, 20))
    story.append(HRFlowable(width="100%", thickness=0.5, color=colors.HexColor('#CCCCCC'), spaceAfter=10))
    story.append(Paragraph("Thank you for using iclipboard! Open source under the MIT License.", ParagraphStyle('Footer', parent=body_style, fontSize=8, textColor=colors.HexColor('#888888'))))

    doc.build(story)
    print(f"Release notes PDF generated at {output_path}")

if __name__ == '__main__':
    version = sys.argv[1] if len(sys.argv) > 1 else "1.0.1"
    output = sys.argv[2] if len(sys.argv) > 2 else f"iclipboard-v{version}-release-notes.pdf"
    generate_pdf(version, output)
