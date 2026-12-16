# ตัวอย่าง: MCP server

คำสั่งที่พิมพ์:
```
/wavy-team fix tool "search" คืนค่า error เมื่อ query ว่าง
```
ทีมทำ:
1. **Fix**: reproduce ด้วย input ว่าง → หาสาเหตุ → แก้ที่ input validation
2. **QA**: เพิ่ม regression test สำหรับ query ว่าง/ยาวเกิน
3. **Reviewer**: ตรวจว่า error ไม่เปิดเผยรายละเอียดภายใน
4. Commit: `fix(search): reject empty query`
5. ได้คำสั่ง push ไปรันเอง
