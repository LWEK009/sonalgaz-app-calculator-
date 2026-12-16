# ⚡ TAQA PLUS (طاقة بلس)
### Smart Electricity Monitoring & Sub-Metering App • Algeria (Sonelgaz)
> **تطبيق مراقبة استهلاك الكهرباء الذكي وتقسيم العدادات المشتركة • نظام سونلغاز الجزائر**

---

## 📖 English Guide: How the Electricity Calculator Works

### 1. Overview & Tariff Structure (Tarif 54M Basse Tension)
In Algeria, **Sonelgaz** bills residential electricity on a quarterly schedule (**3 months / 90 days**) using a **4-tier progressive tariff (Facturation progressive par tranches)**. 

Consumption is not billed at a single flat rate. Instead, energy consumed within a 3-month cycle is divided across four successive brackets, with progressive rates and value-added tax (VAT / TVA):

| Bracket (Tranche) | Quarterly Range (kWh / 3 Months) | Rate (DZD / kWh HT) | TVA (VAT) | Description |
| :--- | :--- | :--- | :--- | :--- |
| **Tranche 1** | **0 – 125 kWh** | **1.7787 DZD** | **9%** | Social subsidized bracket |
| **Tranche 2** | **126 – 250 kWh** *(next 125 kWh)* | **4.1789 DZD** | **9%** | Normal domestic bracket |
| **Tranche 3** | **251 – 360 kWh** *(next 110 kWh)* | **4.8149 DZD** | **19%** | High consumption bracket |
| **Tranche 4** | **> 360 kWh** *(above 360 kWh)* | **5.4799 DZD** | **19%** | Heavy consumption bracket |

---

### 2. Fixed Charges, Taxes & Duties
A realistic Sonelgaz bill includes mandatory regulatory charges and government levies:

1. **Prime Fixe (Fixed Power Capacity Charge):**
   * **84.80 DZD** per quarter for standard domestic 6 kVA subscriptions (subject to **9% TVA**).
2. **Value Added Tax (TVA):**
   * **9% (Reduced):** Applied to Tranche 1 + Tranche 2 + Prime Fixe.
   * **19% (Standard):** Applied to Tranche 3 + Tranche 4.
3. **Droits Fixes (Regulatory Distribution Duty):**
   * **100.00 DZD** fixed per quarterly bill.
4. **Taxe d'Habitation (Municipal Housing Tax):**
   * **150.00 DZD** collected pursuant to the Algerian Finance Law.
5. **Droit de Timbre (Fiscal Stamp Duty):**
   * **1%** of the subtotal (minimum 25.00 DZD) for cash/standard settlements.

---

### 3. Practical Example: 300 kWh in 1 Quarter
If an apartment consumes **300 kWh** in 3 months:
* **Tranche 1:** $125 \times 1.7787 = \mathbf{222.34 \text{ DZD}}$
* **Tranche 2:** $125 \times 4.1789 = \mathbf{522.36 \text{ DZD}}$
* **Tranche 3:** $(300 - 250 = 50 \text{ kWh}) \times 4.8149 = \mathbf{240.75 \text{ DZD}}$
* **Tranche 4:** $0 \text{ kWh}$
* **Total Energy (HT):** $222.34 + 522.36 + 240.75 = \mathbf{985.45 \text{ DZD}}$
* **Prime Fixe:** $84.80 \text{ DZD}$
* **TVA 9%:** $(222.34 + 522.36 + 84.80) \times 0.09 = \mathbf{74.66 \text{ DZD}}$
* **TVA 19%:** $240.75 \times 0.19 = \mathbf{45.74 \text{ DZD}}$
* **Duties & Taxes:** $100.00 + 150.00 = \mathbf{250.00 \text{ DZD}}$
* **Fiscal Stamp (1%):** Clamped to $\mathbf{25.00 \text{ DZD}}$
* **Total Net to Pay (TTC):** $\approx \mathbf{1,465 \text{ DZD}}$.

---

### 4. How the Sijil (Shared Building Sub-Metering) Works
Many residential buildings in Algeria feature one main master meter from Sonelgaz with sub-meters installed for individual apartments. 

1. **Building Master Bill:** The app computes the exact progressive bill for the entire building's total consumption $K_{\text{building}}$.
2. **Individual Proportion:** The user enters their apartment's sub-meter reading $K_{\text{user}}$.
3. **Common Area Share:** If enabled, common area overhead (hallways, elevator, water pump) adds 10%:
   $$K_{\text{effective}} = K_{\text{user}} \times 1.10$$
4. **Fair Partition:**
   $$\text{Apartment Share (\%)} = \left(\frac{K_{\text{effective}}}{K_{\text{building}}}\right) \times 100$$
   $$\text{Apartment Bill (DZD)} = \text{Total Building Bill (TTC)} \times \left(\frac{K_{\text{effective}}}{K_{\text{building}}}\right)$$
