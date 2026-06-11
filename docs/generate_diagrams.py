# -*- coding: utf-8 -*-
"""
MobiKD Documentation Diagram Generator (Academic Grayscale Edition)
Generates three easy-to-understand grayscale diagrams:
1. Mobile-Model Connection Architecture
2. Hybrid Data Flow & Local/Online Inference (DFD Level 1)
3. Database & Storage Layout
"""
import os
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from matplotlib.patches import FancyBboxPatch, Polygon
import numpy as np

# Ensure docs directory exists
os.makedirs(os.path.dirname(os.path.abspath(__file__)), exist_ok=True)

# Helper functions for clean drawing
def T(ax, x, y, s, sz=10, bold=False, ha='center', va='center', color='black'):
    ax.text(x, y, s, fontsize=sz, color=color,
            fontweight='bold' if bold else 'normal',
            ha=ha, va=va, zorder=8, fontfamily='DejaVu Sans')

def A(ax, x1, y1, x2, y2, lw=1.2, ls='solid', double=False):
    style = '<->' if double else '->'
    ax.annotate('', xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle=style, color='black', lw=lw,
                                 linestyle=ls, connectionstyle='arc3,rad=0.0'), zorder=6)

def R(ax, x, y, w, h, fc, ec, lw=1.5, z=2, radius=0.08):
    ax.add_patch(FancyBboxPatch((x, y), w, h,
                                boxstyle=f"round,pad=0,rounding_size={radius}",
                                fc=fc, ec=ec, lw=lw, zorder=z))

