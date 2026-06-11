# MobiKD Mobile Application — Architecture & Diagrams

This directory contains simple, interactive visual diagrams mapping out how the MobiKD application functions and communicates with the AI models.

---

## 1. Application Architecture & Connections

This diagram shows how the app screens connect to the offline built-in AI models on the phone and the remote cloud backend.

![MobiKD Mobile Architecture](mobile_architecture.png)

---

## 2. Farmer Scan & AI Diagnosis Flow

This flowchart outlines what happens when a farmer uploads or captures a leaf picture:
1. It checks if internet is active.
2. If online, it communicates with the cloud backend to run the diagnosis and save the result.
3. If offline, it center-crops the leaf photo, validates the leaf structure, detects the disease locally on the phone, and displays the result without taking up any storage space.

![Leaf Scan & AI Diagnosis Flow](mobile_data_flow.png)

---

## 3. Database & Phone Storage Layout

This diagram displays the relationship between the registered farmer accounts, saved scan history logs, and the fast local session settings saved on the phone.

![Database & Cache Schema](mobile_database_erd.png)
