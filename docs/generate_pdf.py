import os
from fpdf import FPDF

class ThesisQNAPDF(FPDF):
    def header(self):
        self.set_font('Helvetica', 'I', 8)
        self.set_text_color(100, 110, 120)
        self.cell(0, 5, 'MobiKD Thesis Defense Revision Guide', 0, 1, 'R')
        self.ln(3)

    def footer(self):
        self.set_y(-15)
        self.set_font('Helvetica', 'I', 8)
        self.set_text_color(128, 128, 128)
        # Page number
        self.cell(0, 10, f'Page {self.page_no()}/{{nb}}', 0, 0, 'C')

    def chapter_title(self, num, label):
        self.set_font('Helvetica', 'B', 12)
        # Primary Color: Dark Slate Blue (31, 58, 86)
        self.set_text_color(31, 58, 86)
        self.cell(0, 6, f'Question {num}: {label}', 0, 1, 'L')
        self.ln(2)

    def heading3(self, label):
        self.set_font('Helvetica', 'B', 10)
        self.set_text_color(70, 80, 95)
        self.cell(0, 6, label, 0, 1, 'L')
        self.ln(1.5)

    def body_text(self, text, bold=False):
        self.set_font('Helvetica', 'B' if bold else '', 9.5)
        self.set_text_color(40, 40, 40)
        self.multi_cell(0, 4.5, text)
        self.ln(2)

    def bullet_point(self, label, text):
        self.set_font('Helvetica', 'B', 9.5)
        self.set_text_color(40, 40, 40)
        self.write(4.5, f"  * {label}: ")
        self.set_font('Helvetica', '', 9.5)
        self.write(4.5, f"{text}\n")
        self.ln(1)

    def callout_box(self, text):
        # Draw a shaded light grey box for callouts / defense context
        self.set_fill_color(245, 247, 250)
        self.set_text_color(50, 70, 90)
        self.set_font('Helvetica', 'I', 9)
        self.multi_cell(0, 4.5, text, border=1, fill=True)
        self.ln(3)