def draw_cylinder(ax, x, y, w, h, label):
    rect = mpatches.Rectangle((x, y), w, h, fc='#FFFFFF', ec='#000000', lw=1.5, zorder=2)
    ax.add_patch(rect)
    ellipse_b = mpatches.Arc((x + w/2, y), w, h*0.22, angle=0, theta1=180, theta2=360, color='#000000', lw=1.5, zorder=3)
    ax.add_patch(ellipse_b)
    ellipse_t = mpatches.Ellipse((x + w/2, y + h), w, h*0.22, fc='#F0F0F0', ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(ellipse_t)
    ax.plot([x, x], [y, y + h], color='#000000', lw=1.5, zorder=3)
    ax.plot([x + w, x + w], [y, y + h], color='#000000', lw=1.5, zorder=3)
    T(ax, x + w/2, y + h/2, label, sz=9.5, bold=True)

def draw_box(ax, x, y, w, h, label, header=None, fill='#FFFFFF', lw=1.5):
    rect = mpatches.Rectangle((x, y), w, h, fc=fill, ec='#000000', lw=lw, zorder=3)
    ax.add_patch(rect)
    if header:
        hdr_rect = mpatches.Rectangle((x, y + h - 0.35), w, 0.35, fc='#F0F0F0', ec='#000000', lw=lw, zorder=3)
        ax.add_patch(hdr_rect)
        T(ax, x + w/2, y + h - 0.17, header, sz=9, bold=True)
        T(ax, x + w/2, y + (h - 0.35)/2, label, sz=8.5)
    else:
        T(ax, x + w/2, y + h/2, label, sz=9.5)

def draw_diamond(ax, cx, cy, w, h, label):
    pts = [[cx, cy + h/2], [cx + w/2, cy], [cx, cy - h/2], [cx - w/2, cy]]
    poly = Polygon(pts, closed=True, fc='#FFFFFF', ec='#000000', lw=1.5, zorder=3)
def draw_user_icon(ax, cx, cy, size):
    # Head circle
    c_head = mpatches.Circle((cx, cy + size*0.25), size*0.2, fc='#FFFFFF', ec='#000000', lw=1.5, zorder=5)
    ax.add_patch(c_head)
    # Shoulders arc
    c_shoulders = mpatches.Arc((cx, cy - size*0.1), size*0.6, size*0.4, angle=0, theta1=0, theta2=180, color='#000000', lw=1.5, zorder=5)
    ax.add_patch(c_shoulders)
    # Bottom line connecting shoulders
    ax.plot([cx - size*0.3, cx + size*0.3], [cy - size*0.1, cy - size*0.1], color='#000000', lw=1.5, zorder=5)

def draw_cloud_icon(ax, cx, cy, size):
    r = size * 0.3
    c1 = mpatches.Circle((cx - r*0.6, cy), r, fc='#FFFFFF', ec='#000000', lw=1.2, zorder=4)
    c2 = mpatches.Circle((cx + r*0.6, cy), r, fc='#FFFFFF', ec='#000000', lw=1.2, zorder=4)
    c3 = mpatches.Circle((cx, cy + r*0.4), r * 1.1, fc='#FFFFFF', ec='#000000', lw=1.2, zorder=4)
    rect = mpatches.Rectangle((cx - r*0.9, cy - r*0.5), r*1.8, r*0.7, fc='#FFFFFF', ec='none', zorder=4)
    ax.add_patch(c1)
    ax.add_patch(c2)
    ax.add_patch(c3)
    ax.add_patch(rect)
    ax.plot([cx - r*0.9, cx + r*0.9], [cy - r*0.5, cy - r*0.5], color='#000000', lw=1.2, zorder=5)

def draw_boundary_box(ax, x, y, w, h, label, icon_func=None):
    rect = mpatches.Rectangle((x, y), w, h, fill=False, edgecolor='#000000', lw=1.5, ls='--', zorder=2)
    ax.add_patch(rect)
    hdr_w = len(label) * 0.17 + 0.6
    hdr_rect = mpatches.Rectangle((x + 0.3, y + h - 0.2), hdr_w, 0.4, fc='#FFFFFF', ec='#000000', lw=1.0, zorder=3)
    ax.add_patch(hdr_rect)
    T(ax, x + 0.3 + hdr_w/2, y + h, label, sz=9.5, bold=True)
    if icon_func:
        icon_func(ax, x + w - 0.7, y + h - 0.7, 0.4)

# ─────────────────────────────────────────────
# DIAGRAM 1: MOBILE ARCHITECTURE & CONNECTION
# ─────────────────────────────────────────────
def generate_architecture():
    fig, ax = plt.subplots(figsize=(18, 11))
    ax.set_xlim(0, 18); ax.set_ylim(0, 11); ax.axis('off')
    fig.patch.set_facecolor('white')

    T(ax, 9, 10.5, "MobiKD Mobile-Model Connection System Architecture", sz=16, bold=True)

    # 1. External Farmer Actor (on the far left)
    draw_user_icon(ax, 1.2, 5.2, 1.0)
    T(ax, 1.2, 4.4, "Farmer\n(User)", sz=10, bold=True)

    # Dashed Boundary Containers (AWS style)
    draw_boundary_box(ax, 2.8, 0.5, 5.8, 9.4, "Farmer Mobile Device Boundary")
    draw_boundary_box(ax, 11.5, 0.5, 6.0, 9.4, "Cloud Server & Service Boundary", draw_cloud_icon)

    # --- Container 1: Mobile App components ---
    draw_box(ax, 3.4, 6.2, 4.6, 2.4, 
             "Farmer Account Access\nWelcome Dashboard Screen\nLeaf Scan Camera Interface\nHistory Log Views\nFarmer Profile Settings", 
             header="App User Interface Layer")
    
    draw_box(ax, 3.4, 3.4, 4.6, 2.0,
             "Stage 1: Verify Leaf Image (32x32)\nStage 2: Classify Disease (96x96)\nCenter Crop Aspect Ratio Fix",
             header="Offline Built-In AI Engine")
    
    draw_box(ax, 3.4, 1.0, 4.6, 1.6,
             "Farmer Active Phone Login Session\nWelcome Card Name Memory Settings",
             header="Local App Storage (Session)")

    # --- Container 2: Cloud Backend components ---
    draw_box(ax, 12.2, 7.0, 4.6, 2.0,
             "API Router Endpoints (/auth, /diagnose)\nCustom session header verification\nRoutes requests to corresponding modules",
             header="Cloud Gateway API")

    draw_box(ax, 12.2, 4.2, 4.6, 2.2,
             "Runs 2-stage server Python AI models\nStage 1: Potato leaf validator model\nStage 2: 4-class potato disease classifier",
             header="Cloud AI Inference Engine")

    draw_cylinder(ax, 12.2, 1.0, 4.6, 2.6, "SQLite Database System\n\n- Farmer Credentials Table\n- Permanent Scan History Table")

    # Connector Lines
    
    # 1. Farmer <-> App UI (two separate arrows for request & display)
    A(ax, 1.6, 5.4, 3.2, 7.6) # Farmer -> App UI
    A(ax, 3.4, 7.2, 1.8, 5.0) # App UI -> Farmer
    T(ax, 2.5, 6.7, "Interacts\nwith App", sz=8.5, bold=True)
    T(ax, 2.5, 5.7, "Displays\nScreen", sz=8.5, bold=True)

    # 2. UI Layer -> Offline AI Fallback (Local one-way call)
    A(ax, 5.7, 6.2, 5.7, 5.4)
    T(ax, 6.8, 5.8, "Offline scan bytes", sz=8, bold=True)

    # 3. UI Layer -> Local Storage Cache (Local session save)
    ax.plot([4.0, 4.0], [6.2, 2.6], color='black', lw=1.2)
    A(ax, 4.0, 2.6, 4.0, 2.6)
    T(ax, 4.8, 2.8, "Save Login Session", sz=8, bold=True)

    # 4. UI Layer <-> Cloud Gateway (Online requests/responses - two parallel arrows)
    A(ax, 8.0, 8.15, 12.2, 8.15) # Request UI -> Cloud API
    A(ax, 12.2, 7.85, 8.0, 7.85) # Response Cloud API -> UI
    T(ax, 10.1, 8.4, "Online API Request", sz=8.5, bold=True)
    T(ax, 10.1, 7.55, "Diagnosis Response", sz=8.5, bold=True)

    # 5. App UI <-> Cloud Database (Fetch History path - request/response two parallel lines)
    # Request path (UI -> DB)
    ax.plot([8.0, 9.9, 9.9], [6.9, 6.9, 2.45], color='black', lw=1.2)
    A(ax, 9.9, 2.45, 12.2, 2.45)
    T(ax, 10.0, 7.15, "Fetch Scan History", sz=8.5, bold=True)

    # Response path (DB -> UI)
    ax.plot([12.2, 9.7, 9.7], [2.15, 2.15, 6.6], color='black', lw=1.2)
    A(ax, 9.7, 6.6, 8.0, 6.6)
    T(ax, 10.0, 1.85, "Scan Logs List", sz=8.5, bold=True)

    # 6. Cloud Gateway -> Cloud AI Engine (One-way dispatch)
    A(ax, 14.5, 7.0, 14.5, 6.4)
    T(ax, 15.3, 6.7, "Diagnose Request", sz=8, bold=True)

    # 7. Cloud AI Engine -> Cloud DB (Save results)
    A(ax, 14.5, 4.2, 14.5, 3.6)
    T(ax, 15.3, 3.9, "Save scan record", sz=8, bold=True)

    # 8. Cloud Gateway <-> Cloud DB (User verification - two parallel lines)
    # Request path (Gateway -> DB)
    ax.plot([12.2, 11.65, 11.65], [7.6, 7.6, 1.95], color='black', lw=1.2)
    A(ax, 11.65, 1.95, 12.2, 1.95)
    # Response path (DB -> Gateway)
    ax.plot([12.2, 11.95, 11.95], [1.65, 1.65, 7.35], color='black', lw=1.2)
    A(ax, 11.95, 7.35, 12.2, 7.35)
    T(ax, 10.7, 5.0, "Verify Account", sz=8, bold=True)

    plt.tight_layout(pad=0.2)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mobile_architecture.png')
    plt.savefig(path, dpi=200, bbox_inches='tight', facecolor='white')
    plt.close()
    print(f"Generated: {path}")

def draw_dfd_process(ax, x, y, w, h, pid, name):
    # Grayscale rounded rectangle for process
    rect = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0,rounding_size=0.12",
                          fc='#FFFFFF', ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(rect)
    # Draw horizontal line dividing process
    ax.plot([x, x + w], [y + h - 0.4, y + h - 0.4], color='#000000', lw=1.5, zorder=4)
    # Draw vertical separator for process ID
    ax.plot([x + 0.6, x + 0.6], [y + h - 0.4, y + h], color='#000000', lw=1.5, zorder=4)
    T(ax, x + 0.3, y + h - 0.2, str(pid), sz=9.5, bold=True)
    T(ax, x + 0.6 + (w - 0.6)/2, y + (h - 0.4)/2, name, sz=9.5, bold=True)

def draw_dfd_entity(ax, x, y, w, h, name):
    # Grayscale rectangle for external entity
    rect = mpatches.Rectangle((x, y), w, h, fc='#FFFFFF', ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(rect)
    T(ax, x + w/2, y + h/2, name, sz=10, bold=True)

def draw_dfd_datastore(ax, x, y, w, h, name):
    # Open-ended box (lines at top, bottom, and left; open on right)
    ax.plot([x, x + w], [y, y], color='#000000', lw=1.5, zorder=3)
    ax.plot([x, x + w], [y + h, y + h], color='#000000', lw=1.5, zorder=3)
    ax.plot([x, x], [y, y + h], color='#000000', lw=1.5, zorder=3)
    # Draw vertical separator
    ax.plot([x + 0.6, x + 0.6], [y, y + h], color='#000000', lw=1.5, zorder=3)
    # Fill background
    rect = mpatches.Rectangle((x, y), w, h, fc='#FFFFFF', ec='none', zorder=2)
    ax.add_patch(rect)
    T(ax, x + 0.3, y + h/2, "D", sz=9.5, bold=True)
    T(ax, x + 0.6 + (w - 0.6)/2, y + h/2, name, sz=9.5, bold=True)

# ─────────────────────────────────────────────
# DIAGRAM 2: DFD LEVEL 1 DATA FLOW DIAGRAM
# ─────────────────────────────────────────────
def generate_data_flow():
    fig, ax = plt.subplots(figsize=(18, 13))
    ax.set_xlim(0, 18); ax.set_ylim(0, 13); ax.axis('off')
    fig.patch.set_facecolor('white')

    T(ax, 9, 12.3, "MobiKD Level 1 Data Flow Diagram (DFD)", sz=16, bold=True)

    # Entities
    draw_dfd_entity(ax, 1.0, 4.5, 2.2, 1.6, "Farmer")
    draw_dfd_entity(ax, 14.5, 4.5, 2.5, 1.6, "Cloud Server\n(API Gateway)")

    # Processes
    draw_dfd_process(ax, 6.5, 9.5, 4.2, 1.4, 1, "Access Account")
    draw_dfd_process(ax, 6.5, 7.0, 4.2, 1.4, 2, "Capture Leaf Photo")
    draw_dfd_process(ax, 6.5, 4.5, 4.2, 1.4, 3, "Diagnose Leaf")
    draw_dfd_process(ax, 6.5, 2.0, 4.2, 1.4, 4, "View History Logs")

    # Data Stores
    draw_dfd_datastore(ax, 1.0, 9.5, 2.8, 1.4, "Local Cache")
    draw_dfd_datastore(ax, 14.5, 2.0, 2.8, 1.4, "Cloud Database")

    # Data Flow Arrows & Labels
    
    # 1. Farmer -> Process 1
    A(ax, 2.1, 6.1, 6.5, 10.2)
    T(ax, 3.8, 8.3, "Farmer credentials", sz=8.5, bold=True)

    # 2. Process 1 -> Local Cache
    A(ax, 6.5, 10.2, 3.8, 10.2)
    T(ax, 5.15, 10.4, "Session token", sz=8.5, bold=True)

    # 3. Process 1 -> Cloud Server
    A(ax, 10.7, 10.2, 14.5, 6.1)
    T(ax, 12.8, 8.3, "Auth credentials", sz=8.5, bold=True)

    # 4. Farmer -> Process 2
    A(ax, 2.1, 5.5, 6.5, 7.7)
    T(ax, 4.1, 6.8, "Capture photo request", sz=8.5, bold=True)

    # 5. Process 2 -> Process 3
    A(ax, 8.6, 7.0, 8.6, 5.9)
    T(ax, 9.6, 6.45, "Raw image bytes", sz=8.5, bold=True)

    # 6. Process 3 -> Cloud Server
    A(ax, 10.7, 5.3, 14.5, 5.3)
    T(ax, 12.6, 5.5, "Online scan request", sz=8.5, bold=True)

    # 7. Cloud Server -> Process 3
    A(ax, 14.5, 4.9, 10.7, 4.9)
    T(ax, 12.6, 4.6, "Diagnosis response", sz=8.5, bold=True)

    # 8. Process 3 -> Farmer
    A(ax, 6.5, 5.1, 3.2, 5.1)
    T(ax, 4.8, 5.3, "Diagnosis & advice", sz=8.5, bold=True)

    # 9. Farmer -> Process 4
    A(ax, 2.1, 4.5, 6.5, 2.7)
    T(ax, 3.8, 3.4, "View log request", sz=8.5, bold=True)

    # 10. Cloud Database -> Process 4
    A(ax, 14.5, 2.7, 10.7, 2.7)
    T(ax, 12.6, 2.9, "Scan history logs", sz=8.5, bold=True)

    # 11. Process 4 -> Farmer
    A(ax, 6.5, 2.4, 2.1, 4.5)
    T(ax, 4.1, 3.0, "Logs history list", sz=8.5, bold=True)

    plt.tight_layout(pad=0.2)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mobile_data_flow.png')
    plt.savefig(path, dpi=200, bbox_inches='tight', facecolor='white')
    plt.close()
    print(f"Generated: {path}")

# ─────────────────────────────────────────────
# DIAGRAM 3: DATABASE & LOCAL STORAGE
# ─────────────────────────────────────────────
def generate_erd():
    fig, ax = plt.subplots(figsize=(16, 9))
    ax.set_xlim(0, 16); ax.set_ylim(0, 9); ax.axis('off')
    fig.patch.set_facecolor('white')

    T(ax, 8, 8.3, "MobiKD Cloud Database & Phone Session Storage Schema", sz=15, bold=True)

    # --- SQLite Database tables ---
    # Table 1: Registered Farmers
    users_lbl = (
        "Phone Number (Identifies account)\n"
        "Farmer's Name\n"
        "Account Password"
    )
    draw_box(ax, 1.0, 4.0, 4.0, 2.2, users_lbl, header="Registered Farmers", lw=1.8)

    # Table 2: Saved Scan History
    history_lbl = (
        "Log Entry Number (Unique index)\n"
        "Farmer Phone Link (Connected to account)\n"
        "Leaf check result (Is it a leaf?)\n"
        "Leaf confidence percentage\n"
        "Detected disease category\n"
        "Disease confidence percentage\n"
        "Scan Date & Time\n"
        "Cloud Storage Image Link"
    )
    draw_box(ax, 7.5, 3.5, 5.0, 3.2, history_lbl, header="Saved Scan History Log", lw=1.8)

    # Connection line
    ax.plot([5.0, 6.2, 6.2, 7.5], [5.1, 5.1, 5.1, 5.1], color='black', lw=1.5)
    A(ax, 6.2, 5.1, 7.5, 5.1)
    T(ax, 5.3, 5.3, "1", sz=10, bold=True)
    T(ax, 7.1, 5.3, "Many", sz=10, bold=True)
    T(ax, 6.2, 5.4, "Automatically links\nfarmer accounts to logs", sz=7.5, bold=True)

    # --- SharedPreferences client cache (Bottom) ---
    shared_prefs_lbl = (
        "Farmer Phone Session (Keeps user logged in on app open)\n"
        "Farmer Display Name Cache (Displays name on welcome greetings)\n"
        "\n"
        "[Note: Local heavy image caches are omitted to protect phone space]"
    )
    draw_box(ax, 1.0, 0.8, 11.5, 1.8, shared_prefs_lbl, header="Phone Session Storage (Fast access)", fill='#FFFFFF')

    plt.tight_layout(pad=0.2)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mobile_database_erd.png')
    plt.savefig(path, dpi=200, bbox_inches='tight', facecolor='white')
    plt.close()
    print(f"Generated: {path}")

def draw_class_box(ax, x, y, w, h, h_hdr, h_attr, h_meth, name, attributes, methods, is_enum=False):
    # Outer box
    rect = mpatches.Rectangle((x, y), w, h, fc='#FFFFFF', ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(rect)
    
    # Header box (light gray fill)
    hdr_rect = mpatches.Rectangle((x, y + h - h_hdr), w, h_hdr, fc='#F0F0F0', ec='#000000', lw=1.5, zorder=4)
    ax.add_patch(hdr_rect)
    
    class_name = f"<<enumeration>>\n{name}" if is_enum else name
    T(ax, x + w/2, y + h - h_hdr/2, class_name, sz=9.5, bold=True, ha='center', va='center')
    
    if is_enum:
        y_start = y + h - h_hdr - 0.25
        for idx, attr in enumerate(attributes):
            T(ax, x + 0.2, y_start - idx * 0.28, attr, sz=8.5, bold=False, ha='left', va='center')
    else:
        # Separator line between attributes and methods
        ax.plot([x, x + w], [y + h_meth, y + h_meth], color='#000000', lw=1.2, zorder=5)
        
        # Attributes
        y_start = y + h_meth + h_attr - 0.25
        for idx, attr in enumerate(attributes):
            T(ax, x + 0.2, y_start - idx * 0.28, attr, sz=8.5, bold=False, ha='left', va='center')
            
        # Methods
        y_start = y + h_meth - 0.25
        for idx, meth in enumerate(methods):
            T(ax, x + 0.2, y_start - idx * 0.28, meth, sz=8.5, bold=False, ha='left', va='center')

def draw_association_line(ax, x1, y1, x2, y2, ls='solid', label=None, label_pos=0.5):
    ax.annotate('', xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle='->', color='black', lw=1.2,
                                 linestyle=ls, connectionstyle='arc3,rad=0.0'), zorder=5)
    if label:
        lx = x1 + (x2 - x1) * label_pos
        ly = y1 + (y2 - y1) * label_pos
        T(ax, lx, ly + 0.15, label, sz=8, bold=True)

def draw_multisegment_arrow(ax, pts, ls='solid'):
    for i in range(len(pts) - 2):
        ax.plot([pts[i][0], pts[i+1][0]], [pts[i][1], pts[i+1][1]], color='black', lw=1.2, linestyle=ls, zorder=5)
    draw_association_line(ax, pts[-2][0], pts[-2][1], pts[-1][0], pts[-1][1], ls=ls)

def draw_aggregation_line(ax, x1, y1, x2, y2):
    dx = x2 - x1
    dy = y2 - y1
    dist = np.hypot(dx, dy)
    if dist == 0:
        return
    ux = dx / dist
    uy = dy / dist
    
    d_len = 0.35
    d_wid = 0.22
    
    px = -uy
    py = ux
    
    p_tip = [x1, y1]
    p_opp = [x1 + ux * d_len, y1 + uy * d_len]
    p_side1 = [x1 + ux * (d_len / 2) + px * (d_wid / 2), y1 + uy * (d_len / 2) + py * (d_wid / 2)]
    p_side2 = [x1 + ux * (d_len / 2) - px * (d_wid / 2), y1 + uy * (d_len / 2) - py * (d_wid / 2)]
    
    pts = [p_tip, p_side1, p_opp, p_side2]
    poly = Polygon(pts, closed=True, fc='#FFFFFF', ec='#000000', lw=1.2, zorder=6)
    ax.add_patch(poly)
    
    ax.plot([x1 + ux * d_len, x2], [y1 + uy * d_len, y2], color='black', lw=1.2, zorder=5)

def generate_class_diagram():
    fig, ax = plt.subplots(figsize=(19, 14))
    ax.set_xlim(0, 19); ax.set_ylim(0, 14); ax.axis('off')
    fig.patch.set_facecolor('white')
    
    T(ax, 9.5, 13.6, "MobiKD Mobile Application UML Class Diagram", sz=16, bold=True)
    
    # 1. DetectScreen
    draw_class_box(ax, 1.0, 12.0, 4.8, 1.2, 0.5, 0.2, 0.5, 
                   "DetectScreen", 
                   [], 
                   ["+ createState(): State<DetectScreen>"])
                   
    # 2. _DetectScreenState
    draw_class_box(ax, 1.0, 5.4, 4.8, 5.5, 0.5, 1.8, 3.2,
                   "_DetectScreenState",
                   [
                       "- _imageBytes: Uint8List?",
                       "- _isLoading: bool = false",
                       "- _result: AnalysisResult?",
                       "- _picker: ImagePicker",
                       "- _fadeCtrl: AnimationController",
                       "- _fadeAnim: Animation<double>"
                   ],
                   [
                       "+ initState(): void",
                       "+ dispose(): void",
                       "- _pickFromGallery(): Future<void>",
                       "- _pickFromCamera(): Future<void>",
                       "- _setImage(bytes): void",
                       "- _showSourceSheet(): void",
                       "- _analyze(): Future<void>",
                       "- _snack(msg): void",
                       "+ build(context): Widget"
                   ])
                   
    # 3. AnalyzerService
    draw_class_box(ax, 7.0, 8.5, 5.2, 4.7, 0.5, 1.6, 2.6,
                   "AnalyzerService",
                   [
                       "- _leafValidator: Interpreter?",
                       "- _diseaseDetector: Interpreter?",
                       "- _timeoutSeconds: int = 10",
                       "- _leafClasses: List<String>",
                       "- _diseaseClasses: List<String>"
                   ],
                   [
                       "+ analyze(imageBytes): Future<AnalysisResult>",
                       "- _hasInternet(): Future<bool>",
                       "- _analyzeOnline(bytes): Future<AnalysisResult>",
                       "- _analyzeOffline(bytes): Future<AnalysisResult>",
                       "- _loadModels(): Future<void>",
                       "- _preprocessImage(bytes, size): List",
                       "- _argmax(probs): int",
                       "+ dispose(): void"
                   ])
                   
    # 4. AnalysisResult
    draw_class_box(ax, 13.0, 8.5, 4.8, 4.5, 0.5, 1.6, 2.4,
                   "AnalysisResult",
                   [
                       "+ stage1Label: String",
                       "+ stage1Confidence: double",
                       "+ stage2Label: String?",
                       "+ stage2Confidence: double?",
                       "+ mode: InferenceMode"
                   ],
                   [
                       "+ get isLeaf(): bool",
                       "+ get isHealthy(): bool",
                       "+ get isDiseased(): bool",
                       "+ get isRejected(): bool",
                       "+ get isOffline(): bool",
                       "+ get verdict(): String",
                       "+ get advice(): String"
                   ])
                   
    # 5. InferenceMode
    draw_class_box(ax, 14.2, 6.2, 2.6, 1.2, 0.5, 0.7, 0.0,
                   "InferenceMode",
                   ["online", "offline"],
                   [],
                   is_enum=True)
                   
    # 6. ApiConfig
    draw_class_box(ax, 7.0, 5.2, 5.2, 1.6, 0.5, 0.4, 0.7,
                   "ApiConfig",
                   ["+ customIp: String"],
                   [
                       "+ get baseUrl(): String",
                       "+ headers(phone): Map<String, String>"
                   ])
                   
    # 7. HistoryStore
    draw_class_box(ax, 7.0, 0.5, 5.2, 3.6, 0.5, 0.7, 2.4,
                   "HistoryStore",
                   [
                       "- _items: List<AnalysisHistoryItem>",
                       "+ instance: HistoryStore"
                   ],
                   [
                       "- HistoryStore._()",
                       "+ get items(): List<AnalysisHistoryItem>",
                       "+ init(): Future<void>",
                       "+ addOfflineItem(item): Future<void>",
                       "+ syncOfflineScans(): Future<void>",
                       "+ fetch(): Future<bool>",
                       "+ clear(): Future<void>",
                       "+ get count(): int"
                   ])
                   
    # 8. AnalysisHistoryItem
    draw_class_box(ax, 13.0, 0.5, 4.8, 4.4, 0.5, 2.1, 1.8,
                   "AnalysisHistoryItem",
                   [
                       "+ id: String",
                       "+ imageBytes: Uint8List",
                       "+ stage1Label: String",
                       "+ stage1Confidence: double",
                       "+ stage2Label: String?",
                       "+ stage2Confidence: double?",
                       "+ timestamp: DateTime"
                   ],
                   [
                       "+ toJson(): Map<String, dynamic>",
                       "+ AnalysisHistoryItem.fromJson(json)",
                       "+ get verdict(): String",
                       "+ get isHealthy(): bool",
                       "+ get isDiseased(): bool",
                       "+ get isRejected(): bool"
                   ])
                   
    # --- Relationships ---
    
    # 1. DetectScreen -> _DetectScreenState (createState)
    draw_association_line(ax, 3.4, 12.0, 3.4, 10.9, ls='dashed', label='createState', label_pos=0.5)
    
    # 2. _DetectScreenState -> AnalyzerService
    draw_association_line(ax, 5.8, 8.15, 7.0, 10.0, ls='dashed')
    
    # 3. _DetectScreenState -> AnalysisResult (routed to avoid crossing AnalyzerService)
    draw_multisegment_arrow(ax, [[5.8, 6.5], [6.4, 6.5], [6.4, 4.5], [12.6, 4.5], [12.6, 9.5], [13.0, 9.5]], ls='solid')
    
    # 4. AnalyzerService -> AnalysisResult
    draw_association_line(ax, 12.2, 10.85, 13.0, 10.85, ls='dashed')
    
    # 5. AnalysisResult -> InferenceMode
    draw_association_line(ax, 15.5, 8.5, 15.5, 7.4, ls='solid')
    
    # 6. AnalyzerService -> ApiConfig
    draw_association_line(ax, 9.6, 8.5, 9.6, 6.8, ls='dashed')
    
    # 7. HistoryStore -> ApiConfig
    draw_association_line(ax, 9.6, 4.1, 9.6, 5.2, ls='dashed')
    
    # 8. HistoryStore -> AnalysisHistoryItem (Aggregation)
    draw_aggregation_line(ax, 12.2, 2.3, 13.0, 2.3)
    T(ax, 12.4, 2.45, '1', sz=8.5, bold=True)
    T(ax, 12.8, 2.45, '*', sz=8.5, bold=True)
    
    # 9. _DetectScreenState -> HistoryStore (routed)
    draw_multisegment_arrow(ax, [[3.4, 5.4], [3.4, 2.3], [7.0, 2.3]], ls='dashed')
    
    plt.tight_layout(pad=0.2)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mobile_class_diagram.png')
    plt.savefig(path, dpi=200, bbox_inches='tight', facecolor='white')
    plt.close()
    print(f"Generated: {path}")

def draw_3d_node(ax, x, y, w, h, depth, label, fill='#FFFFFF'):
    # Main front face
    rect_front = mpatches.Rectangle((x, y), w, h, fc=fill, ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(rect_front)
    
    # Top face
    pts_top = [
        [x, y+h],
        [x + depth*0.7, y + h + depth*0.7],
        [x + w + depth*0.7, y + h + depth*0.7],
        [x + w, y + h]
    ]
    poly_top = Polygon(pts_top, closed=True, fc='#F0F0F0', ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(poly_top)
    
    # Side face
    pts_side = [
        [x + w, y],
        [x + w + depth*0.7, y + depth*0.7],
        [x + w + depth*0.7, y + h + depth*0.7],
        [x + w, y + h]
    ]
    poly_side = Polygon(pts_side, closed=True, fc='#E0E0E0', ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(poly_side)
    
    # Text in the front face
    T(ax, x + w/2, y + h - 0.5, label, sz=9.5, bold=True, ha='center', va='center')

def draw_firewall_node(ax, x, y, w, h, depth, label, fill='#F5F5F5'):
    # Vertical tower node
    rect_front = mpatches.Rectangle((x, y), w, h, fc=fill, ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(rect_front)
    
    pts_top = [
        [x, y+h],
        [x + depth*0.7, y + h + depth*0.7],
        [x + w + depth*0.7, y + h + depth*0.7],
        [x + w, y + h]
    ]
    poly_top = Polygon(pts_top, closed=True, fc='#EAEAEA', ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(poly_top)
    
    pts_side = [
        [x + w, y],
        [x + w + depth*0.7, y + depth*0.7],
        [x + w + depth*0.7, y + h + depth*0.7],
        [x + w, y + h]
    ]
    poly_side = Polygon(pts_side, closed=True, fc='#DADADA', ec='#000000', lw=1.5, zorder=3)
    ax.add_patch(poly_side)
    
    # Text
    T(ax, x + w/2, y + h/2, label, sz=10.5, bold=True, ha='center', va='center')

def draw_artifact_document(ax, x, y, w, h, label):
    # Rectangle with folded top-right corner
    c = 0.2
    pts = [
        [x, y],
        [x, y + h],
        [x + w - c, y + h],
        [x + w, y + h - c],
        [x + w, y]
    ]
    poly = Polygon(pts, closed=True, fc='#FFFFFF', ec='#000000', lw=1.2, zorder=4)
    ax.add_patch(poly)
    
    # Folded corner triangle
    pts_fold = [
        [x + w - c, y + h],
        [x + w - c, y + h - c],
        [x + w, y + h - c]
    ]
    poly_fold = Polygon(pts_fold, closed=True, fc='#E0E0E0', ec='#000000', lw=1.2, zorder=5)
    ax.add_patch(poly_fold)
    
    T(ax, x + w/2, y + h/2, f"«artifact»\n{label}", sz=8.5, bold=False, ha='center', va='center')

def draw_component_box(ax, x, y, w, h, label):
    # Main rectangle
    rect = mpatches.Rectangle((x, y), w, h, fc='#FFFFFF', ec='#000000', lw=1.2, zorder=4)
    ax.add_patch(rect)
    
    # Component icon (top-right corner)
    cw = 0.35
    ch = 0.25
    cx = x + w - cw - 0.15
    cy = y + h - ch - 0.15
    
    rect_base = mpatches.Rectangle((cx, cy), cw, ch, fc='#FFFFFF', ec='#000000', lw=1.0, zorder=5)
    ax.add_patch(rect_base)
    
    ear_w = 0.12
    ear_h = 0.06
    ear1 = mpatches.Rectangle((cx - ear_w/2, cy + ch*0.6), ear_w, ear_h, fc='#FFFFFF', ec='#000000', lw=1.0, zorder=6)
    ear2 = mpatches.Rectangle((cx - ear_w/2, cy + ch*0.25), ear_w, ear_h, fc='#FFFFFF', ec='#000000', lw=1.0, zorder=6)
    ax.add_patch(ear1)
    ax.add_patch(ear2)
    
    T(ax, x + w/2, y + h/2, f"«component»\n{label}", sz=8.5, bold=True, ha='center', va='center')

def generate_deployment_diagram():
    fig, ax = plt.subplots(figsize=(15, 10))
    ax.set_xlim(0, 15); ax.set_ylim(0, 10); ax.axis('off')
    fig.patch.set_facecolor('white')
    
    T(ax, 7.5, 9.5, "MobiKD System Deployment Diagram", sz=16, bold=True)
    
    # 1. Cloud App Server Node (Middle-Top)
    draw_3d_node(ax, 4.8, 5.2, 3.4, 3.5, 0.35, "Cloud App Server\n«node»")
    draw_component_box(ax, 5.2, 5.5, 2.6, 1.6, "FastAPI Service")
    
    # 2. Database Node (Middle-Bottom)
    draw_3d_node(ax, 4.8, 1.0, 3.4, 3.2, 0.35, "Database Server\n«node»")
    draw_component_box(ax, 5.2, 1.3, 2.6, 1.4, "SQLite Engine")
    
    # 3. Firewall Node (Middle-Right)
    draw_firewall_node(ax, 9.2, 1.0, 1.0, 8.0, 0.3, "F\ni\nr\ne\nw\na\nl\nl")
    
    # 4. End User Client Node (Far-Right)
    draw_3d_node(ax, 11.5, 2.6, 3.0, 3.2, 0.35, "End User Client\n«node»")
    draw_component_box(ax, 11.8, 2.9, 2.4, 1.4, "MobiKD App")
    
    # 5. Artifacts
    # Artifact for Cloud App Server (Left of App Server)
    draw_artifact_document(ax, 1.0, 6.2, 2.8, 1.2, "FastAPI Backend")
    # Artifact for Database (Left of Database)
    draw_artifact_document(ax, 1.0, 2.0, 2.8, 1.2, "mobikd.db")
    # Artifact for Client (Above Client)
    draw_artifact_document(ax, 11.5, 6.8, 3.0, 1.2, "mobile_app.apk")
    
    # --- Relationships ---
    
    # Deploy arrows: Artifact -> Node
    draw_association_line(ax, 3.8, 6.8, 4.8, 6.8, ls='dashed', label='«deploy»', label_pos=0.5)
    draw_association_line(ax, 3.8, 2.6, 4.8, 2.6, ls='dashed', label='«deploy»', label_pos=0.5)
    draw_association_line(ax, 13.0, 6.8, 13.0, 5.8, ls='dashed', label='«deploy»', label_pos=0.5)
    
    # Connection: Client <-> App Server (passing through Firewall)
    ax.plot([8.2, 11.5], [6.9, 4.2], color='black', lw=1.5, zorder=5)
    T(ax, 10.8, 5.2, "HTTPS / TCP/IP", sz=8.5, bold=True, ha='center', va='center')
    
    # Connection: App Server <-> Database Server
    ax.plot([6.5, 6.5], [5.2, 4.2], color='black', lw=1.5, zorder=5)
    T(ax, 6.9, 4.7, "TCP/IP", sz=8.5, bold=True, ha='left', va='center')
    
    plt.tight_layout(pad=0.2)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mobile_deployment_diagram.png')
    plt.savefig(path, dpi=200, bbox_inches='tight', facecolor='white')
    plt.close()
    print(f"Generated: {path}")

if __name__ == '__main__':
    generate_architecture()
    generate_data_flow()
    generate_erd()
    generate_class_diagram()
    generate_deployment_diagram()