5. **Direct Mode:** If the building master meter is omitted, the app automatically calculates the bill directly for a single household meter.

---
---

## 🇩🇿 دليل الحساب بالعربية: كيف يعمل محرك حساب سونلغاز

### 1. نظام الفوترة التصاعدي (التعريفة 54M للاستعمال المنزلي)
تصدر فواتير شركة **سونلغاز** للاستعمال المنزلي كل **3 أشهر (فصلية - 90 يوماً)** بالاعتماد على **نظام الأشطر التصاعدي**. 

الاستهلاك لا يُحسب بسعر واحد، بل يُقسم استهلاك الـ 3 أشهر إلى أربعة مجالات استهلاك متتالية:

| الشطر | مجال الاستهلاك (في 3 أشهر) | سعر الكيلوواط الساعي (د.ج بدون رسوم) | الرسم على القيمة المضافة (TVA) | الوصف |
| :--- | :--- | :--- | :--- | :--- |
| **الشطر 1** | **0 إلى 125 ك.و.س** | **1.7787 د.ج** | **9%** | الشطر الاجتماعي المدعوم |
| **الشطر 2** | **126 إلى 250 ك.و.س** *(الـ 125 التالية)* | **4.1789 د.ج** | **9%** | الاستهلاك المتوسط العادي |
| **الشطر 3** | **251 إلى 360 ك.و.س** *(الـ 110 التالية)* | **4.8149 د.ج** | **19%** | بداية الاستهلاك المرتفع |
| **الشطر 4** | **أكثر من 360 ك.و.س** *(ما زاد عن 360)* | **5.4799 د.ج** | **19%** | الاستهلاك الكثيف (أعلى تسعيرة) |

---

### 2. الإتاوات والرسوم القانونية المضافة
الفاتورة الرسمية تتضمن رسوماً إجبارية تضاف لمبلغ الطاقة:

1. **الإتاوة الثابتة للقدرة (Prime Fixe):**
   * مبلغ ثابت يُدفع عن قدرة العداد (للعداد المنزلي القياسي 6 kVA يساوي **84.80 د.ج** وتخضع لـ **9% TVA**).
2. **الرسم على القيمة المضافة (TVA):**
   * **9%:** تُطبق على: (استهلاك الشطر 1 + استهلاك الشطر 2 + الإتاوة الثابتة).
   * **19%:** تُطبق على: (استهلاك الشطر 3 + استهلاك الشطر 4).
3. **الحقوق الثابتة للتوزيع (Droits Fixes):**
   * رسم تنظيمي لخدمة شبكة التوزيع يقدر بـ **100.00 د.ج**.
4. **رسم السكن (Taxe d'Habitation):**
   * رسم تفرضه الدولة وتقتطعه سونلغاز بموجب قانون المالية ويقدر بـ **150.00 د.ج** فصلياً.
5. **حق الطابع الجبائي (Droit de Timbre):**
   * ضريبة دمغة بنسبة **1%** من المبلغ الإجمالي (بحد أدنى 25 د.ج) عند الدفع نقداً.

---

### 3. كيف يعمل نظام تقسيم عداد العمارة (السجل - Sijil)
في الكثير من العمارات بالجزائر، يوجد عداد عام واحد لسونلغاز وعدادات فرعية (Sous-compteurs) لكل شقة:

1. **حساب فاتورة العمارة الكلية:** يحسب التطبيق فاتورة سونلغاز الرسمية الشاملة لمجموع استهلاك العمارة $K_{\text{building}}$.
2. **استهلاك الشقة:** يُدخل الساكن قراءة عداده الخاص $K_{\text{user}}$.
3. **الأجزاء المشتركة (المصعد والإنارة):** عند تفعيل خيار الأجزاء المشتركة، يُضاف 10% تلقائياً لتغطية خدمات العمارة المشتركة:
   $$K_{\text{effective}} = K_{\text{user}} \times 1.10$$
4. **حساب الحصة العادلة للدفع:**
   $$\text{نسبة الشقة من الاستهلاك} = \left(\frac{K_{\text{effective}}}{K_{\text{building}}}\right) \times 100$$
   $$\text{المبلغ المستحق على الشقة} = \text{الفاتورة الإجمالية للعمارة} \times \left(\frac{K_{\text{effective}}}{K_{\text{building}}}\right)$$
5. **الوضع الفردي المباشر:** في حال ترك خانة عداد العمارة فارغة، يحسب التطبيق الفاتورة فورياً لمنزل فردي مستقل.

---

## 📱 Installation & Testing on Pixel 9 (Android)

* **Pre-built APK:** Located directly at `TaqaPlus.apk` (51.3 MB)
* **To install on any connected Android device or Pixel 9:**
  ```bash
  adb install -r TaqaPlus.apk
  ```
* **To build from source:**
  ```bash
  cd taqa_plus
  flutter build apk --release
  ```
