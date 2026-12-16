# ตัวอย่าง: FastAPI API

คำสั่งที่พิมพ์:
```
/wavy-team เพิ่ม endpoint POST /items พร้อม validation และ test
```
ทีมทำ:
1. **Lead** อ่าน `PROGRESS.md` วางแผน 3 ขั้น (model, route, test)
2. **Engineer** เขียน Pydantic model + route, query แบบ parameterized
3. **QA** เขียน `pytest` ครอบคลุม input ว่าง/ผิดชนิด/ซ้ำ แล้วรัน
4. **Reviewer** ตรวจ validation, auth, การรั่วของ error detail
5. อัปเดต `PROGRESS.md` (✅ POST /items) + `CHANGELOG.md`
6. Commit: `feat(items): add POST /items with validation`
7. พิมพ์คำสั่ง push ให้คุณรันเอง