def generate_pdf():
    pdf = ThesisQNAPDF(orientation='P', unit='mm', format='A4')
    pdf.alias_nb_pages()
    pdf.set_margins(15, 15, 15)
    pdf.add_page()

    # Document Title
    pdf.set_font('Helvetica', 'B', 16)
    pdf.set_text_color(31, 58, 86)
    pdf.cell(0, 8, 'Thesis Defense Preparation: Q&A Revision Guide', 0, 1, 'L')
    
    # Metadata Block
    pdf.set_font('Helvetica', '', 9)
    pdf.set_text_color(100, 110, 120)
    pdf.cell(0, 5, 'Project ID: CSE/FYP4/2026/MobiKD', 0, 1, 'L')
    pdf.cell(0, 5, 'Authors: Diane Ishimwe (Reg: 222014218) & Nadia Iradukunda Hirwa (Reg: 222015896)', 0, 1, 'L')
    pdf.cell(0, 5, 'Supervisors: Ndagijimana Adonia & Joseph Twayigira', 0, 1, 'L')
    pdf.ln(3)

    # Line Separator
    pdf.set_draw_color(200, 200, 200)
    pdf.line(15, pdf.get_y(), 195, pdf.get_y())
    pdf.ln(4)

    # Intro Body
    pdf.body_text('This document summarizes the official responses to the core questions raised during the thesis review concerning dataset scales, real-world data validation, and physical mobile app integration testing.')
    pdf.ln(2)

    # --- Question 1 ---
    pdf.chapter_title('1', 'CIFAR-100 was used; how many images were included in the experimentation?')
    pdf.callout_box('Defense Context: CIFAR-100 was utilized strictly during Phase 1 (Preliminary Framework Validation) to prove the algorithmic viability of the output-level logit distillation mechanism before transferring it to the specific botanical domain in Phase 2.')
    
    pdf.heading3('1. Total Image Volume')
    pdf.body_text('A total of 60,000 images compose the standard CIFAR-100 dataset:')
    pdf.bullet_point('Training & Validation Split', '50,000 images (stratified into 40,000 training and 10,000 validation images).')
    pdf.bullet_point('Testing Split', '10,000 clean test images held out strictly for final evaluation.')
    pdf.ln(2)

    pdf.heading3('2. Binary Class Split (Tree vs. Not-Tree Proxy Task)')
    pdf.body_text('To simulate the class-imbalance characteristics of localized agricultural datasets, the 100 fine-grained classes of CIFAR-100 were mapped into a binary proxy classification task:')
    
    # Table 1: CIFAR-100 Splits
    # Column widths: 35, 75, 35, 35
    pdf.set_fill_color(230, 240, 250)
    pdf.set_font('Helvetica', 'B', 9)
    pdf.set_text_color(31, 58, 86)
    pdf.cell(35, 6, 'Class Group', 1, 0, 'L', True)
    pdf.cell(75, 6, 'Description / Subclasses Included', 1, 0, 'L', True)
    pdf.cell(35, 6, 'Training Images', 1, 0, 'C', True)
    pdf.cell(35, 6, 'Testing Images', 1, 1, 'C', True)

    pdf.set_font('Helvetica', '', 8.5)
    pdf.set_text_color(40, 40, 40)
    pdf.cell(35, 6, 'Tree Class (Minority)', 1, 0, 'L')
    pdf.cell(75, 6, 'Oak, Palm, Pine, Willow, and Maple Trees', 1, 0, 'L')
    pdf.cell(35, 6, '500', 1, 0, 'C')
    pdf.cell(35, 6, '100', 1, 1, 'C')

    pdf.cell(35, 6, 'Not-Tree Class (Majority)', 1, 0, 'L')
    pdf.cell(75, 6, 'Remaining 95 unrelated categories', 1, 0, 'L')
    pdf.cell(35, 6, '49,500', 1, 0, 'C')
    pdf.cell(35, 6, '9,900', 1, 1, 'C')
    
    pdf.ln(8)

    # --- Question 2 ---
    pdf.chapter_title('2', 'Did you apply your model to a real dataset?')
    pdf.callout_box('Yes. While Phase 1 validated the framework on CIFAR-100, the primary application domain (Phase 2) was fully executed and validated using the PlantVillage dataset, which contains real-world annotated potato leaf photographs.')
    
    pdf.heading3('1. PlantVillage Disease Dataset Distribution')
    pdf.body_text('The model was trained, validated, and tested on a curated set of 2,152 annotated potato leaf images representing three pathological categories:')

    # Table 2: PlantVillage splits
    # Column widths: 45, 65, 35, 35
    pdf.set_fill_color(230, 240, 250)
    pdf.set_font('Helvetica', 'B', 9)
    pdf.set_text_color(31, 58, 86)
    pdf.cell(45, 6, 'Target Class', 1, 0, 'L', True)
    pdf.cell(65, 6, 'Causal Pathogen / Organism', 1, 0, 'L', True)
    pdf.cell(35, 6, 'Total Images', 1, 0, 'C', True)
    pdf.cell(35, 6, 'Train / Val / Test Splits', 1, 1, 'C', True)

    pdf.set_font('Helvetica', '', 8.5)
    pdf.set_text_color(40, 40, 40)
    pdf.cell(45, 6, 'Potato_Healthy', 1, 0, 'L')
    pdf.cell(65, 6, 'Control group (No pathogen)', 1, 0, 'L')
    pdf.cell(35, 6, '152', 1, 0, 'C')
    pdf.cell(35, 6, '106 / 31 / 15', 1, 1, 'C')

    pdf.cell(45, 6, 'Potato_Early_Blight', 1, 0, 'L')
    pdf.cell(65, 6, 'Alternaria solani (fungus)', 1, 0, 'L')
    pdf.cell(35, 6, '1,000', 1, 0, 'C')
    pdf.cell(35, 6, '700 / 200 / 100', 1, 1, 'C')

    pdf.cell(45, 6, 'Potato_Late_Blight', 1, 0, 'L')
    pdf.cell(65, 6, 'Phytophthora infestans (oomycete)', 1, 0, 'L')
    pdf.cell(35, 6, '1,000', 1, 0, 'C')
    pdf.cell(35, 6, '700 / 200 / 100', 1, 1, 'C')

    pdf.set_font('Helvetica', 'B', 8.5)
    pdf.cell(45, 6, 'Total', 1, 0, 'L')
    pdf.cell(65, 6, '', 1, 0, 'L')
    pdf.cell(35, 6, '2,152', 1, 0, 'C')
    pdf.cell(35, 6, '1,506 / 431 / 215', 1, 1, 'C')
    pdf.ln(2)

    pdf.heading3('2. Simulated Field Conditions (Degradation Robustness Suite)')
    pdf.body_text('To ensure the model performs reliably on real-world mobile sensors in uncontrolled outdoor environments, the 215 clean test images were duplicated and subjected to four distinct physical distortion models:')
    pdf.bullet_point('Gaussian Spatial Blur (5x5 Kernel)', 'Simulates focus deficits and hand-held camera shake.')
    pdf.bullet_point('Additive White Gaussian Noise (AWGN, sigma=0.15)', 'Models electronic sensor thermal noise common on budget CMOS cameras.')
    pdf.bullet_point('Power-Law Gamma Translation (gamma=2.5)', 'Simulates underexposure caused by crop canopy shadows and overcast sky conditions.')
    pdf.bullet_point('Combined Degradation', 'Sequential composite pipeline (Blur -> Noise -> Low-Light) representing the worst-case outdoor capture state.')
    
    pdf.add_page() # Start Question 3 on page 2 for clean layout

    # --- Question 3 ---
    pdf.chapter_title('3', 'Was the model integrated into a mobile app? Did you test it?')
    pdf.callout_box('Yes, absolutely. The optimized model was compiled as a TensorFlow Lite flatbuffer asset, embedded into a cross-platform mobile application, and successfully tested on physical low-end Android hardware.')
    
    pdf.heading3('1. Mobile Integration Stack')
    pdf.bullet_point('UI Framework', 'Flutter SDK, compiling to native ARM machine code to ensure smooth rendering on low-tier processors.')
    pdf.bullet_point('Inference Wrapper', 'flutter_litert (v2.4.0), establishing a C++ Foreign Function Interface (FFI) bridge to feed raw camera pixel byte buffers directly to the model inputs without duplicating memory allocations.')
    pdf.bullet_point('Model Optimization', 'Compressed using INT8 Post-Training Quantization (PTQ) down to a binary size of 3.8 MB (comfortably within the strict < 5 MB memory constraint).')
    pdf.ln(2)

    pdf.heading3('2. Empirical Hardware Testing Benchmarks')
    pdf.body_text('Testing was conducted on a physical Samsung Galaxy A07 smartphone representing the typical entry-level hardware accessible to rural Rwandan smallholders:')
    
    # Table 3: Hardware testing specs
    # Column widths: 55, 125
    pdf.set_fill_color(230, 240, 250)
    pdf.set_font('Helvetica', 'B', 9)
    pdf.set_text_color(31, 58, 86)
    pdf.cell(55, 6, 'Metric / Parameter', 1, 0, 'L', True)
    pdf.cell(125, 6, 'Value / Observed Performance Details', 1, 1, 'L', True)

    pdf.set_font('Helvetica', '', 8.5)
    pdf.set_text_color(40, 40, 40)
    pdf.cell(55, 6, 'Target Device Specifications', 1, 0, 'L')
    pdf.cell(125, 6, 'Samsung Galaxy A07 (Exynos 850 Octa-Core SoC, 2 GB System RAM, Android 11 OS)', 1, 1, 'L')

    pdf.cell(55, 6, 'Model Binary Size', 1, 0, 'L')
    pdf.cell(125, 6, '3.8 MB (INT8 Quantized TFLite flatbuffer asset)', 1, 1, 'L')

    pdf.cell(55, 6, 'Inference Latency', 1, 0, 'L')
    pdf.cell(125, 6, '1.6 seconds average (Encompasses image load, resize to 64x64, model run, and UI update)', 1, 1, 'L')

    pdf.cell(55, 6, 'Offline Autonomy', 1, 0, 'L')
    pdf.cell(125, 6, '100% Offline (Zero external cloud calls or internet data dependency)', 1, 1, 'L')

    pdf.cell(55, 6, 'Diagnostic Accuracy', 1, 0, 'L')
    pdf.cell(125, 6, '88.6% Classification Accuracy maintained on device', 1, 1, 'L')

    pdf.cell(55, 6, 'System Stability', 1, 0, 'L')
    pdf.cell(125, 6, 'Pass. Low runtime memory footprint does not trigger Android Low-Memory Killer (LMK)', 1, 1, 'L')

    pdf.ln(10)
    pdf.set_draw_color(220, 220, 220)
    pdf.line(15, pdf.get_y(), 195, pdf.get_y())
    pdf.ln(4)
    pdf.set_font('Helvetica', 'I', 8)
    pdf.set_text_color(128, 128, 128)
    pdf.cell(0, 5, 'Generated programmatically via fpdf2 compiler in MobiKD repository environment.', 0, 1, 'C')

    output_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'defense_qna.pdf')
    pdf.output(output_path)
    print(f"Generated PDF successfully: {output_path}")

if __name__ == '__main__':
    generate_pdf()
