# Clean-Room Behavioral Spec & Deterministic Differential State Replay

คู่มือปฏิบัติการวิศวกรรมย้อนรอย (Reverse Engineering) และการพอร์ตระบบข้ามภาษา/Engine โดยใช้เทคนิคการจับสถานะแบบ Deterministic ร่วมกับการตรวจสอบความถูกต้องระดับเฟรมต่อเฟรม (Differential State Replay) เพื่อกำจัดปัญหา AI Hallucination และ Semantic Drift 100%

---

## 1. แก่นสถาปัตยกรรม (Architecture & Problem Isolation)

เมื่อมอบหมายให้ AI พอร์ตโค้ด (เช่น จาก Game Engine ดั้งเดิม $\to$ Godot/Rust/Web, หรือจาก Python $\to$ Rust, MQL5 $\to$ Python/C++) การเขียน Unit Test ทั่วไปมักตรวจจับไม่พบ **ความคลาดเคลื่อนเชิงพฤติกรรม (Semantic Drift)** เช่น:
- ลำดับการประมวลผลต่อรอบเวลา (Frame Order of Operations) สลับกัน
- ค่าคงที่ทางฟิสิกส์ การปัดเศษทศนิยม (Floating-point precision) หรือ Hitbox คลาดเคลื่อน
- ตรรกะเงื่อนไขย่อย (Edge Cases) ทำงานไม่เหมือนต้นฉบับ

### แผนผังกระบวนการ 4 ขั้นตอน:
```mermaid
flowchart TD
    subgraph Step1 ["1. Deterministic Interception"]
        A["Original System / Game"] --> B["Lock Clock (Fixed Delta Time)"]
        A --> C["Seed PRNG (Math.random / Rand)"]
        B & C --> D["Record Input Streams + State Snapshots (JSONL)"]
    end

    subgraph Step2 ["2. Clean-Room Specification"]
        D --> E["Generate SPEC.md / GAME.md<br/>(Rules, Constants, Order of Operations)"]
    end

    subgraph Step3 ["3. AI Rebuild"]
        E --> F["AI Implements System in Target Engine<br/>(Clean Assets & Clean-Room Code)"]
    end

    subgraph Step4 ["4. Differential Verification"]
        D & F --> G["Replay Exact Inputs & Seeds into Target Engine"]
        G --> H{"Compare State Vector Frame-by-Frame"}
        H -- "Mismatch at Frame N" --> I["Pinpoint Exact Divergent Variable & Auto-Repair"]
        H -- "100% Match" --> J["Verified Parity Release"]
    end
```

---

## 2. ขั้นตอนการลงมือปฏิบัติ (Operational Steps)

### ขั้นที่ 1: การดักจับข้อมูลนำเข้าและสุ่มแบบ Deterministic (Deterministic Harvesting)
1. **ล็อกสัญญาณนาฬิกา (Fixed Delta Time):**
   - แทนที่จะใช้เวลาจริง (`performance.now()`, `GetTickCount()`) ให้ควบคุมลูปจากภายนอกด้วยค่าคงที่ตายตัว เช่น $dt = \frac{1}{60} \text{ s}$ ต่อหนึ่ง Tick/Frame
2. **ล็อก PRNG Seed:**
   - ดักจับฟังก์ชันสร้างเลขสุ่ม (เช่น `Math.random` หรือ `MathRand()`) ให้ใช้ Linear Congruential Generator (LCG) หรือ XorShift ที่กำหนด Seed เริ่มต้นได้
3. **บันทึก Trace Fixture (`inputs.jsonl`):**
   - บันทึกทุกเหตุการณ์: `{ frame: 120, event: "KEY_DOWN", code: "Space", rng_calls: 2, state_hash: "a4f8..." }`

### ขั้นที่ 2: การสร้างพิมพ์เขียวพฤติกรรม (`SPEC.md` / `GAME.md`)
สกัดเฉพาะตรรกะเชิงคณิตศาสตร์และลำดับการทำงานออกมาเป็นเอกสาร Markdown โดยระบุ:
- **Constants:** แรงโน้มถ่วง, ความเร่ง, ความเร็วสูงสุด, Friction, Collision Bounding Boxes
- **Frame Order of Operations:**
  1. `PollInputs()`
  2. `UpdatePhysics(dt)`
  3. `DetectAndResolveCollisions()`
  4. `MutateStateAndScore()`
  5. `EmitRenderSnapshot()`
- **Edge Cases & Quirk Rules:** พฤติกรรมเมื่อชนขอบจอ, การกระเด้ง, การปัดเศษคะแนน

### ขั้นที่ 3: การสร้างระบบใหม่ (Autonomous Rebuild)
- มอบหมายให้ Agent พัฒนาระบบใหม่ใน Target Stack (เช่น Rust/Bevy, Godot, หรือ TypeScript) โดยอ่านจาก `SPEC.md` และใช้โครงสร้าง State Vector ที่ตรงกับที่บันทึกไว้

### ขั้นที่ 4: การรัน Replay และตรวจสอบความต่าง (Differential Parity Verification)
1. รันระบบที่สร้างใหม่ด้วย Input Stream และ Random Seed ชุดเดิม
2. ตรวจเทียบ State Vector ทุกรอบการประมวลผล (ตำแหน่ง $X, Y$, ความเร็ว $V_x, V_y$, ตัวแปรสถานะ)
3. หากเกิดค่าเบี่ยงเบน ให้ระบบแสดง Report:
   ```text
   [FAIL] Divergence detected at Frame: 142
   Variable: player.position.y
   Expected (Original): 245.3210
   Actual (Port):       246.1045
   Divergence Delta:    +0.7835 (Possible cause: Gravity integrated before velocity update)
   ```
4. ให้ Agent แก้ไขที่ Seam นั้นจนกระทั่ง State Vector ตรงกัน 100% ตลอดทั้งชุดทดสอบ

---

## 3. ขอบเขตการนำไปประยุกต์ใช้ (Applicability Scope)

| โดเมนงาน | ประโยชน์เชิงวิศวกรรม | ตัวอย่างการใช้งานจริง |
| :--- | :--- | :--- |
| **การพอร์ตเกม / ฟิสิกส์** | รับประกันความรู้สึกในการเล่น (Game Feel) และฟิสิกส์การชนตรงกับต้นฉบับ 100% | พอร์ตเกม 2D/Canvas ไปยัง Bevy หรือ Godot |
| **Algorithmic Trading (MQL5 $\to$ Python/Rust)** | รับประกันว่า Backtesting Engine ภายนอกคำนวณสัญญาณและกำไรขาดทุนตรงกับ MT5 Strategy Tester ทุก Tick | ตรวจสอบการแปลง Expert Advisor และ Indicator ข้ามภาษา |
| **การ Refactor Core Logic** | รับประกันว่าการปรับโครงสร้างโมดูลไม่กระทบตรรกะทางธุรกิจเดิม (Zero-Regression) | การแยกโมดูลคำนวณภาษี, โปรโมชั่น, หรือเอนจินประมวลผลธุรกรรม |
