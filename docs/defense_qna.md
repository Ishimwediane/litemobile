# Thesis Defense Preparation: Q&A Revision Guide
**Project ID:** CSE/FYP4/2026/MobiKD  
**Authors:** Diane Ishimwe (Reg: 222014218) & Nadia Iradukunda Hirwa (Reg: 222015896)  
**Supervisors:** Ndagijimana Adonia & Joseph Twayigira  

---

This document summarizes the official responses to the core questions raised during the thesis review concerning dataset scales, real-world data validation, and physical mobile app integration testing.

---

## Question 1: CIFAR-100 was used; how many images were included in the experimentation?

> [!NOTE]
> **Defense Context:** CIFAR-100 was utilized strictly during **Phase 1 (Preliminary Framework Validation)** to prove the algorithmic viability of the output-level logit distillation mechanism before transferring it to the specific botanical domain in Phase 2.

### 1. Total Image Volume
A total of **60,000 images** compose the standard CIFAR-100 dataset.
* **Training & Validation Split:** 50,000 images (stratified into **40,000 training** and **10,000 validation** images).
* **Testing Split:** **10,000 clean test images** held out strictly for final evaluation.

### 2. Binary Class Split (Tree vs. Not-Tree Proxy Task)
To simulate the class-imbalance characteristics of localized agricultural datasets, the 100 fine-grained classes of CIFAR-100 were mapped into a binary proxy classification task:

| Class Group | Description / Subclasses Included | Training Images | Testing Images |
| :--- | :--- | :--- | :--- |
| **Tree Class** *(Minority)* | Oak, Palm, Pine, Willow, and Maple Trees | 500 images | 100 images |
| **Not-Tree Class** *(Majority)* | Remaining 95 unrelated categories | 49,500 images | 9,900 images |

---

## Question 2: Did you apply your model to a real dataset?

> [!IMPORTANT]
> **Yes.** While Phase 1 validated the framework on CIFAR-100, the primary application domain (Phase 2) was fully executed and validated using the **PlantVillage dataset**, which contains real-world annotated potato leaf photographs.

### 1. PlantVillage Disease Dataset Distribution
The model was trained, validated, and tested on a curated set of **2,152 annotated potato leaf images** representing three pathological categories:

| Target Class | Causal Pathogen / Organism | Total Images | Train / Val / Test Splits |
| :--- | :--- | :--- | :--- |
| **Potato_Healthy** | Control group (No pathogen) | 152 | 106 / 31 / 15 |
| **Potato_Early_Blight** | *Alternaria solani* (fungus) | 1,000 | 700 / 200 / 100 |
| **Potato_Late_Blight** | *Phytophthora infestans* (oomycete) | 1,000 | 700 / 200 / 100 |
| **Total** | — | **2,152** | **1,506 / 431 / 215** |

### 2. Simulated Field Conditions (Degradation Robustness Suite)
To ensure the model performs reliably on real-world mobile sensors in uncontrolled outdoor environments, the 215 clean test images were duplicated and subjected to four distinct physical distortion models:
* **Gaussian Spatial Blur (5×5 Kernel):** Simulates focus deficits and hand-held camera shake.
* **Additive White Gaussian Noise (AWGN, $\sigma = 0.15$):** Models electronic sensor thermal noise common on budget CMOS cameras.
* **Power-Law Gamma Translation ($\gamma = 2.5$):** Simulates underexposure caused by crop canopy shadows and overcast sky conditions.
* **Combined Degradation:** Sequential composite pipeline (Blur $\rightarrow$ Noise $\rightarrow$ Low-Light) representing the worst-case outdoor capture state.

---

## Question 3: Was the model integrated into a mobile app? Did you test it?

> [!TIP]
> **Yes, absolutely.** The optimized model was compiled as a TensorFlow Lite flatbuffer asset, embedded into a cross-platform mobile application, and successfully tested on physical low-end Android hardware.

### 1. Mobile Integration Stack
* **UI Framework:** **Flutter SDK**, compiling to native ARM machine code to ensure smooth rendering on low-tier processors.
* **Inference Wrapper:** **`flutter_litert` (v2.4.0)**, establishing a C++ Foreign Function Interface (FFI) bridge to feed raw camera pixel byte buffers directly to the model inputs without duplicating memory allocations.
* **Model Optimization:** Compressed using **INT8 Post-Training Quantization (PTQ)** down to a binary size of **3.8 MB** (comfortably within the strict `< 5 MB` memory constraint).

### 2. Empirical Hardware Testing Benchmarks
Testing was conducted on a physical **Samsung Galaxy A07** smartphone representing the typical entry-level hardware accessible to rural Rwandan smallholders:

* **Target Device Specs:** Exynos 850 Octa-Core SoC, **2 GB System RAM**, Android 11 OS.
* **Inference Latency:** Average end-to-end local execution time is **1.6 seconds** (well under the 2.0-second real-time latency target).
* **System Stability:** Capped memory allocation avoids triggering the Android Low-Memory Killer (LMK) daemon or generating memory heap leaks.
* **Offline Autonomy:** **100% offline functionality**. The mobile app handles image ingestion, bilinear upsampling to $64\times64$, rescaling, and classification entirely locally on-device. No active internet or cellular signal is required.
* **Mobile Accuracy:** Maintained a robust **88.6% classification accuracy** on edge hardware under mobile constraints.
