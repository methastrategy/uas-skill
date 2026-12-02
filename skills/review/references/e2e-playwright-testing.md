# Resilient E2E Visual Testing & Auto-Wait Assertions

> [!NOTE]
> มาตรฐานระดับสูงสำหรับการเขียนและตรวจรับงาน End-to-End Testing ที่ทนทาน ไม่เปราะบาง (Zero-Flake) และยึดพฤติกรรมผู้ใช้เป็นหลัก ถอดแบบองค์ความรู้จาก **Microsoft Playwright**, **Testing Library**, และ **Vitest**

---

## 1. ปรัชญา User-Centric Testing Hierarchy

> *"ยิ่งการทดสอบของคุณจำลองพฤติกรรมเสมือนผู้ใช้จริงมากเท่าไหร่ คุณยิ่งมั่นใจในความถูกต้องของซอฟต์แวร์มากเท่านั้น"*

### ลำดับความสำคัญในการเลือก Locator (Locator Selection Priority)
1. **`getByRole(role, { name })` (แนะนำสูงสุด):** สะท้อนสิ่งที่ผู้ใช้และ Screen Reader มองเห็น เช่น ปุ่ม, ลิงก์, ช่องกรอก
2. **`getByLabel(text)`:** สำหรับช่อง Input ในฟอร์มที่มี Label กำกับชัดเจน
3. **`getByPlaceholder(text)` / `getByText(text)`:** ใช้เมื่อไม่มี Role เฉพาะ
4. **`getByTestId('...')` (ทางเลือกสุดท้าย):** อนุญาตเฉพาะเมื่อองค์ประกอบนั้นเป็น Dynamic Canvas หรือโครงสร้างที่ไม่มี Accessibility Role

```typescript
// ❌ ผิดมหันต์: เปราะบาง พังทันทีที่แก้ CSS/DOM structure
await page.locator('div.btn-wrapper > button.bg-blue-600').click();

// ✅ ถูกต้อง: ยึดตาม Accessibility Role เสมือนผู้ใช้จริงคลิก
await page.getByRole('button', { name: /ยืนยันคำสั่งซื้อ/i }).click();
```

---

## 2. Web-First Auto-Wait Assertions (Zero-Flake Architecture)

ห้ามใช้ `page.waitForTimeout(3000)` หรือคำสั่ง Sleep สุ่มเดาเด็ดขาด Playwright มีระบบ **Web-First Assertions** ที่จะวนทดสอบซ้ำอัตโนมัติ (Polling Auto-Wait) จนกว่าเงื่อนไขจะเป็นจริง หรือ Timeout 5,000ms:

```typescript
import { test, expect } from '@playwright/test';

test('เปิดปิด Modal และตรวจสอบ Focus Management', async ({ page }) => {
  await page.goto('/dashboard');

  const openBtn = page.getByRole('button', { name: 'สร้างออเดอร์ใหม่' });
  await openBtn.click();

  const dialog = page.getByRole('dialog', { name: 'ตั้งค่าออเดอร์' });
  // Auto-wait: รอจนกว่า Dialog จะ render และมี opacity/visibility พร้อม
  await expect(dialog).toBeVisible();

  // ตรวจสอบว่า Focus กระโดดไปที่ช่องแรกของ Dialog ทันที
  await expect(dialog.getByLabel('คู่เงิน (Symbol)')).toBeFocused();

  // กดปุ่ม Escape
  await page.keyboard.press('Escape');

  // ตรวจสอบว่า Dialog หายไป และ Focus กลับคืนปุ่มเปิด
  await expect(dialog).toBeHidden();
  await expect(openBtn).toBeFocused();
});
```

---

## 3. Network Interception & Deterministic API Mocking

ทดสอบ Edge Cases (Network Failure, 500 Server Error, Rate Limit) ได้โดยไม่ต้องพึ่งพาเซิร์ฟเวอร์จริง:

```typescript
test('แสดง Error Banner เมื่อ API ล่ม', async ({ page }) => {
  // ดักจับและจำลอง Network 500 Error
  await page.route('**/api/v1/orders', async (route) => {
    await route.fulfill({
      status: 500,
      contentType: 'application/json',
      body: JSON.stringify({ message: 'Internal Server Error' }),
    });
  });

  await page.goto('/trade');
  await page.getByRole('button', { name: 'ส่งคำสั่ง' }).click();

  // ตรวจสอบ Error Banner
  const alert = page.getByRole('alert');
  await expect(alert).toContainText('ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้');
});
```

---

## 4. Visual Regression Snapshot Protocol

การจับภาพหน้าจอเทียบความต่างระดับพิกเซล (Pixel-by-pixel Diffs) พร้อมการมาสก์จุดที่เปลี่ยนแปลงตามเวลา (Timestamp, UUID):

```typescript
test('หน้าจอ Terminal ต้องคงอัตลักษณ์ Pixel-Perfect', async ({ page }) => {
  await page.goto('/terminal');

  // ซ่อนองค์ประกอบที่ขยับตามเวลา เพื่อไม่ให้เกิด False-Positive Diff
  await page.addStyleTag({
    content: '.live-clock, .ticker-tape { visibility: hidden !important; }',
  });

  // เทียบภาพกับ Snapshot แม่แบบ (Threshold ไม่เกิน 1%)
  await expect(page).toHaveScreenshot('terminal-golden-baseline.png', {
    maxDiffPixelRatio: 0.01,
  });
});
```

---

## 5. Explore-Compile-Replay (ECR) & Persona Matrix (Zero-Token Regression)

สำหรับงาน QA หน้าเว็บที่ซับซ้อน ให้แยกการสำรวจหาบั๊กออกจากการรัน Regression ซ้ำใน CI เพื่อลดค่า Token และความไม่เสถียร (Flakiness):

1. **Explore (AI Persona Pass):** ใช้ `browser` subagent สำรวจหน้าเว็บจริงตาม Persona ที่แตกต่างกันอย่างน้อย 3 มุม:
   - *Mobile Narrow + 200% Text Scaling* (`390x844`, ขยายฟอนต์ 200% เพื่อล่า Layout Overflow และปุ่มตัดคำ)
   - *Keyboard-Only Navigation* (`Tab` / `Shift+Tab` / `Escape` / `Enter` เพื่อตรวจ Focus Trap)
   - *Extreme Locale / RTL (`dir="rtl"`)* หรือข้อความยาวพิเศษ
2. **Compile (Deterministic Trace):** เมื่อพบ Flow ที่พังจริง ให้แปลงลำดับ Action นั้นเป็นสคริปต์ Playwright (`.spec.ts`) โดยใช้ Role Locators (`getByRole`) และ Web-First Assertions (`expect(...).toBeVisible()`)
3. **Replay (0-Token CI Gate):** รันสคริปต์ Playwright ที่ Compile แล้วใน CI ทุกครั้งที่แก้โค้ดโดยไม่ต้องเรียก AI Agent ซ้ำ

---

## 6. Dev-Server Discovery & Temp Script Hygiene

- ตรวจสอบพอร์ต dev server ที่กำลังรันอยู่จริงบน localhost ก่อนสมมติ `localhost:3000` และรับเป้าหมายผ่าน environment variable (`TARGET_URL`) แทนการ hardcode URL หลายจุด
- เก็บสคริปต์ Playwright ชั่วคราวสำหรับสำรวจหรือทดสอบเฉพาะกิจไว้ใน `os.tmpdir()` / scratch directory เพื่อไม่ให้ไฟล์ขยะปนเปื้อนเข้า repository
